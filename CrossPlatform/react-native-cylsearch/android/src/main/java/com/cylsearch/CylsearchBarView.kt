package com.cylsearch

import android.widget.FrameLayout
import android.graphics.Color
import android.graphics.Rect
import android.graphics.drawable.GradientDrawable
import android.view.View
import android.view.ViewGroup
import androidx.appcompat.widget.Toolbar
import androidx.core.content.ContextCompat
import com.cyl.search.CYLSearchBarAppearance
import com.cyl.search.CYLSearchBarItem
import com.cyl.search.CYLSearchBarMode
import com.cyl.search.CYLSearchBarBackForwardButtonStyle
import com.cyl.search.CYLSearchBarCancelButtonStyle
import com.cyl.search.CYLSearchURLCompletion
import com.cyl.search.CYLSearchBarPreset
import com.cyl.search.CYLSearchBarStyle
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLSearchBarViewDelegate
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.UIManagerHelper
import org.json.JSONArray
import org.json.JSONObject

/**
 * CYLSearchBarView of the `cylsearch` module (a final class), filling the component.
 */
class CylsearchBarView(private val reactContext: ThemedReactContext) : FrameLayout(reactContext), CYLSearchBarViewDelegate {

  var bar = CYLSearchBarView(reactContext)
    private set

  private var searchButtonImageLocation = ""

  /** `searchButtonImage`: loaded like a tag image; empty keeps the core's magnifier, and a late load of an old value is dropped. */
  fun setSearchButtonImage(location: String?) {
    val value = location.orEmpty()
    if (value == searchButtonImageLocation) return
    searchButtonImageLocation = value
    if (value.isEmpty()) {
      bar.searchButtonImage = null
      return
    }
    cylLoadImage(reactContext, value) { drawable -> if (value == searchButtonImageLocation) bar.searchButtonImage = drawable }
  }

  init {
    bar.delegate = this
  }

  private var toolbar: Toolbar? = null

  /**
   * `embedsInNavigationBar`: the bar sits in a toolbar (the Android navigation bar) the view creates and the core sizes it
   * (CYLSearchBarView.embedInToolbar): the bar fills the width beside the back arrow, with no width or margin from here.
   */
  var embedsInNavigationBar: Boolean = true
    set(value) {
      if (field != value) {
        field = value
        attachBar()
      }
    }

  /** `showsBackButton` (with `embedsInNavigationBar`): the toolbar's navigation icon is the back arrow; a tap sends `onBackButtonTap`. */
  var showsBackButton: Boolean = false
    set(value) {
      field = value
      applyBackButton()
    }

  /** Puts the bar into the toolbar (embedding) or straight into this view; used again whenever the bar is replaced. */
  private fun attachBar() {
    (bar.parent as? ViewGroup)?.removeView(bar)
    if (embedsInNavigationBar) {
      val target = toolbar ?: Toolbar(reactContext).also {
        toolbar = it
        addView(it, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
      }
      target.navigationIcon = null
      shownBack = null
      bar.embedInToolbar(target)
      applyBackButton()
    } else {
      toolbar?.let {
        removeView(it)
        toolbar = null
      }
      // Kept where this view put it: the core must not move it into the activity's toolbar.
      bar.embedsInNavigationBar = false
      addView(bar, LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT))
    }
  }

  /** `pushesOnTap` (first-level page): a tap on the field brings the back button in (the core) and sends `onFirstLevelTap`. */
  var pushesOnTap: Boolean = false
    set(value) {
      field = value
      applyBackButton()
    }

  /** `animatesBackButton`: the back button of `showsBackButton` slides in (and out) with the width following; false: at once. */
  var animatesBackButton: Boolean = true

  private var shownBack: Boolean? = null

  /**
   * The core owns the back button and the width (CYLSearchBarView.showBackButton / hideBackButton). A bar created with
   * `showsBackButton` starts whole and the button slides in once attached; later changes animate too.
   */
  private fun applyBackButton() {
    if (toolbar == null) return
    bar.backButtonDrawable = ContextCompat.getDrawable(reactContext, androidx.appcompat.R.drawable.abc_ic_ab_back_material)?.mutate()?.also {
      androidx.core.graphics.drawable.DrawableCompat.setTint(it, if (isNightTheme()) 0xFFFFFFFF.toInt() else 0xDE000000.toInt())
    }
    bar.backButtonHandler = { bar.hideBackButton(animatesBackButton) { emit("topBackButtonTap") } }
    bar.onFirstLevelTap = if (pushesOnTap) ({ emit("topFirstLevelTap") }) else null
    val previous = shownBack
    if (showsBackButton == (previous ?: false)) return
    shownBack = showsBackButton
    if (showsBackButton) {
      if (previous == null && animatesBackButton) bar.post { bar.showBackButton(true) } else bar.showBackButton(animatesBackButton)
    } else {
      bar.hideBackButton(animatesBackButton)
    }
  }

  private fun isNightTheme(): Boolean =
    (reactContext.resources.configuration.uiMode and android.content.res.Configuration.UI_MODE_NIGHT_MASK) == android.content.res.Configuration.UI_MODE_NIGHT_YES

  /** The back and forward buttons of the URL style, kept here so a bar made later (`editingBar`) gets them too. */
  var showsBackForwardButtons = false
    set(value) { field = value; applyBackForward() }
  var canGoBack = true
    set(value) { field = value; applyBackForward() }
  var canGoForward = true
    set(value) { field = value; applyBackForward() }
  var backForwardButtonStyle = CYLSearchBarBackForwardButtonStyle.Flat
    set(value) { field = value; applyBackForward() }

  /** The Cancel button look and the search engine, kept here so a bar made later (`editingBar`) gets them too. */
  var cancelButtonStyle = CYLSearchBarCancelButtonStyle.Text
    set(value) { field = value; applyBarLook() }
  var searchEngineURLTemplate = CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE
    set(value) { field = value; applyBarLook() }

  /** The search icon animation of a page load, kept here for the same reason. */
  var searchIconLoadProgress = 0f
    set(value) { field = value; applyBarLook() }
  var preferredSearchIconEngine: String? = null
    set(value) { field = value; applyBarLook() }
  var searchIconAnimatesFramesWithoutEngine = true
    set(value) { field = value; applyBarLook() }

  private fun applyBarLook() {
    bar.cancelButtonStyle = cancelButtonStyle
    bar.searchEngineURLTemplate = searchEngineURLTemplate
    bar.searchIconLoadProgress = searchIconLoadProgress
    bar.preferredSearchIconEngine = preferredSearchIconEngine
    bar.searchIconAnimatesFramesWithoutEngine = searchIconAnimatesFramesWithoutEngine
  }

  private fun applyBackForward() {
    bar.showsBackForwardButtons = showsBackForwardButtons
    bar.canGoBack = canGoBack
    bar.canGoForward = canGoForward
    bar.backForwardButtonStyle = backForwardButtonStyle
  }

  /**
   * The `urlFieldInput` prop: the core's URL field preset (`CYLSearchBarView.applyURLFieldInput()`), applied by
   * `applyQMUIStyle` before the three values below and before the options.
   */
  var urlFieldInput = false

  /**
   * The `selectsAllOnFocus` prop (`CYLSearchBarView.selectsAllOnFocus`), written after the preset, so false wins over it.
   * JavaScript sends the value of `urlFieldInput` while the host leaves it out.
   */
  var selectsAllOnFocus = false

  /**
   * The `isURLField` prop (`CYLSearchBarView.isURLField`), written after the preset, so false wins over it. JavaScript
   * sends the value of `urlFieldInput` while the host leaves it out.
   */
  var isURLField = false

  /**
   * The `isLoading` prop (`CYLSearchBarView.isLoading`): the default search button is a stop button while it is true,
   * and a tap sends `onStopButtonClicked`.
   */
  var isLoading = false

  // The bar the preset is on (`editingBar` swaps the bar) and what takes it back.
  private var urlFieldInputBar: CYLSearchBarView? = null
  private var restoreURLFieldInput: (() -> Unit)? = null

  // The order of the URL field: the preset, then `selectsAllOnFocus` and `isURLField`, then the options (`applyOptions`),
  // so a value the host sends wins over the preset. Turning the preset off gives the input settings back.
  private fun applyURLField() {
    val target = bar
    if (urlFieldInput != (urlFieldInputBar === target)) {
      // The options take their values of the preset's settings back first, so each side returns to the right value.
      barOptions?.takeIf { optionsBar === target }?.release(
        listOf("keyboardType", "returnKeyType", "autocapitalizationType", "autocorrectionType", "showsCancelButtonWhenEditing"))
      if (urlFieldInput) {
        restoreURLFieldInput = target.cylApplyURLFieldInput()
        urlFieldInputBar = target
      } else {
        restoreURLFieldInput?.invoke()
        restoreURLFieldInput = null
        urlFieldInputBar = null
      }
    }
    target.selectsAllOnFocus = selectsAllOnFocus
    target.isURLField = isURLField
    target.isLoading = isLoading
  }

  /** The editing bar's action title ("Add", "Done"), kept for a bar made later. */
  var actionTitle: String = ""
    set(value) {
      field = value
      if (bar.isEditingBar) bar.cancelButtonTitle = value
    }

  /**
   * `editingBar`: the core's editing bar (CYLSearchBarView.editingBar) in place of the search bar, its submit sent as
   * `onEditingSubmit` (the trimmed text) and the field cleared after it; false brings a search bar back.
   */
  fun setEditingBar(editing: Boolean) {
    if (editing == bar.isEditingBar) return
    val placeholder = bar.placeholder
    (bar.parent as? ViewGroup)?.removeView(bar)
    bar = if (editing) CYLSearchBarView.editingBar(reactContext, placeholder, actionTitle) else CYLSearchBarView(reactContext).also { it.placeholder = placeholder }
    bar.delegate = this
    applyBackForward()
    applyBarLook()
    if (editing) {
      bar.editingSubmitHandler = { view, text ->
        emit("topEditingSubmit", "text" to text)
        view.text = ""
      }
    }
    attachBar()
  }

  override fun requestLayout() {
    super.requestLayout()
    post(measureAndLayout)
  }

  // Layout requests made inside during the pass are honoured by further passes (`cylMeasureAndLayout`).
  private val measureAndLayout = Runnable { cylMeasureAndLayout() }

  /** The default search button was tapped while the host handles it (`onSearchButtonTap`). */
  fun sendSearchButtonTap(text: String) = emit("topSearchButtonTap", "text" to text)

  private fun emit(name: String, vararg pairs: Pair<String, Any>) {
    UIManagerHelper.getEventDispatcher(reactContext)?.dispatchEvent(
      CylsearchEvent(UIManagerHelper.getSurfaceId(this), id, name, cylEventData(*pairs)))
  }

  override fun searchBarViewTextDidChange(searchBarView: CYLSearchBarView, text: String) =
    emit("topTextChange", "text" to text, "index" to -1)

  override fun searchBarViewTextDidChange(searchBarView: CYLSearchBarView, text: String, index: Int) =
    emit("topTextChange", "text" to text, "index" to index)

  override fun searchBarViewDidCompleteSearch(searchBarView: CYLSearchBarView, text: String, index: Int) {
    if (!applyingSearches) emit("topCompleteSearch", "text" to text, "index" to index)
  }

  override fun searchBarViewDidRemoveSearchAtIndex(searchBarView: CYLSearchBarView, index: Int) {
    if (!applyingSearches) emit("topRemoveSearch", "index" to index)
  }

  override fun searchBarViewDidSelectSearch(searchBarView: CYLSearchBarView, text: String, index: Int) {
    if (!applyingSearches) emit("topSelectSearch", "text" to text, "index" to index)
  }

  override fun searchBarViewSearchButtonClicked(searchBarView: CYLSearchBarView) {
    // An editing bar reports its submit through `onEditingSubmit` and keeps the keyboard up for the next name.
    if (searchBarView.isEditingBar) return
    emit("topSubmit", "text" to searchBarView.text.orEmpty())
    searchBarView.hideKeyboard()
  }

  override fun searchBarViewCancelButtonClicked(searchBarView: CYLSearchBarView) = emit("topCancel")

  override fun searchBarViewDidBeginEditing(searchBarView: CYLSearchBarView) = emitActive(true)

  override fun searchBarViewDidEndEditing(searchBarView: CYLSearchBarView) = emitActive(false)

  private fun emitActive(active: Boolean) {
    emit("topActiveChange", "active" to active)
  }

  // The QMUI options (iOS: CYLSearchBar members, Android: CYLSearchBarView members). They are kept here and applied together
  // after each prop update, so the default appearance never overwrites what JavaScript set after it.
  var usesDefaultAppearance = false
  var centersPlaceholder = false
  var placeholderProp: String? = null
  var placeholderColor: String? = null
  var textColor: String? = null
  var fieldMargins: List<Double> = emptyList()
  var searchingFieldMargins: List<Double> = emptyList()
  var cancelMargins: List<Double> = emptyList()
  var searchingCancelMargins: List<Double> = emptyList()
  var animatesChanges = true
  var leadingViewJSON: String? = null
  var trailingAccessoryViewsJSON: String? = null
  var showsLeadingView = false
  var showsTrailingAccessoryViews = false
  var appearanceStyleJSON: String? = null
  var cancelButtonFontJSON: String? = null
  var showsCancel = false
  /** The core navigation field preset (`CYLSearchBarView.applyNavigationFieldStyle()`), applied last in `applyQMUIStyle`. */
  var navigationFieldStyle = false
  /** The BottomSearchBar style (`CYLSearchBarView.applyBottomSearchBarStyle()`); the bar then owns its leading and close buttons. */
  var bottomSearchBarStyle = false
  private var appliedAppearance: Pair<Boolean, String?>? = null
  private var appliedLeading: String? = null
  private var appliedTrailing: String? = null
  private var shownLeading: Boolean? = null
  private var shownTrailing: Boolean? = null
  private var shownCancel: Boolean? = null

  /** The look of the default search button as JSON (`searchButtonLookJSON`). */
  var searchButtonLookJSON: String? = null

  /** Whether JavaScript decides about each submit (`asksBeforeSubmit`). */
  var asksBeforeSubmit = false
    set(value) {
      field = value
      submitGate.asks = value
    }

  private val submitGate = CylsearchSubmitGate({ bar }) { text -> emit("topShouldSubmitText", "text" to text) }

  /** The `approveSubmit` command. */
  fun approveSubmit(text: String) = submitGate.approve(text)

  override fun searchBarViewShouldSubmitText(searchBarView: CYLSearchBarView, text: String): Boolean = submitGate.allows(text)

  /** The `requestState` command: what the bar shows now, as the `onBarState` event. */
  fun sendState(requestId: Int) = emit(
    "topBarState",
    "requestId" to requestId,
    "selectedIndex" to bar.selectedIndex,
    "selectedSearchIndex" to bar.selectedSearchIndex,
    "isEditingNewSearch" to bar.isEditingNewSearch,
    "isBackButtonShown" to bar.isBackButtonShown,
    "backButtonProgress" to bar.backButtonProgress.toDouble(),
    "isEmbeddedInNavigationBar" to bar.embedsInToolbar,
  )

  private fun applySearchButtonLook() {
    val json = searchButtonLookJSON?.takeIf { it.isNotEmpty() }?.let { runCatching { JSONObject(it) }.getOrNull() }
    bar.setSearchButtonLook(json?.keys()?.asSequence()?.associateWith { key -> plain(json.opt(key)) } ?: emptyMap())
  }

  /** The optional settings of the bar as JSON (`optionsJSON`), applied after the other props. */
  var optionsJSON: String? = null
  private var barOptions: CylsearchBarOptions? = null
  private var optionsBar: CYLSearchBarView? = null

  /** A parser for the bar on screen: `editingBar` swaps the bar, and the new one starts from its own values. */
  private fun optionsOfBar(): CylsearchBarOptions {
    barOptions?.takeIf { optionsBar === bar }?.let { return it }
    val target = bar
    return CylsearchBarOptions(target) { location, done -> cylLoadImage(reactContext, location, done) }.also {
      barOptions = it
      optionsBar = target
    }
  }

  private fun applyOptions() {
    val json = optionsJSON?.takeIf { it.isNotEmpty() }?.let { runCatching { JSONObject(it) }.getOrNull() }
    val values = json?.keys()?.asSequence()?.associateWith { key -> plain(json.opt(key)) } ?: emptyMap()
    optionsOfBar().apply(values)
  }

  private fun plain(value: Any?): Any? = when (value) {
    JSONObject.NULL -> null
    is JSONArray -> (0 until value.length()).map { plain(value.opt(it)) }
    else -> value
  }

  override fun searchBarViewShouldBeginEditing(searchBarView: CYLSearchBarView): Boolean = barOptions?.isEditable ?: true

  override fun searchBarViewDidTapWhileNotEditable(searchBarView: CYLSearchBarView) = emit("topTapWhileNotEditable")

  override fun searchBarViewVoiceButtonClicked(searchBarView: CYLSearchBarView) = emit("topVoiceButtonTap")

  override fun searchBarViewNavigationButtonClicked(searchBarView: CYLSearchBarView) = emit("topNavigationButtonTap")

  override fun searchBarViewBackButtonClicked(searchBarView: CYLSearchBarView) = emit("topBackButtonClicked")

  override fun searchBarViewForwardButtonClicked(searchBarView: CYLSearchBarView) = emit("topForwardButtonClicked")

  override fun searchBarViewStopButtonClicked(searchBarView: CYLSearchBarView) = emit("topStopButtonClicked")

  override fun searchBarViewDidChangeIconified(searchBarView: CYLSearchBarView, iconified: Boolean) =
    emit("topIconifiedChange", "iconified" to iconified)

  /** The `preset` prop. */
  var presetName: String? = null
  private var appliedPreset: CYLSearchBarPreset? = null

  // A preset resets the whole field look, so it comes first and only when it changes: the appearance and the options
  // are put on it again. While it is set, the plain look props are not applied.
  private fun applyPresetProp() {
    val preset = CYLSearchBarPreset.entries.firstOrNull { it.name.equals(presetName, ignoreCase = true) }
    if (preset != appliedPreset) {
      appliedPreset = preset
      if (preset != null) {
        if (restoreFieldLook == null) restoreFieldLook = bar.saveFieldLook()
        bar.applyPreset(preset)
      } else {
        restoreFieldLook?.invoke()
        restoreFieldLook = null
        // React Native sends a prop only when it changes: write what arrived while the preset decided.
        applyPlainLook()
      }
      appliedAppearance = null
      barOptions?.forgetApplied()
    }
  }

  /** The preset decides these while it is set. */
  val usesPreset: Boolean get() = appliedPreset != null

  private var restoreFieldLook: (() -> Unit)? = null

  /** The `fieldShadowOpacity`, `searchBarStyle` and `showsSearchIcon` props; null until JavaScript sends one. */
  var fieldShadowProp: Float? = null
  var searchBarStyleProp: CYLSearchBarStyle? = null
  var showsSearchIconProp: Boolean? = null

  /** Writes those props to the bar, unless a preset decides them. */
  fun applyPlainLook() {
    if (usesPreset) return
    fieldShadowProp?.let { bar.fieldShadowOpacity = it }
    searchBarStyleProp?.let { bar.searchBarStyle = it }
    showsSearchIconProp?.let { shows ->
      bar.searchIcon = if (shows) ContextCompat.getDrawable(context, com.cyl.search.R.drawable.cyl_search_ic_search) else null
    }
  }

  /** Called once per prop update (the manager's onAfterUpdateTransaction). */
  fun applyQMUIStyle() {
    if (bottomSearchBarStyle) bar.applyBottomSearchBarStyle()
    applyPresetProp()
    val appearance = usesDefaultAppearance to appearanceStyleJSON
    if (appearance != appliedAppearance) {
      appliedAppearance = appearance
      if (usesDefaultAppearance) bar.applyDefaultAppearance()
      appearanceStyleJSON?.takeIf { it.isNotEmpty() }?.let { runCatching { applyAppearance(JSONObject(it)) } }
    }
    placeholderProp?.takeIf { it.isNotEmpty() }?.let { bar.placeholder = it }
    parseColor(placeholderColor)?.let { bar.placeholderColor = it }
    parseColor(textColor)?.let { bar.textColor = it }
    if (!usesPreset) bar.centersPlaceholder = centersPlaceholder
    val field = rect(fieldMargins)
    val fieldActive = rect(searchingFieldMargins)
    val cancel = rect(cancelMargins)
    val cancelActive = rect(searchingCancelMargins)
    bar.textFieldMarginsProvider = if (fieldMargins.isEmpty() && searchingFieldMargins.isEmpty()) null else { b, active -> if (active && searchingFieldMargins.isNotEmpty()) fieldActive else field }
    bar.cancelButtonMarginsProvider = if (cancelMargins.isEmpty() && searchingCancelMargins.isEmpty()) null else { b, active -> if (active && searchingCancelMargins.isNotEmpty()) cancelActive else cancel }
    bar.applyCancelButtonFont(cancelButtonFontJSON)
    // The margins of the options (iOS leadingViewMargins / trailingAccessoryViewsMargins) are the views' own margins.
    val leadingMargins = optionMargins("leadingViewMargins")
    val trailingMargins = optionMargins("trailingAccessoryViewsMargins")
    val leading = "$leadingViewJSON|$leadingMargins"
    if (leading != appliedLeading) {
      appliedLeading = leading
      bar.leadingView = accessory(leadingViewJSON, start = 8, margins = leadingMargins)
    }
    val trailing = "$trailingAccessoryViewsJSON|$trailingMargins"
    if (trailing != appliedTrailing) {
      appliedTrailing = trailing
      val specs = runCatching { JSONArray(trailingAccessoryViewsJSON) }.getOrNull()
      bar.trailingAccessoryViews = (0 until (specs?.length() ?: 0)).mapNotNull {
        accessory(specs?.optJSONObject(it)?.toString(), end = 8, margins = trailingMargins)
      }
    }
    // Changes of the shown state animate once the first one is on screen (setShows...(_:animated:)).
    if (!bar.isBottomSearchBar && shownLeading != showsLeadingView) {
      bar.setShowsLeadingView(showsLeadingView, animatesChanges && shownLeading != null)
      shownLeading = showsLeadingView
    }
    if (shownTrailing != showsTrailingAccessoryViews) {
      bar.setShowsTrailingAccessoryViews(showsTrailingAccessoryViews, animatesChanges && shownTrailing != null)
      shownTrailing = showsTrailingAccessoryViews
    }
    if (!bar.isBottomSearchBar && shownCancel != showsCancel) {
      bar.setShowsCancelButton(showsCancel, animatesChanges && shownCancel != null)
      shownCancel = showsCancel
    }
    if (navigationFieldStyle && !usesPreset && !bar.isBottomSearchBar) bar.applyNavigationFieldStyle()
    applyURLField()
    applySearchButtonLook()
    applyOptions()
    // The scope bar of `scopeButtonTitles` is rebuilt when the titles change, so its listener is set after every update.
    bar.segmentedControl?.setOnCheckedChangeListener { group, checkedId ->
      val index = group.indexOfChild(group.findViewById(checkedId))
      if (index >= 0) emit("topScopeChange", "index" to index)
    }
  }

  /** An inset option of `optionsJSON` ([top, left, bottom, right] in dp) as the Rect(left, top, right, bottom) of the core. */
  private fun optionMargins(key: String): Rect {
    val json = optionsJSON?.takeIf { it.isNotEmpty() }?.let { runCatching { JSONObject(it) }.getOrNull() } ?: return Rect()
    val values = json.optJSONArray(key) ?: return Rect()
    return rect((0 until values.length()).map { values.optDouble(it, 0.0) })
  }

  private fun parseColor(value: String?): Int? = cylParseColor(value)

  /** [top, left, bottom, right] as the Rect(left, top, right, bottom) of the core, in dp. */
  private fun rect(values: List<Double>): Rect =
    if (values.size < 4) Rect() else Rect(values[1].toInt(), values[0].toInt(), values[3].toInt(), values[2].toInt())

  private var appearanceGeneration = 0

  // The style at once; its images as they load, unless another style came first or the options set that image.
  private fun applyAppearance(json: JSONObject) {
    appearanceFromJSON(json).applyTo(bar)
    val generation = ++appearanceGeneration
    val target = bar
    val options = optionsJSON?.takeIf { it.isNotEmpty() }?.let { runCatching { JSONObject(it) }.getOrNull() }
    fun image(key: String, option: String?, set: (android.graphics.drawable.Drawable) -> Unit) {
      val location = json.optString(key).takeIf { it.isNotEmpty() } ?: return
      if (option != null && options?.has(option) == true) return
      cylLoadImage(reactContext, location) { drawable ->
        if (drawable != null && generation == appearanceGeneration && target === bar) set(drawable)
      }
    }
    image("searchIconImage", null) { target.searchIcon = it }
    image("clearIconImage", "clearImage") { target.clearImage = it }
    image("textFieldBackgroundImage", "fieldBackgroundImage") { target.fieldBackgroundImage = it }
    image("barBackgroundImage", null) { target.background = it }
  }

  private fun appearanceFromJSON(json: JSONObject) = CYLSearchBarAppearance().also { a ->
    parseColor(json.optString("fieldBorderColor"))?.let { a.fieldBorderColor = it }
    parseColor(json.optString("barBackgroundColor"))?.let { a.barBackgroundColor = it }
    parseColor(json.optString("barBorderColor"))?.let { a.barBorderColor = it }
    if (json.has("hidesBarBackground")) a.hidesBarBackground = json.optBoolean("hidesBarBackground", true)
    json.optJSONObject("font")?.let { font ->
      if (font.has("size")) a.fontSize = font.optDouble("size").toFloat()
      font.optString("weight").takeIf { it.isNotEmpty() }?.let { a.font = cylTypeface(cylFontWeight(it)) }
    }
    parseColor(json.optString("textColor"))?.let { a.textColor = it }
    parseColor(json.optString("placeholderColor"))?.let { a.placeholderColor = it }
    parseColor(json.optString("tintColor"))?.let { a.tintColor = it }
    parseColor(json.optString("fieldBackgroundColor"))?.let { a.fieldBackgroundColor = it }
    json.optString("cancelTitle").takeIf { it.isNotEmpty() }?.let { a.cancelTitle = it }
    if (json.has("fieldCornerRadius")) a.fieldCornerRadius = json.optDouble("fieldCornerRadius").toFloat()
    if (json.has("fontSize")) a.fontSize = json.optDouble("fontSize").toFloat()
  }

  /** The accessory of a JSON spec: a stroked rounded square (QDSearchBarViewController's 30 x 30 view). */
  private fun accessory(json: String?, start: Int = 0, end: Int = 0, margins: Rect = Rect()): View? {
    if (json.isNullOrEmpty()) return null
    val spec = runCatching { JSONObject(json) }.getOrNull() ?: return null
    val density = resources.displayMetrics.density
    val size = (spec.optDouble("size", 30.0) * density).toInt()
    val view = View(context)
    view.background = GradientDrawable().apply {
      cornerRadius = 6 * density
      setStroke((3 * density).toInt(), parseColor(spec.optString("color")) ?: Color.rgb(0, 122, 255))
    }
    view.contentDescription = spec.optString("label")
    // The gap to the field is the view's own margin (the core's accessory margins are deprecated).
    view.layoutParams = LayoutParams(size, size).apply {
      marginStart = ((start + margins.left) * density).toInt()
      marginEnd = ((end + margins.right) * density).toInt()
      topMargin = (margins.top * density).toInt()
      bottomMargin = (margins.bottom * density).toInt()
    }
    return view
  }

  override fun searchBarViewDidSelectItem(searchBarView: CYLSearchBarView, item: CYLSearchBarItem) =
    emit("topItemSelect", "index" to item.index, "selected" to item.isSelected)

  private var itemsJSON: String = ""

  /**
   * Rebuilds the items when JavaScript sends other ones, so a re-render keeps the native selection.
   */
  fun setItemsJSON(value: String?) {
    val json = value.orEmpty()
    if (json == itemsJSON) return
    itemsJSON = json
    val array = runCatching { JSONArray(json) }.getOrNull()
    // A change of animationLoops or animationSpeed alone keeps the items (the core's setItems).
    bar.setItems(if (array == null) emptyList() else (0 until array.length()).mapNotNull { array.optJSONObject(it)?.toMap() })
  }

  /** The `restartItemAnimation` command: plays the animation of the item at `index` again from the start. */
  fun restartItemAnimation(index: Int) {
    bar.items.getOrNull(index)?.restartAnimation()
  }

  /**
   * The `goBack` command (for the hardware back key): what a tap on the back arrow does, the arrow slides out first
   * (animated with `animatesBackButton`), then `onBackButtonTap`; without a back arrow the event is sent at once.
   */
  fun goBack() {
    if (shownBack == true) bar.hideBackButton(animatesBackButton) { emit("topBackButtonTap") } else emit("topBackButtonTap")
  }

  private var appliedSearches: List<String>? = null
  private var applyingSearches = false

  /**
   * The `mode` prop: "multiple" shows several searches side by side; turning it on applies the `searches` prop again.
   */
  fun setMode(value: String?) {
    val mode = if (value == "multiple") CYLSearchBarMode.Multiple else CYLSearchBarMode.Single
    if (mode == bar.mode) return
    bar.mode = mode
    appliedSearches?.let { applySearches(it) }
  }

  /**
   * The `searches` prop: replaces the native searches only when JavaScript sends another list, so a re-render keeps
   * the searches typed natively.
   */
  fun setSearches(value: List<String>) {
    if (value == appliedSearches) return
    appliedSearches = value
    applySearches(value)
  }

  private fun applySearches(values: List<String>) {
    // The list JavaScript keeps from the events is already on screen: nothing to rebuild.
    if (bar.mode != CYLSearchBarMode.Multiple || values == bar.searches) return
    applyingSearches = true
    try {
      for (index in bar.searches.indices.reversed()) bar.removeSearch(index)
      values.forEach { bar.addSearch(it) }
    } finally {
      applyingSearches = false
    }
  }

  private fun JSONObject.toMap(): Map<String, Any?> = keys().asSequence().associateWith { key -> plain(opt(key)) }

  // Last: attachBar reads the properties declared above, which are initialised in declaration order.
  init {
    attachBar()
  }
}
