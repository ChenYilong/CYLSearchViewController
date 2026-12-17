package com.cyl.search.flutter_cylsearch

import android.graphics.Rect
import android.graphics.drawable.Drawable
import android.text.InputType
import android.view.inputmethod.EditorInfo
import com.cyl.search.CYLSearchBarExpansionAnimation
import com.cyl.search.CYLSearchBarIconPosition
import com.cyl.search.CYLSearchBarNavigationIcon
import com.cyl.search.CYLSearchBarView
import com.cyl.search.CYLTextAutocapitalizationType
import com.cyl.search.CYLTextAutocorrectionType

/**
 * The optional settings of a `CYLSearchBarView` that the host sends as one map, under the iOS names. A key that is left
 * out keeps what the core has; a key that was sent and then left out gets back the value it had before the first one.
 */
internal class CYLFlutterBarOptions(
    private val bar: CYLSearchBarView,
    private val loadImage: (String, (Drawable?) -> Unit) -> Unit,
) {
    private val applied = HashMap<String, Any>()
    private val restores = HashMap<String, () -> Unit>()
    private var options: Map<*, *> = emptyMap<Any, Any>()

    /**
     * The host's `isEditable`: false makes a tap report `searchBarViewDidTapWhileNotEditable` instead of editing.
     */
    var isEditable = true
        private set

    /** Forgets what was applied, after the bar's look was reset: the next `apply` sets every value again. */
    fun forgetApplied() = applied.clear()

    /**
     * Applies `values`; call it after the host's other settings, so a value sent here wins over a preset.
     */
    fun apply(values: Map<*, *>) {
        options = values
        isEditable = values["isEditable"] != false
        set("cursorColor", { bar.cursorColor }, { bar.cursorColor = it }, ::int)
        set("fieldHeight", { bar.fieldHeight }, { bar.fieldHeight = it }, ::float)
        set("contentInsets", { Rect(bar.contentInsets) }, { bar.contentInsets = it }, ::insets)
        set("fieldBorderWidth", { bar.fieldBorderWidth }, { bar.fieldBorderWidth = it }, ::float)
        set("searchIconTintColor", { bar.searchIconTintColor }, { bar.searchIconTintColor = it }, ::int)
        set("itemTintColor", { bar.itemTintColor }, { bar.itemTintColor = it }, ::int)
        set("cancelButtonEndsEditing", { bar.cancelButtonEndsEditing }, { bar.cancelButtonEndsEditing = it }, ::bool)
        set("clearsTextOnCancel", { bar.clearsTextOnCancel }, { bar.clearsTextOnCancel = it }, ::bool)
        set("clearsTextOnEndEditing", { bar.clearsTextOnEndEditing }, { bar.clearsTextOnEndEditing = it }, ::bool)
        set("navigationIcon", { bar.navigationIcon }, { bar.navigationIcon = it }) { named<CYLSearchBarNavigationIcon>(it) }
        set("navigationAccessibilityLabel", { bar.navigationAccessibilityLabel }, { bar.navigationAccessibilityLabel = it }, ::string)
        set("navigationBackgroundColor", { bar.navigationBackgroundColor }, { bar.navigationBackgroundColor = it }, ::int)
        set("navigationShadowOpacity", { bar.navigationShadowOpacity }, { bar.navigationShadowOpacity = it }, ::float)
        set("showsVoiceButton", { bar.showsVoiceButton }, { bar.showsVoiceButton = it }, ::bool)
        set("showsSubmitButton", { bar.showsSubmitButton }, { bar.showsSubmitButton = it }, ::bool)
        set("keyboardType", { bar.keyboardType }, { bar.keyboardType = it }, ::inputType)
        set("returnKeyType", { bar.returnKeyType }, { bar.returnKeyType = it }, ::imeAction)
        set("autocapitalizationType", { bar.autocapitalizationType }, { bar.autocapitalizationType = it }) {
            named<CYLTextAutocapitalizationType>(if (it == "characters") "allCharacters" else it)
        }
        set("autocorrectionType", { bar.autocorrectionType }, { bar.autocorrectionType = it }) {
            named<CYLTextAutocorrectionType>(if (it == "systemDefault") "default" else it)
        }
        set("isSecureTextEntry", { bar.isSecureTextEntry }, { bar.isSecureTextEntry = it }, ::bool)
        set("maximumTextLength", { bar.maximumTextLength }, { bar.maximumTextLength = it }, ::int)
        set("iconifiedByDefault", { bar.iconifiedByDefault }, { bar.iconifiedByDefault = it }, ::bool)
        set("expansionAnimation", { bar.expansionAnimation }, { bar.expansionAnimation = it }) { named<CYLSearchBarExpansionAnimation>(it) }
        set("iconPosition", { bar.iconPosition }, { bar.iconPosition = it }) { named<CYLSearchBarIconPosition>(it) }
        set("animationDuration", { bar.animationDuration }, { bar.animationDuration = it }) { (it as? Number)?.toDouble() }
        set("minimumTextLength", { bar.minimumTextLength }, { bar.minimumTextLength = it }, ::int)
        set("searchIndicatorColor", { bar.searchIndicatorColor }, { bar.searchIndicatorColor = it }, ::int)
        set("unselectedSearchAlpha", { bar.unselectedSearchAlpha }, { bar.unselectedSearchAlpha = it }, ::float)
        set("searchFieldWidth", { bar.searchFieldWidth }, { bar.searchFieldWidth = it }, ::float)
        set("dismissesKeyboardOnOutsideTouch", { bar.dismissesKeyboardOnOutsideTouch }, { bar.dismissesKeyboardOnOutsideTouch = it }, ::bool)
        set("showsCancelButtonWhenEditing", { bar.showsCancelButtonWhenEditing }, { bar.showsCancelButtonWhenEditing = it }, ::bool)
        set("selectsAllOnFocus", { bar.selectsAllOnFocus }, { bar.selectsAllOnFocus = it }, ::bool)
        set("isURLField", { bar.isURLField }, { bar.isURLField = it }, ::bool)
        set("alwaysEnablesCancelButton", { bar.alwaysEnablesCancelButton }, { bar.alwaysEnablesCancelButton = it }, ::bool)
        set("usedAsTableHeaderView", { bar.usedAsTableHeaderView }, { bar.usedAsTableHeaderView = it }, ::bool)
        set("scopeButtonTitles", { bar.scopeButtonTitles }, { bar.scopeButtonTitles = it }, ::strings)
        set("searchIconLoadProgress", { bar.searchIconLoadProgress }, { bar.searchIconLoadProgress = it }, ::float)
        set("preferredSearchIconEngine", { bar.preferredSearchIconEngine }, { bar.preferredSearchIconEngine = it }, ::string)
        set("searchIconAnimatesFramesWithoutEngine", { bar.searchIconAnimatesFramesWithoutEngine }, { bar.searchIconAnimatesFramesWithoutEngine = it }, ::bool)
        image("navigationImage") { bar.navigationImage = it }
        image("voiceImage") { bar.voiceImage = it }
        image("submitImage") { bar.submitImage = it }
        image("clearImage") { bar.clearImage = it }
        image("newSearchImage") { bar.newSearchImage = it }
        image("removeSearchImage") { bar.removeSearchImage = it }
        image("fieldBackgroundImage") { bar.fieldBackgroundImage = it }
        set("isIconified", { bar.isIconified }, { bar.isIconified = it }, ::bool)
    }

    /** The user changes these too, so only a new value from the host sets them again. */
    private val movedByTheUser = setOf("isIconified")

    private fun <T> set(
        key: String,
        get: () -> T,
        set: (T) -> Unit,
        read: (Any) -> T?,
    ) {
        val raw = options[key]
        if (raw == null) {
            applied.remove(key)
            restores.remove(key)?.invoke()
            return
        }
        if (key in movedByTheUser && applied[key] == raw) return
        val value = read(raw)
        if (value == null) {
            // A value this platform has no counterpart for (a Flutter-only return key): back to what the core had.
            applied.remove(key)
            restores.remove(key)?.invoke()
            return
        }
        if (key !in restores) {
            val original = get()
            restores[key] = { set(original) }
        }
        applied[key] = raw
        if (get() != value) set(value)
    }

    /**
     * An image is loaded once per location; a load that finishes after another value was sent is dropped. Taking it back sets
     * null, the core's own icon: the getters answer that icon for null, so reading it first and writing it back would pin it.
     */
    private fun image(key: String, set: (Drawable?) -> Unit) {
        val location = (options[key] as? String)?.takeIf { it.isNotEmpty() }
        if (location == applied[key]) return
        if (location == null) {
            applied.remove(key)
            set(null)
            return
        }
        applied[key] = location
        loadImage(location) { drawable -> if (applied[key] == location) set(drawable) }
    }

    private fun bool(raw: Any) = raw as? Boolean

    private fun int(raw: Any) = (raw as? Number)?.toInt()

    private fun float(raw: Any) = (raw as? Number)?.toFloat()

    private fun string(raw: Any) = raw as? String

    private fun strings(raw: Any) = (raw as? List<*>)?.filterIsInstance<String>()

    /** [left, top, right, bottom] in dp. */
    private fun insets(raw: Any): Rect? {
        val values = (raw as? List<*>)?.mapNotNull { (it as? Number)?.toInt() } ?: return null
        return if (values.size == 4) Rect(values[0], values[1], values[2], values[3]) else null
    }

    private inline fun <reified T : Enum<T>> named(raw: Any): T? =
        enumValues<T>().firstOrNull { it.name.equals(raw as? String, ignoreCase = true) }

    private fun inputType(raw: Any): Int? = when (raw) {
        "text" -> InputType.TYPE_CLASS_TEXT
        "emailAddress" -> InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS
        "url" -> InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_URI
        "phone" -> InputType.TYPE_CLASS_PHONE
        "number" -> InputType.TYPE_CLASS_NUMBER
        "decimal" -> InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_FLAG_DECIMAL
        else -> null
    }

    private fun imeAction(raw: Any): Int? = when (raw) {
        "search" -> EditorInfo.IME_ACTION_SEARCH
        "go" -> EditorInfo.IME_ACTION_GO
        "done" -> EditorInfo.IME_ACTION_DONE
        "send" -> EditorInfo.IME_ACTION_SEND
        "next" -> EditorInfo.IME_ACTION_NEXT
        else -> null
    }
}
