package com.cylsearch

import androidx.core.content.ContextCompat
import com.cyl.search.CYLSearchBarBackForwardButtonStyle
import com.cyl.search.CYLSearchBarCancelButtonStyle
import com.cyl.search.CYLSearchURLCompletion
import com.cyl.search.CYLSearchBarSearchButtonStyle
import com.cyl.search.CYLSearchBarStyle
import com.facebook.react.bridge.ReadableArray
import com.facebook.react.module.annotations.ReactModule
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManagerDelegate
import com.facebook.react.uimanager.annotations.ReactProp
import com.facebook.react.viewmanagers.CylsearchBarViewManagerDelegate
import com.facebook.react.viewmanagers.CylsearchBarViewManagerInterface

/**
 * The search bar (`CylsearchBarView` in JavaScript).
 */
@ReactModule(name = CylsearchBarViewManager.NAME)
class CylsearchBarViewManager : SimpleViewManager<CylsearchBarView>(), CylsearchBarViewManagerInterface<CylsearchBarView> {
  private val delegate = CylsearchBarViewManagerDelegate(this)

  @ReactProp(name = "cancelButtonStyle")
  override fun setCancelButtonStyle(view: CylsearchBarView, value: String?) {
    view.cancelButtonStyle =
      if (value.equals("icon", ignoreCase = true)) CYLSearchBarCancelButtonStyle.Icon else CYLSearchBarCancelButtonStyle.Text
  }

  @ReactProp(name = "searchIconLoadProgress", defaultDouble = 0.0)
  override fun setSearchIconLoadProgress(view: CylsearchBarView, value: Double) {
    view.searchIconLoadProgress = value.toFloat()
  }

  @ReactProp(name = "preferredSearchIconEngine")
  override fun setPreferredSearchIconEngine(view: CylsearchBarView, value: String?) {
    view.preferredSearchIconEngine = value?.takeIf { it.isNotEmpty() }
  }

  @ReactProp(name = "searchIconAnimatesFramesWithoutEngine", defaultBoolean = true)
  override fun setSearchIconAnimatesFramesWithoutEngine(view: CylsearchBarView, value: Boolean) {
    view.searchIconAnimatesFramesWithoutEngine = value
  }

  @ReactProp(name = "searchEngineURLTemplate")
  override fun setSearchEngineURLTemplate(view: CylsearchBarView, value: String?) {
    view.searchEngineURLTemplate = value ?: CYLSearchURLCompletion.DEFAULT_SEARCH_ENGINE_URL_TEMPLATE
  }

  override fun getDelegate(): ViewManagerDelegate<CylsearchBarView> = delegate
  override fun getName() = NAME
  override fun createViewInstance(context: ThemedReactContext) = CylsearchBarView(context)

  @ReactProp(name = "placeholder")
  override fun setPlaceholder(view: CylsearchBarView, value: String?) {
    view.bar.placeholder = value
    view.placeholderProp = value
  }

  @ReactProp(name = "text")
  override fun setText(view: CylsearchBarView, value: String?) {
    value?.takeIf { it.isNotEmpty() && it != view.bar.text }?.let {
      view.bar.text = it
      // An editing bar given a text is renaming: the keyboard rises with the title selected (iOS beginRenaming).
      if (view.bar.isEditingBar) {
        view.bar.showKeyboard()
        view.bar.textField.selectAll()
      }
    }
  }

  @ReactProp(name = "showsCancelButton")
  override fun setShowsCancelButton(view: CylsearchBarView, value: Boolean) {
    view.showsCancel = value
  }

  @ReactProp(name = "preset")
  override fun setPreset(view: CylsearchBarView, value: String?) { view.presetName = value }

  @ReactProp(name = "fieldShadowOpacity", defaultDouble = 0.06)
  override fun setFieldShadowOpacity(view: CylsearchBarView, value: Double) {
    view.fieldShadowProp = value.toFloat()
    view.applyPlainLook()
  }

  @ReactProp(name = "searchBarStyle")
  override fun setSearchBarStyle(view: CylsearchBarView, value: String?) {
    view.searchBarStyleProp = if (value == "bordered") CYLSearchBarStyle.Bordered else CYLSearchBarStyle.Plain
    view.applyPlainLook()
  }

  // The back and forward buttons of the URL style (`showsBackForwardButtons`, `canGoBack`, `canGoForward`, `backForwardButtonStyle`).
  @ReactProp(name = "showsBackForwardButtons", defaultBoolean = false)
  override fun setShowsBackForwardButtons(view: CylsearchBarView, value: Boolean) { view.showsBackForwardButtons = value }

  @ReactProp(name = "canGoBack", defaultBoolean = true)
  override fun setCanGoBack(view: CylsearchBarView, value: Boolean) { view.canGoBack = value }

  @ReactProp(name = "canGoForward", defaultBoolean = true)
  override fun setCanGoForward(view: CylsearchBarView, value: Boolean) { view.canGoForward = value }

  @ReactProp(name = "backForwardButtonStyle")
  override fun setBackForwardButtonStyle(view: CylsearchBarView, value: String?) {
    view.backForwardButtonStyle =
      if (value.equals("liquidGlass", ignoreCase = true)) CYLSearchBarBackForwardButtonStyle.LiquidGlass else CYLSearchBarBackForwardButtonStyle.Flat
  }

  /**
   * The URL field preset (`applyURLFieldInput()`): kept on the view and applied by `applyQMUIStyle` after the update, before
   * `selectsAllOnFocus`, `isURLField` and the options.
   */
  @ReactProp(name = "urlFieldInput", defaultBoolean = false)
  override fun setUrlFieldInput(view: CylsearchBarView, value: Boolean) { view.urlFieldInput = value }

  /**
   * `selectsAllOnFocus`: written by `applyQMUIStyle` after the preset.
   */
  @ReactProp(name = "selectsAllOnFocus", defaultBoolean = false)
  override fun setSelectsAllOnFocus(view: CylsearchBarView, value: Boolean) { view.selectsAllOnFocus = value }

  /**
   * `isURLField`: written by `applyQMUIStyle` after the preset.
   */
  @ReactProp(name = "isURLField", defaultBoolean = false)
  override fun setIsURLField(view: CylsearchBarView, value: Boolean) { view.isURLField = value }

  /**
   * `isLoading`: the default search button is a stop button while it is true.
   */
  @ReactProp(name = "isLoading", defaultBoolean = false)
  override fun setIsLoading(view: CylsearchBarView, value: Boolean) { view.isLoading = value }

  @ReactProp(name = "bottomSearchBarStyle", defaultBoolean = false)
  override fun setBottomSearchBarStyle(view: CylsearchBarView, value: Boolean) { view.bottomSearchBarStyle = value }

  @ReactProp(name = "navigationFieldStyle", defaultBoolean = false)
  override fun setNavigationFieldStyle(view: CylsearchBarView, value: Boolean) { view.navigationFieldStyle = value }

  // The core's default search button (iOS and Android `showsSearchButton`, `searchButtonStyle`, `searchButtonTitle`, `searchButtonHandler`).
  @ReactProp(name = "showsSearchButton", defaultBoolean = true)
  override fun setShowsSearchButton(view: CylsearchBarView, value: Boolean) { view.bar.showsSearchButton = value }

  @ReactProp(name = "searchButtonStyle")
  override fun setSearchButtonStyle(view: CylsearchBarView, value: String?) {
    view.bar.searchButtonStyle = if (value == "text") CYLSearchBarSearchButtonStyle.Text else CYLSearchBarSearchButtonStyle.Icon
  }

  @ReactProp(name = "searchButtonTitle")
  override fun setSearchButtonTitle(view: CylsearchBarView, value: String?) { view.bar.searchButtonTitle = value?.takeIf { it.isNotEmpty() } }

  @ReactProp(name = "searchButtonImage")
  override fun setSearchButtonImage(view: CylsearchBarView, value: String?) { view.setSearchButtonImage(value) }

  @ReactProp(name = "hasSearchButtonHandler", defaultBoolean = false)
  override fun setHasSearchButtonHandler(view: CylsearchBarView, value: Boolean) {
    view.bar.searchButtonHandler = if (value) ({ bar -> view.sendSearchButtonTap(bar.text.orEmpty()) }) else null
  }

  @ReactProp(name = "focusesOnAppear", defaultBoolean = false)
  override fun setFocusesOnAppear(view: CylsearchBarView, value: Boolean) { view.bar.focusesOnAppear = value }

  @ReactProp(name = "pageDepth", defaultInt = -1)
  override fun setPageDepth(view: CylsearchBarView, value: Int) { view.bar.pageDepth = value.takeIf { it >= 0 } }

  @ReactProp(name = "showsSearchIcon", defaultBoolean = false)
  override fun setShowsSearchIcon(view: CylsearchBarView, value: Boolean) {
    view.showsSearchIconProp = value
    view.applyPlainLook()
  }

  @ReactProp(name = "embedsInNavigationBar", defaultBoolean = true)
  override fun setEmbedsInNavigationBar(view: CylsearchBarView, value: Boolean) {
    view.embedsInNavigationBar = value
  }

  @ReactProp(name = "showsBackButton")
  override fun setShowsBackButton(view: CylsearchBarView, value: Boolean) {
    view.showsBackButton = value
  }

  @ReactProp(name = "pushesOnTap", defaultBoolean = false)
  override fun setPushesOnTap(view: CylsearchBarView, value: Boolean) { view.pushesOnTap = value }

  @ReactProp(name = "animatesBackButton", defaultBoolean = true)
  override fun setAnimatesBackButton(view: CylsearchBarView, value: Boolean) { view.animatesBackButton = value }

  @ReactProp(name = "editingBar")
  override fun setEditingBar(view: CylsearchBarView, value: Boolean) = view.setEditingBar(value)

  @ReactProp(name = "actionTitle")
  override fun setActionTitle(view: CylsearchBarView, value: String?) {
    view.actionTitle = value.orEmpty()
  }

  @ReactProp(name = "itemsJSON")
  override fun setItemsJSON(view: CylsearchBarView, value: String?) = view.setItemsJSON(value)

  @ReactProp(name = "mode")
  override fun setMode(view: CylsearchBarView, value: String?) = view.setMode(value)

  @ReactProp(name = "searches")
  override fun setSearches(view: CylsearchBarView, value: ReadableArray?) = view.setSearches(value.cylStrings())

  @ReactProp(name = "minimumTextLength", defaultInt = 3)
  override fun setMinimumTextLength(view: CylsearchBarView, value: Int) {
    view.bar.minimumTextLength = maxOf(0, value)
  }

  @ReactProp(name = "usesDefaultAppearance")
  override fun setUsesDefaultAppearance(view: CylsearchBarView, value: Boolean) { view.usesDefaultAppearance = value }

  @ReactProp(name = "centersPlaceholder")
  override fun setCentersPlaceholder(view: CylsearchBarView, value: Boolean) { view.centersPlaceholder = value }

  @ReactProp(name = "placeholderColor")
  override fun setPlaceholderColor(view: CylsearchBarView, value: String?) { view.placeholderColor = value }

  @ReactProp(name = "textColor")
  override fun setTextColor(view: CylsearchBarView, value: String?) { view.textColor = value }

  @ReactProp(name = "fieldMargins")
  override fun setFieldMargins(view: CylsearchBarView, value: ReadableArray?) { view.fieldMargins = value.cylDoubles() }

  @ReactProp(name = "searchingFieldMargins")
  override fun setSearchingFieldMargins(view: CylsearchBarView, value: ReadableArray?) { view.searchingFieldMargins = value.cylDoubles() }

  @ReactProp(name = "cancelMargins")
  override fun setCancelMargins(view: CylsearchBarView, value: ReadableArray?) { view.cancelMargins = value.cylDoubles() }

  @ReactProp(name = "searchingCancelMargins")
  override fun setSearchingCancelMargins(view: CylsearchBarView, value: ReadableArray?) { view.searchingCancelMargins = value.cylDoubles() }

  @ReactProp(name = "animatesChanges", defaultBoolean = true)
  override fun setAnimatesChanges(view: CylsearchBarView, value: Boolean) { view.animatesChanges = value }

  @ReactProp(name = "leadingViewJSON")
  override fun setLeadingViewJSON(view: CylsearchBarView, value: String?) { view.leadingViewJSON = value }

  @ReactProp(name = "trailingAccessoryViewsJSON")
  override fun setTrailingAccessoryViewsJSON(view: CylsearchBarView, value: String?) { view.trailingAccessoryViewsJSON = value }

  @ReactProp(name = "showsLeadingView")
  override fun setShowsLeadingView(view: CylsearchBarView, value: Boolean) { view.showsLeadingView = value }

  @ReactProp(name = "showsTrailingAccessoryViews")
  override fun setShowsTrailingAccessoryViews(view: CylsearchBarView, value: Boolean) { view.showsTrailingAccessoryViews = value }

  @ReactProp(name = "appearanceStyleJSON")
  override fun setAppearanceStyleJSON(view: CylsearchBarView, value: String?) { view.appearanceStyleJSON = value }

  @ReactProp(name = "optionsJSON")
  override fun setOptionsJSON(view: CylsearchBarView, value: String?) { view.optionsJSON = value }

  @ReactProp(name = "cancelButtonFontJSON")
  override fun setCancelButtonFontJSON(view: CylsearchBarView, value: String?) { view.cancelButtonFontJSON = value }

  /** Applies the QMUI options together, after every prop of the update is set. */
  override fun onAfterUpdateTransaction(view: CylsearchBarView) {
    super.onAfterUpdateTransaction(view)
    view.applyQMUIStyle()
  }

  /** The `setActive` command: focus (the keyboard rises) or leave the focus. */
  override fun setActive(view: CylsearchBarView, active: Boolean) {
    if (active) view.bar.showKeyboard() else view.bar.hideKeyboard()
  }

  /** The `restartItemAnimation` command: plays that item's animation again from the start. */
  override fun restartItemAnimation(view: CylsearchBarView, index: Int) = view.restartItemAnimation(index)

  /** The `goBack` command: the back arrow slides out, then `onBackButtonTap` (the hardware back key of the app). */
  override fun goBack(view: CylsearchBarView) = view.goBack()

  /** The `setText` command. */
  override fun setText(view: CylsearchBarView, text: String, submit: Boolean) = view.bar.setText(text, submit)

  /** The `submit` command. */
  override fun submit(view: CylsearchBarView) {
    view.bar.submit()
  }

  /** The `performFirstLevelTap` command. */
  override fun performFirstLevelTap(view: CylsearchBarView) = view.bar.performFirstLevelTap()

  /** The `hideBackButton` command. */
  override fun hideBackButton(view: CylsearchBarView, animated: Boolean) = view.bar.hideBackButton(animated)

  /** The `hideKeyboard` command. */
  override fun hideKeyboard(view: CylsearchBarView) = view.bar.hideKeyboard()

  /** The `setIconified` command. */
  override fun setIconified(view: CylsearchBarView, iconified: Boolean, animated: Boolean) = view.bar.setIconified(iconified, animated)

  /** The `beginNewSearch` command. */
  override fun beginNewSearch(view: CylsearchBarView) = view.bar.beginNewSearch()

  /** The `completeSearch` command. */
  override fun completeSearch(view: CylsearchBarView) = view.bar.completeSearch()

  /** The `selectSearch` command. */
  override fun selectSearch(view: CylsearchBarView, index: Int) = view.bar.selectSearch(index)

  /** The `approveSubmit` command: the host's yes to `onShouldSubmitText`. */
  override fun approveSubmit(view: CylsearchBarView, text: String) = view.approveSubmit(text)

  /** The `requestState` command: `onBarState` answers. */
  override fun requestState(view: CylsearchBarView, requestId: Int) = view.sendState(requestId)

  @ReactProp(name = "searchButtonLookJSON")
  override fun setSearchButtonLookJSON(view: CylsearchBarView, value: String?) { view.searchButtonLookJSON = value }

  @ReactProp(name = "asksBeforeSubmit")
  override fun setAsksBeforeSubmit(view: CylsearchBarView, value: Boolean) { view.asksBeforeSubmit = value }

  /**
   * The views use the activity's theme (DayNight), which follows the system like React Native's color scheme.
   */
  @ReactProp(name = "colorScheme")
  override fun setColorScheme(view: CylsearchBarView, value: String?) = Unit

  companion object {
    const val NAME = "CylsearchBarView"
  }
}
