const { cylSearchBottomBarOffset, cylSearchSelectionOnFocus, cylSearchShouldFocusOnAppear, cylNavigationFieldStyle, cylSearchBarPresetSpec, CYLSearchBarColors, CYLSearchBarView, CYLSearchBarItem, CYLSearchBarMode, CYLSearchBarAppearance, cylInsetsCSS, cylSearchButtonColors, cylSearchButtonHasDivider, cylSearchButtonTrailingInset, CYLSearchBarSearchButtonStyle } = require('../core/CYLSearchBarView');
const { CYLSearchResources, cylFormatString, cylAbsoluteImagePath } = require('../core/CYLSearchResources');

const text = (key) => CYLSearchResources.localizedString(undefined, key);

// The items' default tint, the label color of the color mode (iOS `UIColor.label`).
function defaultItemTint() {
  try {
    const info = wx.getAppBaseInfo ? wx.getAppBaseInfo() : {};
    return info && info.theme === 'dark' ? '#FFFFFF' : '#000000';
  } catch (error) {
    return '#000000';
  }
}

/**
 * The search bar component (iOS `CYLSearchBarView`), drawing a `CYLSearchBarView` (`this.model`). With `mode`
 * "single" (the default): an optional navigation button, the rounded field (the magnifier, the text, the clear
 * button, the voice or submit button, the slot `trailing` and the appended `items`, plain values of
 * `CYLSearchBarItem.item`), then an optional Cancel button. With `mode` "multiple" (was `cyl-multi-search`): the
 * completed searches side by side, the selected one underlined with its remove button, the field of the search being
 * typed, and the new-search button at the end.
 *
 * Events: `textchange` `{ text }` (`{ text, index }` in the "multiple" mode), `submit` `{ text }`, `focuschange`
 * `{ focused }`, `cancel`, `itemselect` `{ item, index, selected }`, `navigationtap`, `voicetap`, `backbuttonclicked` / `forwardbuttonclicked` (`showsBackForwardButtons`, not while `canGoBack` / `canGoForward` is false),
 * `stopbuttonclicked` (the default search button while `isLoading` is true: no `submit` then),
 * `tapwhilenoteditable` (with `editable` false), `iconifiedchange` `{ iconified }`, `scopechange` `{ index, title }`
 * (`scopeButtonTitles`); "multiple" mode:
 * `completesearch` `{ text, index }`, `removesearch` `{ index }`, `selectsearch` `{ text, index }`.
 * Methods: `applyNavigationFieldStyle()`, `applyURLFieldInput()`, `setText(text, submit)`, `setIconified(iconified)`, `showKeyboard()`, `hideKeyboard()`, `performFirstLevelTap()`, `showBackButton(animated)`, `hideBackButton(animated)`,
 * `goBack()`, `submitFromKeyboard()`, `saveFieldLook()`, `setSearchButtonLook(look)`, `selectScopeButton(index)`; "multiple" mode:
 * `beginNewSearch()`, `completeSearch()`, `addSearch(text)`, `selectSearch(index)`, `removeSearch(index)`,
 * `searches()`.
 *
 * Abstract nodes (`componentGenerics`): `cyl-lottie-view`, `cyl-pag-view`, `cyl-rive-view` and `cyl-svga-view`, the
 * animation engines of the items' animated icons. The bar forwards them to CollectionViewClassifyMenu's
 * `<cyl-tag-button>`, which hands them to CYLTabBarController's `<cyl-animated-item>`; the package links no engine (the
 * default, `cyl-animation-placeholder`, plays nothing, so the item's `image` shows). Pass yours with
 * `generic:cyl-svga-view="cyl-svga"` and so on.
 */
Component({
  options: { multipleSlots: true },
  properties: {
    // "single" (one search) or "multiple" (several searches side by side; iOS CYLSearchBarMode).
    mode: { type: String, value: 'single' },
    value: { type: String, value: '', observer: 'onValueChange' },
    placeholder: { type: String, value: '' },
    focus: { type: Boolean, value: false, observer: 'onFocusPropertyChange' },
    // The field focuses itself every time the bar appears on screen (iOS focusesOnAppear, like a viewDidAppear), only on a
    // second-level or deeper page (getCurrentPages().length > 1, never on a first-level page): when the
    // component is attached and every time its page shows (return from another page or from the background). False by default.
    // TODO: iOS takes its moments from CYLDeallocBlockExecutor; no such dependency here until the unified pin pair is announced.
    focusesOnAppear: { type: Boolean, value: false },
    // The page's depth for focusesOnAppear (iOS pageDepth): 0 first-level, 1 or more deeper; -1 reads getCurrentPages().
    pageDepth: { type: Number, value: -1 },
    // A tap on the page outside the field hides the keyboard (iOS dismissesKeyboardOnOutsideTouch), WeChat's own behaviour;
    // false, and always for an editing bar, keeps it (the input's hold-keyboard, base library 2.8.2).
    dismissesKeyboardOnOutsideTouch: { type: Boolean, value: true },
    searchBarStyle: { type: String, value: 'bordered' },
    // The navigation field preset, the Discover look of every screen (iOS applyNavigationFieldStyle()): a bordered capsule
    // (radius 18), a soft shadow (0.06), an opaque white / black fill, no magnifier, 16 text. A page sets this property
    // (or calls the method applyNavigationFieldStyle()) and never the values; a JS method cannot share the property's name.
    navigationFieldStyle: { type: Boolean, value: true, observer: 'onNavigationFieldStyle' },
    // One of the looks the core ships (CYLSearchBarPreset): "navigationField" (the same as `navigationFieldStyle`), "pill",
    // "rounded", "outlined" or "centeredCapsule"; a page names it and never sets the values. Empty: none.
    preset: { type: String, value: '', observer: 'onPreset' },
    searchIcon: { type: String, value: '../images/search.svg' },
    // The magnifier before the text: off in a new bar, and never drawn while the default search button shows.
    showsSearchIcon: { type: Boolean, value: false },
    showsCancelButton: { type: Boolean, value: false },
    // Cancel while the field is being edited, also with showsCancelButton false (iOS showsCancelButtonWhenEditing).
    showsCancelButtonWhenEditing: { type: Boolean, value: false, observer: 'onCancelBehaviourChange' },
    // False dims Cancel and ignores its taps until the field has the focus (iOS alwaysEnablesCancelButton).
    alwaysEnablesCancelButton: { type: Boolean, value: true, observer: 'onCancelBehaviourChange' },
    // The scope bar under the field (iOS scopeButtonTitles): one segment per title, the first selected; a tap sends
    // `scopechange` { index, title }.
    scopeButtonTitles: { type: Array, value: [], observer: 'onScopeTitlesChange' },
    // The look of the default search button as plain values (iOS setSearchButtonLook(_:); the method of the same name).
    searchButtonLook: { type: Object, value: null, observer: 'setSearchButtonLook' },
    // An editing bar (iOS CYLSearchBarView.editingBar): no magnifier, `cancelButtonTitle` ("Add", "Done") is the action;
    // it and the confirm key send `editingsubmit` {text} with the trimmed text.
    editingBar: { type: Boolean, value: false },
    // Pinned to the top of the keyboard (iOS pinToKeyboard(in:)): fixed at the page's bottom, lifted by the keyboard's
    // height (wx.onKeyboardHeightChange); the field does not push the page.
    pinsToKeyboard: { type: Boolean, value: false },
    // The bottom search bar (iOS bottomSearchBar(placeholder:)): fixed 16px above the page's bottom (8px above the
    // keyboard), a 44px capsule with a hairline border and no search button; while searching (focus or a text) the button
    // before the field leaves and a round close button follows it. `bottominsetchange` { inset } says how much of the
    // page's bottom the bar covers, for the list's padding.
    bottomSearchBarStyle: { type: Boolean, value: false },
    // What the bar stays above at rest, in px (a custom tab bar and the safe area); -1 is the safe area.
    bottomInset: { type: Number, value: -1, observer: 'placeBottomBar' },
    // For a floating tab bar (iOS CYLSearchBottomBarGeometry): the resting gap above `bottomInset` and the distance from
    // the page's sides, in px.
    bottomRestingGap: { type: Number, value: 16, observer: 'placeBottomBar' },
    bottomSideInset: { type: Number, value: 12, observer: 'placeBottomBar' },
    // The color the content fades into below the bar; empty is the page's color (white, black in dark mode), "none" none.
    bottomFadeColor: { type: String, value: '', observer: 'placeBottomBar' },
    // An image drawn in the button before the field instead of the `navigationIcon` glyph (iOS navigationImage), an
    // absolute path; the button shows while `navigationIcon` is not "none".
    navigationImage: { type: String, value: '' },
    cancelButtonTitle: { type: String, value: '' },
    // The look of the Cancel button (iOS cancelButtonStyle): "text" (its title) or "icon" (a cross in a grey circle).
    cancelButtonStyle: { type: String, value: 'text' },
    items: { type: Array, value: [], observer: 'onItemsChange' },
    // The default search button (iOS showsSearchButton, searchButtonStyle "icon" (the default) or "text", searchButtonTitle,
    // searchButtonImage): kept after the field and the items, a divider before it when an item precedes it; false for an
    // editing bar and in "multiple" mode. A tap submits the text; the event `submit` also fires for empty text.
    showsSearchButton: { type: Boolean, value: true, observer: 'onSearchButtonChange' },
    searchButtonStyle: { type: String, value: 'icon', observer: 'onSearchButtonChange' },
    searchButtonTitle: { type: String, value: '', observer: 'onSearchButtonChange' },
    searchButtonImage: { type: String, value: '', observer: 'onSearchButtonChange' },
    // A first-level bar (iOS pushesOnTap): a tap on the field (not on the items and the search button) triggers `firstleveltap`
    // instead of editing; `<cyl-search-navigation-bar>` plays the push.
    pushesOnTap: { type: Boolean, value: false },
    // The navigation button before the field (iOS navigationIcon): "none", "arrow" (back) or "search".
    navigationIcon: { type: String, value: 'none' },
    navigationAccessibilityLabel: { type: String, value: '' },
    navigationColor: { type: String, value: '' },
    // The field (iOS fieldHeight, fieldCornerRadius, fieldBackgroundColor, fieldBorderColor, fieldBorderWidth,
    // fieldShadowOpacity, contentInsets as a CSS padding, font size, colors). Sizes are in px, as points on iOS.
    fieldHeight: { type: Number, value: 36 },
    fieldCornerRadius: { type: Number, value: 18 },
    fieldBackgroundColor: { type: String, value: '' },
    fieldBorderColor: { type: String, value: '' },
    fieldBorderWidth: { type: Number, value: 0 },
    fieldShadowOpacity: { type: Number, value: 0.06 },
    contentInsets: { type: String, value: '' },
    fontSize: { type: Number, value: 16 },
    textColor: { type: String, value: '' },
    placeholderColor: { type: String, value: '' },
    cursorColor: { type: String, value: '' },
    searchIconTintColor: { type: String, value: '' },
    // The buttons inside the field (iOS showsVoiceButton: while the text is empty; showsSubmitButton: while there is text).
    showsVoiceButton: { type: Boolean, value: false },
    // The back and forward buttons on the left and right of the bar (a web view's goBack / goForward): each its own event
    // (backbuttonclicked, forwardbuttonclicked) and enabled state (canGoBack, canGoForward); backForwardButtonStyle is
    // "flat" or "liquidGlass" (CYLSearchBarBackForwardButtonStyle).
    showsBackForwardButtons: { type: Boolean, value: false },
    canGoBack: { type: Boolean, value: true },
    canGoForward: { type: Boolean, value: true },
    backForwardButtonStyle: { type: String, value: 'flat' },
    // The URL field preset, for a field that holds an address (Android applyURLFieldInput(); the method of the same name):
    // Go as the return key, the whole text selected on focus, Cancel shown while editing, and the field marked as an
    // address field. WeChat's input has no URL keyboard. Input behaviour only: it combines with any look. A JS method
    // cannot share the property's name, as with navigationFieldStyle.
    urlFieldInput: { type: Boolean, value: false, observer: 'onURLFieldChange' },
    // The whole text is selected when the field gets the focus (Android selectsAllOnFocus). Not set (null): what
    // urlFieldInput says; a set value wins over the preset.
    selectsAllOnFocus: { type: null, value: null, observer: 'onURLFieldChange' },
    // The field holds an address (Android isURLField): a search page then records the completed address in its history.
    // Not set (null): what urlFieldInput says; a set value wins over the preset.
    isURLField: { type: null, value: null, observer: 'onURLFieldChange' },
    // The page of the field's address is loading (Android isLoading): the default search button is a stop button (the
    // clear icon, or the localized "Stop" in the "text" style); a tap sends `stopbuttonclicked` and no `submit`.
    isLoading: { type: Boolean, value: false, observer: 'onLoadingChange' },
    showsSubmitButton: { type: Boolean, value: false },
    showsClearButton: { type: Boolean, value: true },
    // The keyboard (iOS isSecureTextEntry, maximumTextLength, returnKeyType: "search", "done", "go", "next", "send").
    secure: { type: Boolean, value: false },
    maximumTextLength: { type: Number, value: 0, observer: 'onLengthChange' },
    // "multiple" mode: a completed search shorter than this is dropped (iOS minimumTextLength).
    minimumTextLength: { type: Number, value: 3, observer: 'onLengthChange' },
    returnKeyType: { type: String, value: 'search' },
    // NO makes the bar a button: a tap triggers tapwhilenoteditable instead of editing.
    editable: { type: Boolean, value: true },
    // Only a search button instead of the field (iOS iconified), where iconPosition says ("trailing", "center",
    // "leading"); it opens with expansionAnimation ("fade" or "circularReveal") over animationDuration seconds.
    iconified: { type: Boolean, value: false, observer: 'onIconifiedPropertyChange' },
    // YES closes the field back to its icon when editing ends with no text; setting it closes an idle empty field
    // at once (iOS iconifiedByDefault).
    iconifiedByDefault: { type: Boolean, value: false, observer: 'onIconifiedByDefaultChange' },
    iconPosition: { type: String, value: 'trailing' },
    expansionAnimation: { type: String, value: 'fade' },
    animationDuration: { type: Number, value: 0.3 },
    iconButtonColor: { type: String, value: '' },
    iconButtonBackgroundColor: { type: String, value: '' },
    // "multiple" mode (iOS searchIndicatorColor, unselectedSearchAlpha, searchFieldWidth in px).
    searchIndicatorColor: { type: String, value: '' },
    unselectedSearchAlpha: { type: Number, value: 0.5 },
    searchFieldWidth: { type: Number, value: 160 },
    // iOS CYLSearchBar (QMUI): the placeholder (with the magnifier) centred while the field rests, leading while it edits.
    centersPlaceholder: { type: Boolean, value: false },
    // The field's margins as { top, left, bottom, right } in px, at rest and while editing (iOS textFieldMargins and the
    // two states of textFieldMarginsProvider; setTextFieldMarginsProvider(fn(bar, active)) wins over both).
    textFieldMargins: { type: Object, value: null },
    activeTextFieldMargins: { type: Object, value: null },
    // The same for the Cancel button (iOS cancelButtonMarginsProvider), and its font { size, weight } (cancelButtonFont).
    cancelButtonMargins: { type: Object, value: null },
    activeCancelButtonMargins: { type: Object, value: null },
    cancelButtonFont: { type: Object, value: null },
    // The leading view before the field (slot `leading`) and the trailing accessory views in it (slot `trailing`), one
    // animated container each, and whether they show (iOS showsLeadingView / showsTrailingAccessoryViews; the methods
    // setShowsLeadingView and setShowsTrailingAccessoryViews(shows, animated) change it, animated). The slots
    // `leading-accessory` and `trailing-accessory` and the properties `showsLeadingAccessory` and
    // `showsTrailingAccessory` are the earlier names of the same views: a set property wins over the new one.
    showsLeadingView: { type: Boolean, value: true, observer: 'onAccessoryProperty' },
    showsTrailingAccessoryViews: { type: Boolean, value: true, observer: 'onAccessoryProperty' },
    showsLeadingAccessory: { type: null, value: null, observer: 'onAccessoryProperty' },
    showsTrailingAccessory: { type: null, value: null, observer: 'onAccessoryProperty' },
    leadingAccessoryMargins: { type: Object, value: null },
    trailingAccessoryMargins: { type: Object, value: null },
    // iOS CYLSearchBarAppearance: plain values of CYLSearchBarAppearance.default(), applied under the bar's own properties.
    appearance: { type: Object, value: null },
  },
  data: {
    text: '', focused: false, inputFocus: false, collapsed: false, revealing: false, keyboardHeight: 0,
    labels: {}, searchButton: { visible: false }, fieldPadStyle: '', fieldStyle: '', inputStyle: '', placeholderStyle: '', shownItems: [],
    searchItems: [], editingNewSearch: false, selectedSearchIndex: -1,
    centered: false, cancelShown: false, cancelAnimated: false, leadingShown: false, trailingShown: false, accessoryAnimated: false,
    leadingWidth: 0, trailingWidth: 0, barStyle: '', fieldMargin: '', cancelStyle: '', leadingStyle: '', trailingStyle: '', fieldIconAlt: '',
    appearanceCancelTitle: '', clearIcon: '', holdsKeyboard: false, cancelEnabled: true, scopeTitles: [], selectedScopeIndex: -1,
    selectionStart: -1, selectionEnd: -1, bottomOffset: 16, bottomSide: 0, fadeColor: '', fadeHeight: 0, fadeBottom: 0,
  },
  observers: {
    'fieldHeight, fieldCornerRadius, fieldBackgroundColor, fieldBorderColor, fieldBorderWidth, fieldShadowOpacity, fontSize, textColor, placeholderColor, centersPlaceholder, textFieldMargins, activeTextFieldMargins, cancelButtonMargins, activeCancelButtonMargins, cancelButtonFont, leadingAccessoryMargins, trailingAccessoryMargins, appearance, focused, text': function () {
      this.updateStyles();
    },
    'pushesOnTap, focusesOnAppear, pageDepth, dismissesKeyboardOnOutsideTouch, navigationIcon': function () {
      this.syncBarBehaviour();
    },
    showsCancelButton(value) {
      if (this.model) this.model.setShowsCancelButton(value, false);
    },
  },
  lifetimes: {
    created() {
      const model = new CYLSearchBarView();
      model.delegate = {
        searchBarViewTextDidChange: (_, value) => this.triggerEvent('textchange', { text: value }),
        searchBarViewSearchButtonClicked: (bar) => this.triggerEvent('submit', { text: bar.text }),
        searchBarViewDidBeginEditing: () => this.triggerEvent('focuschange', { focused: true }),
        searchBarViewDidEndEditing: () => this.triggerEvent('focuschange', { focused: false }),
        searchBarViewCancelButtonClicked: () => this.triggerEvent('cancel'),
        searchBarViewShouldSubmitText: () => true,
        searchBarViewNavigationButtonClicked: () => this.triggerEvent('navigationtap'),
        searchBarViewVoiceButtonClicked: () => this.triggerEvent('voicetap'),
        searchBarViewBackButtonClicked: () => this.triggerEvent('backbuttonclicked'),
        searchBarViewForwardButtonClicked: () => this.triggerEvent('forwardbuttonclicked'),
        searchBarViewStopButtonClicked: () => this.triggerEvent('stopbuttonclicked'),
        searchBarViewDidChangeIconified: (_, iconified) => this.triggerEvent('iconifiedchange', { iconified }),
        searchBarViewDidSelectItem: (bar, item) => this.triggerEvent('itemselect', {
          item: item.itemDictionary(), index: item.index, selected: item.isSelected,
        }),
        searchBarViewTextDidChangeAtIndex: (_, value, index) => this.triggerEvent('textchange', { text: value, index }),
        searchBarViewDidCompleteSearch: (_, value, index) => this.triggerEvent('completesearch', { text: value, index }),
        searchBarViewDidRemoveSearchAtIndex: (_, index) => this.triggerEvent('removesearch', { index }),
        searchBarViewDidSelectSearch: (_, value, index) => this.triggerEvent('selectsearch', { text: value, index }),
        searchBarViewSelectedScopeButtonIndexDidChange: (bar, index) => {
          this.setData({ selectedScopeIndex: index });
          this.triggerEvent('scopechange', { index, title: bar.scopeButtonTitles[index] });
        },
      };
      // The model asks for the keyboard; the field opens it once the expansion animation has revealed it.
      model.keyboardHandler = (shown) => {
        if (this.data.revealing && shown) return;
        if (shown) this.requestInputFocus();
        else this.setData({ inputFocus: false });
      };
      // setShowsCancelButton / setShows...AccessoryView(shows, animated) reach the view through this handler.
      model.accessoryHandler = (which, shown, animated) => {
        if (which === 'cancel') this.setData({ cancelShown: model.showsCancelButtonNow(this.data.focused), cancelAnimated: animated });
        else this.setData({ [`${which}Shown`]: shown, accessoryAnimated: animated });
        this.updateStyles();
      };
      // CYLSearchBarItem.restartAnimation() reaches the item's cyl-tag-button through this handler; playAnimation()
      // plays from progress 0, which is the restart.
      model.itemAnimationHandler = (item) => {
        const button = this.selectComponent(`#cyl-bar-item-${item.index}`);
        if (button && typeof button.playAnimation === 'function') button.playAnimation();
      };
      model.onFirstLevelTap = () => this.triggerEvent('firstleveltap', {});
      this.model = model;
    },
    attached() {
      const p = this.properties;
      // A live light/dark switch re-resolves the colors CSS cannot reach (placeholder-style, the items' tint).
      if (typeof wx !== 'undefined' && wx.onThemeChange) {
        this.themeListener = () => { this.updateStyles(); this.syncItems(); this.placeBottomBar(); };
        wx.onThemeChange(this.themeListener);
      }
      const model = this.model;
      model.mode = p.mode === CYLSearchBarMode.multiple ? CYLSearchBarMode.multiple : CYLSearchBarMode.single;
      model.text = p.value || '';
      model.maximumTextLength = p.maximumTextLength;
      model.minimumTextLength = p.minimumTextLength;
      model.iconified = p.iconified || (p.iconifiedByDefault && !p.value);
      model.showsCancelButton = p.showsCancelButton;
      model.showsCancelButtonWhenEditing = p.showsCancelButtonWhenEditing;
      model.alwaysEnablesCancelButton = p.alwaysEnablesCancelButton;
      model.scopeButtonTitles = p.scopeButtonTitles;
      if (p.searchButtonLook) model.setSearchButtonLook(p.searchButtonLook);
      model.defaultSearchButtonTitle = text('search.button');
      model.defaultStopButtonTitle = text('search.stop');
      model.isLoading = p.isLoading;
      this.applySearchButtonProperties();
      this.onURLFieldChange();
      const shows = this.accessoryShows();
      model.showsLeadingView = shows.leading;
      model.showsTrailingAccessoryViews = shows.trailing;
      if (p.editingBar) {
        model.isEditingBar = true;
        model.cancelButtonEndsEditing = false;
        model.editingSubmitHandler = (_, value) => this.triggerEvent('editingsubmit', { text: value });
      }
      this.syncBarBehaviour();
      if (p.bottomSearchBarStyle) this.applyBottomSearchBarStyle();
      if ((p.pinsToKeyboard || p.bottomSearchBarStyle) && typeof wx !== 'undefined' && wx.onKeyboardHeightChange) {
        this.keyboardListener = (result) => {
          this.setData({ keyboardHeight: result.height || 0, keyboardMoved: true });
          // The bar sits on the page's bottom, so the keyboard covers that much of the page (iOS keyboardOverlapHandler).
          model.keyboardOverlapChanged(result.height || 0);
          this.placeBottomBar();
        };
        wx.onKeyboardHeightChange(this.keyboardListener);
      }
      this.setData({
        text: model.text,
        collapsed: model.iconified,
        cancelShown: model.showsCancelButtonNow(false),
        cancelEnabled: model.isCancelButtonEnabled(false),
        scopeTitles: model.scopeButtonTitles,
        selectedScopeIndex: model.selectedScopeButtonIndex,
        leadingShown: shows.leading,
        trailingShown: shows.trailing,
        labels: {
          back: text('search.back'), search: text('search.field'), voice: text('search.voice'),
          submit: text('search.submit'), clear: text('search.clear'), cancel: text('search.cancel'),
          add: text('multisearch.add'), remove: text('multisearch.remove'),
        },
      });
      this.onItemsChange(p.items);
      this.updateStyles();
      this.syncSearches();
      this.focusIfAppearing();
      this.updateBottomSearching(false);
    },
    ready() {
      this.measureAccessories();
    },
    detached() {
      if (this.themeListener && typeof wx !== 'undefined' && wx.offThemeChange) wx.offThemeChange(this.themeListener);
      if (this.keyboardListener && typeof wx !== 'undefined' && wx.offKeyboardHeightChange) {
        wx.offKeyboardHeightChange(this.keyboardListener);
      }
    },
  },
  // The page the bar sits on shows again (tab switch, pop, return from the background): an appearance.
  pageLifetimes: {
    show() {
      this.focusIfAppearing();
    },
  },
  methods: {
    /**
     * Focuses the field when `focusesOnAppear` is on and the bar is drawn and editable: the input's `focus` is set false,
     * then true, on each appearance (WeChat focuses an input only when it goes from false to true).
     */
    focusIfAppearing() {
      const p = this.properties;
      if (p.mode === CYLSearchBarMode.multiple) return;
      const pages = typeof getCurrentPages === 'function' ? getCurrentPages() : [];
      const secondLevel = this.model.isOnSecondLevelOrDeeperPage(pages.length);
      if (!cylSearchShouldFocusOnAppear(this.model.focusesOnAppear, secondLevel, this.data.collapsed, p.editable)) return;
      this.setData({ inputFocus: false });
      setTimeout(() => this.setData({ inputFocus: true }), 30);
    },
    // The properties the model answers for.
    syncBarBehaviour() {
      const model = this.model;
      if (!model) return;
      const p = this.properties;
      model.pushesOnTap = p.pushesOnTap;
      model.focusesOnAppear = p.focusesOnAppear;
      model.pageDepth = p.pageDepth;
      model.dismissesKeyboardOnOutsideTouch = p.dismissesKeyboardOnOutsideTouch;
      model.navigationIcon = p.navigationIcon;
      this.setData({ holdsKeyboard: model.isEditingBar || !model.dismissesKeyboardOnOutsideTouch });
    },
    /**
     * The tap of a first-level bar, also callable from code (iOS `performFirstLevelTap()`): triggers `firstleveltap`.
     */
    performFirstLevelTap() {
      this.model.performFirstLevelTap();
    },
    /**
     * Brings the back button (the navigation arrow) in before the field (iOS `showBackButton(animated:)`).
     */
    showBackButton(animated = true) {
      this.model.showBackButton(animated);
      if (this.properties.navigationIcon !== this.model.navigationIcon) this.setData({ navigationIcon: this.model.navigationIcon });
    },
    /**
     * Takes the back button out (iOS `hideBackButton(animated:)`).
     */
    hideBackButton(animated = true) {
      this.model.hideBackButton(animated);
    },
    // The URL field: the preset first, then the properties that were set, so a set value wins over the preset.
    onURLFieldChange() {
      const model = this.model;
      if (!model) return;
      const p = this.properties;
      const set = (value, preset) => (value === null || value === undefined ? preset : !!value);
      if (p.urlFieldInput) {
        model.applyURLFieldInput();
        // The preset's values the template reads from the properties: the Go key and Cancel while editing.
        const values = {};
        if (p.returnKeyType !== model.returnKeyType) values.returnKeyType = model.returnKeyType;
        if (!p.showsCancelButtonWhenEditing) values.showsCancelButtonWhenEditing = true;
        if (Object.keys(values).length > 0) this.setData(values);
      }
      model.selectsAllOnFocus = set(p.selectsAllOnFocus, !!p.urlFieldInput);
      model.isURLField = set(p.isURLField, !!p.urlFieldInput);
    },
    /**
     * Applies the URL field preset (the same as the property `urlFieldInput`; Android `applyURLFieldInput()`).
     */
    applyURLFieldInput() {
      this.setData({ urlFieldInput: true });
      this.onURLFieldChange();
    },
    onLoadingChange(value) {
      if (!this.model) return;
      this.model.isLoading = !!value;
      this.syncItems();
    },
    // `selectsAllOnFocus`: the selection the input gets with the focus (its selection-start / selection-end), or none.
    selectionOnFocus() {
      const range = cylSearchSelectionOnFocus(this.model.selectsAllOnFocus, this.model.text.length);
      return range ? { selectionStart: range[0], selectionEnd: range[1] } : { selectionStart: -1, selectionEnd: -1 };
    },
    onNavigationFieldStyle(value) {
      if (!value) return;
      const preset = cylNavigationFieldStyle();
      this.setData({
        searchBarStyle: 'bordered', showsSearchIcon: preset.showsSearchIcon, fieldCornerRadius: preset.cornerRadius,
        fieldShadowOpacity: preset.shadowOpacity, fontSize: preset.fontSize,
      });
    },
    onPreset(name) {
      if (!name) return;
      if (name === 'navigationField') {
        this.onNavigationFieldStyle(true);
        return;
      }
      const spec = cylSearchBarPresetSpec(name);
      const values = { navigationFieldStyle: false, searchBarStyle: spec.bordered ? 'bordered' : 'plain', showsSearchIcon: spec.showsSearchIcon, fieldCornerRadius: spec.cornerRadius, fieldShadowOpacity: spec.shadowOpacity, fontSize: spec.fontSize,
        centersPlaceholder: spec.centersPlaceholder, navigationFill: spec.usesNavigationFill };
      this.setData(values);
    },
    /**
     * Applies the navigation field preset (the same as the property `navigationFieldStyle`; iOS `applyNavigationFieldStyle()`).
     */
    applyNavigationFieldStyle() {
      this.setData({ navigationFieldStyle: true });
      this.onNavigationFieldStyle(true);
    },
    applyBottomSearchBarStyle() {
      const model = this.model;
      model.showsSearchButton = false;
      model.clearsTextOnCancel = true;
      this.setData({
        navigationFieldStyle: false, navigationFill: false, searchBarStyle: 'bordered', showsSearchIcon: true,
        fieldHeight: this.bottomBarHeight(), fieldCornerRadius: -1, fieldShadowOpacity: 0, cancelButtonStyle: 'icon',
        showsSearchButton: false, showsClearButton: false,
      });
      this.applySearchButtonProperties();
      model.showsSearchButton = false;
      this.placeBottomBar();
    },
    // 44, or more so that the field's 17px text is not cut at a large WeChat font size (16 is the standard one).
    bottomBarHeight() {
      const info = typeof wx !== 'undefined' && wx.getAppBaseInfo ? wx.getAppBaseInfo() : {};
      return Math.max(44, Math.ceil((17 * (info.fontSizeSetting || 16)) / 16 * 1.2) + 12);
    },
    // The bar's place above the keyboard or the page's bottom, the fade behind it and the list's inset.
    placeBottomBar() {
      const p = this.properties;
      if (!p.bottomSearchBarStyle || !this.model) return;
      let inset = p.bottomInset;
      if (inset < 0) {
        const info = typeof wx !== 'undefined' && wx.getWindowInfo ? wx.getWindowInfo() : {};
        inset = info.safeArea ? Math.max(0, info.screenHeight - info.safeArea.bottom) : 0;
      }
      const offset = cylSearchBottomBarOffset(this.data.keyboardHeight, inset, p.bottomRestingGap);
      const dark = defaultItemTint() === '#FFFFFF';
      const color = p.bottomFadeColor || (dark ? '#000000' : '#FFFFFF');
      // The fade stops above a tab bar the page named (`bottomInset`), so it never covers it.
      const fadeBottom = p.bottomInset > 0 && offset === p.bottomInset + p.bottomRestingGap ? p.bottomInset : 0;
      // The bar draws 12px of the side distance itself (`.cyl-bar-bottom`).
      this.setData({ bottomSide: Math.max(0, p.bottomSideInset - 12), bottomOffset: offset, fadeColor: color === 'none' ? '' : color, fadeBottom, fadeHeight: offset + this.bottomBarHeight() + 36 - fadeBottom });
      // The last row ends above the fade (36px), not under it (iOS).
      this.triggerEvent('bottominsetchange', { inset: offset + this.bottomBarHeight() + (color === 'none' ? 0 : 36) });
    },
    // Searching (the focus, or a text): the button before the field leaves and the close button comes.
    updateBottomSearching(animated) {
      if (!this.properties.bottomSearchBarStyle || !this.model) return;
      const searching = !!this.data.focused || this.model.text.length > 0;
      // Only a button the search itself hid comes back: the app's own `showsLeadingView` stays (iOS hidLeadingView).
      if (searching && this.model.showsLeadingView) {
        this.hidLeadingView = true;
        this.model.setShowsLeadingView(false, animated);
      } else if (!searching && this.hidLeadingView) {
        this.hidLeadingView = false;
        this.model.setShowsLeadingView(true, animated);
      }
      this.model.setShowsCancelButton(searching, animated);
    },
    updateStyles() {
      const p = this.properties;
      if (!this.model) return;
      const dark = defaultItemTint() === '#FFFFFF';
      const ap = p.appearance ? CYLSearchBarAppearance.styles(p.appearance, dark) : null;
      const model = this.model;
      model.centersPlaceholder = p.centersPlaceholder;
      const active = !!this.data.focused;
      const radiusValue = ap && ap.radius >= 0 && p.fieldCornerRadius === 18 ? ap.radius : p.fieldCornerRadius;
      const radius = radiusValue < 0 ? p.fieldHeight / 2 : radiusValue;
      const field = [`min-height: ${p.fieldHeight}px`, `border-radius: ${radius}px`];
      if (ap) field.push(ap.field);
      if (p.fieldBackgroundColor) field.push(`background: ${p.fieldBackgroundColor}`);
      if (p.fieldBorderColor && p.fieldBorderWidth > 0) field.push(`border: ${p.fieldBorderWidth}px solid ${p.fieldBorderColor}`);
      if (p.fieldShadowOpacity > 0) field.push(`box-shadow: 0 2px 8px rgba(0, 0, 0, ${p.fieldShadowOpacity})`);
      const fieldMargins = cylInsetsCSS(model.textFieldMarginsProvider ? model.textFieldMarginsFor(active)
        : (active ? p.activeTextFieldMargins || p.textFieldMargins : p.textFieldMargins));
      if (fieldMargins) field.push(`margin: ${fieldMargins}`);
      const fontSize = p.fontSize !== 16 || !ap ? p.fontSize : ap.fontSize;
      const input = [`font-size: ${fontSize}px`, `height: ${p.fieldHeight}px`];
      const textColor = p.textColor || (ap && ap.textColor);
      if (textColor) input.push(`color: ${textColor}`);
      const placeholderColor = p.placeholderColor || (ap && ap.placeholderColor) || CYLSearchBarColors.secondaryLabel(dark);
      const cancel = [];
      if (ap && ap.cancel) cancel.push(ap.cancel);
      const font = p.cancelButtonFont;
      if (font && font.size) cancel.push(`font-size: ${font.size}px`);
      if (font && font.weight) cancel.push(`font-weight: ${font.weight}`);
      const cancelMargins = cylInsetsCSS(model.cancelButtonMarginsProvider ? model.cancelButtonMarginsFor(active)
        : (active ? p.activeCancelButtonMargins || p.cancelButtonMargins : p.cancelButtonMargins));
      if (cancelMargins) cancel.push(`margin: ${cancelMargins}`);
      const padding = (margins) => { const css = cylInsetsCSS(margins); return css ? `padding: ${css}` : ''; };
      this.setData({
        fieldStyle: field.join('; '),
        inputStyle: input.join('; '),
        placeholderStyle: placeholderColor ? `color: ${placeholderColor}` : '',
        barStyle: ap ? ap.bar : '',
        cancelStyle: cancel.join('; '),
        leadingStyle: padding(p.leadingAccessoryMargins || model.leadingAccessoryMargins),
        trailingStyle: padding(p.trailingAccessoryMargins || model.trailingAccessoryMargins),
        centered: !!p.centersPlaceholder && !this.data.focused && !this.data.text,
        fieldCursor: p.cursorColor || (ap && ap.tintColor) || '',
        // The style's Cancel title (under the bar's own `cancelButtonTitle`) and clear button image (iOS `cancelTitle`,
        // `clearIconImage` of CYLSearchBarAppearance).
        appearanceCancelTitle: (ap && ap.cancelTitle) || '',
        clearIcon: (ap && ap.clearIcon) || '',
        // The style's magnifier replaces the default one (the bar's own `searchIcon` wins when it is not the default).
        ...(ap && ap.searchIcon && p.searchIcon === '../images/search.svg' ? { searchIcon: ap.searchIcon } : {}),
      });
    },
    // Whether the views show, from the properties: an earlier-name property that was set wins over the new one.
    accessoryShows() {
      const p = this.properties;
      const set = (old, value) => (old === null || old === undefined ? !!value : !!old);
      return { leading: set(p.showsLeadingAccessory, p.showsLeadingView), trailing: set(p.showsTrailingAccessory, p.showsTrailingAccessoryViews) };
    },
    onAccessoryProperty() {
      if (!this.model) return;
      const shows = this.accessoryShows();
      this.model.setShowsLeadingView(shows.leading, false);
      this.model.setShowsTrailingAccessoryViews(shows.trailing, false);
    },
    /**
     * Shows or hides Cancel, animated or not (iOS `setShowsCancelButton(_:animated:)`).
     */
    setShowsCancelButton(shows, animated) {
      this.model.setShowsCancelButton(shows, animated === true);
    },
    /**
     * Shows or hides the leading view before the field (iOS `setShowsLeadingView(_:animated:)`).
     */
    setShowsLeadingView(shows, animated) {
      this.model.setShowsLeadingView(shows, animated === true);
    },
    /**
     * Shows or hides the trailing accessory views of the field (iOS `setShowsTrailingAccessoryViews(_:animated:)`).
     */
    setShowsTrailingAccessoryViews(shows, animated) {
      this.model.setShowsTrailingAccessoryViews(shows, animated === true);
    },
    /**
     * Deprecated: `setShowsLeadingView`.
     */
    setShowsLeadingAccessoryView(shows, animated) {
      this.setShowsLeadingView(shows, animated);
    },
    /**
     * Deprecated: `setShowsTrailingAccessoryViews`.
     */
    setShowsTrailingAccessoryView(shows, animated) {
      this.setShowsTrailingAccessoryViews(shows, animated);
    },
    /**
     * The margins of the field per state, from a function (iOS `textFieldMarginsProvider`): `(bar, active) => { top,
     * left, bottom, right }`; undefined removes it.
     */
    setTextFieldMarginsProvider(provider) {
      this.model.textFieldMarginsProvider = typeof provider === 'function' ? provider : undefined;
      this.updateStyles();
    },
    /**
     * The margins of Cancel per state, from a function (iOS `cancelButtonMarginsProvider`); undefined removes it.
     */
    setCancelButtonMarginsProvider(provider) {
      this.model.cancelButtonMarginsProvider = typeof provider === 'function' ? provider : undefined;
      this.updateStyles();
    },
    /**
     * The accessories' widths, measured once they are drawn, so that showing one animates the width (iOS lays them out).
     */
    measureAccessories() {
      const query = this.createSelectorQuery();
      query.select('.cyl-leading-inner').boundingClientRect();
      query.select('.cyl-trailing-inner').boundingClientRect();
      query.exec(([leading, trailing]) => {
        this.setData({ leadingWidth: leading ? Math.ceil(leading.width) : 0, trailingWidth: trailing ? Math.ceil(trailing.width) : 0 });
      });
    },
    onLengthChange() {
      if (!this.model) return;
      this.model.maximumTextLength = this.properties.maximumTextLength;
      this.model.minimumTextLength = this.properties.minimumTextLength;
    },
    // The items property (plain values) becomes the model's CYLSearchBarItem list; the template draws `shownItems`.
    onItemsChange(values) {
      if (!this.model) return;
      this.model.removeAllItems();
      (values || []).forEach((value) => this.model.addItem(CYLSearchBarItem.item(value)));
      this.syncItems();
    },
    // Each item is drawn by CollectionViewClassifyMenu's <cyl-tag-button> (`button`: its properties).
    applySearchButtonProperties() {
      const p = this.properties;
      const model = this.model;
      model.mode = p.mode === CYLSearchBarMode.multiple ? CYLSearchBarMode.multiple : CYLSearchBarMode.single;
      model.isEditingBar = model.isEditingBar || p.editingBar;
      model.showsSearchButton = p.showsSearchButton;
      model.searchButtonStyle = p.searchButtonStyle === CYLSearchBarSearchButtonStyle.text
        ? CYLSearchBarSearchButtonStyle.text : CYLSearchBarSearchButtonStyle.icon;
      model.searchButtonTitle = p.searchButtonTitle || undefined;
      model.searchButtonImage = p.searchButtonImage || undefined;
    },
    onSearchButtonChange() {
      if (!this.model) return;
      this.applySearchButtonProperties();
      this.syncItems();
    },
    // The default search button: its model item, drawn by a <cyl-tag-button> like the owner's items. The filled icon style
    // takes the inverse colors, and sits concentric in the field (the right gap equals the gap above and below).
    searchButtonData(dark) {
      const model = this.model;
      if (!model.hasSearchButton) return { visible: false };
      const item = model.searchButtonItem;
      const icon = model.searchButtonStyle === CYLSearchBarSearchButtonStyle.icon;
      if (icon) {
        // The inverse colors, under the look of setSearchButtonLook (iOS: the look is applied after the style's colors).
        const colors = cylSearchButtonColors(dark);
        const look = model.searchButtonLook || {};
        if (look.backgroundColor === undefined || look.backgroundColor === null) item.backgroundColor = colors.fill;
        if (look.tintColor === undefined || look.tintColor === null) item.tintColor = colors.glyph;
      }
      return {
        visible: true,
        hasDivider: cylSearchButtonHasDivider(model.items.length),
        // The look's accessibilityIdentifier (setSearchButtonLook), else "CYLSearchBarSearchButton".
        identifier: item.itemAccessibilityIdentifier,
        label: item.accessibilityText,
        hugs: item.hugsContent,
        button: this.absoluteImages(item.tagButtonProperties(model.itemTintColor, dark)),
        trailingInset: cylSearchButtonTrailingInset(this.properties.fieldHeight, item.itemHeight, 12, icon),
        icon,
      };
    },
    // The package's own images (`../images/search.svg`) are relative to this component; the item's cyl-tag-button lives in
    // another folder, so it gets absolute paths (without them the default search button's magnifier draws nothing).
    absoluteImages(button) {
      const is = this.is;
      return Object.assign({}, button, {
        image: cylAbsoluteImagePath(is, button.image),
        selectedImage: cylAbsoluteImagePath(is, button.selectedImage),
      });
    },
    syncItems() {
      const dark = defaultItemTint() === '#FFFFFF';
      const searchButton = this.searchButtonData(dark);
      this.setData({
        searchButton,
        fieldPadStyle: searchButton.visible && searchButton.icon ? `padding-right: ${searchButton.trailingInset}px` : '',
        shownItems: this.model.items.map((item) => Object.assign(item.itemDictionary(), {
          label: item.accessibilityText,
          hugs: item.hugsContent,
          button: this.absoluteImages(item.tagButtonProperties(this.model.itemTintColor, dark)),
        })),
      });
    },
    onValueChange(value) {
      const text = String(value ?? '');
      // Compared with what is drawn too: a page load coordinator that shares this model has set its text already.
      if (!this.model || (text === this.model.text && text === this.data.text)) return;
      // The text the field reported, written back by the page, is not a new title.
      const known = text === this.model.text;
      // A new value from the page: no textchange event (the page already knows it).
      this.model.text = text;
      this.setData({ text: this.model.text });
      this.updateBottomSearching(true);
      // An editing bar given a new title (the page's answer to a rename request) takes the keyboard, every time, as
      // CYLSearchBarView's editing bar does on iOS, Android, React Native and Flutter.
      if (!known && this.properties.editingBar && this.model.text) this.requestInputFocus();
    },
    onFocusPropertyChange(focus) {
      if (focus) this.requestInputFocus();
      else this.setData({ inputFocus: false });
    },
    /**
     * Focuses the field and raises the keyboard. WeChat focuses an input only when its `focus` goes from false to
     * true, so a request while `inputFocus` is still true (the keyboard closed without a blur reaching the page, or a
     * second rename) first clears it, then sets it on the next frame.
     */
    requestInputFocus() {
      // WeChat applies selection-start / selection-end when the input is focused by its `focus` property.
      const selection = this.selectionOnFocus();
      if (!this.data.inputFocus) {
        this.setData({ ...selection, inputFocus: true });
        return;
      }
      this.setData({ inputFocus: false });
      setTimeout(() => this.setData({ ...selection, inputFocus: true }), 30);
    },
    onIconifiedByDefaultChange(value) {
      if (value && !this.data.focused && !this.data.text) {
        this.model.iconified = true;
        this.setData({ collapsed: true, revealing: false, inputFocus: false });
      }
    },
    onIconifiedPropertyChange(iconified) {
      if (this.model && iconified !== this.data.collapsed) this.setIconified(iconified);
    },
    onInput(event) {
      this.model.textChanged(event.detail.value);
      // The person typed: the selection of `selectsAllOnFocus` is over.
      this.setData(this.data.selectionEnd >= 0 ? { text: this.model.text, selectionStart: -1, selectionEnd: -1 } : { text: this.model.text });
      this.updateBottomSearching(true);
    },
    onConfirm(event) {
      this.submit(event.detail.value);
    },
    submit(value) {
      if (value !== undefined && value !== this.model.text) this.model.textChanged(value);
      return this.model.submit();
    },
    onFocus() {
      // `selectsAllOnFocus`, for a focus by a tap: the whole text is selected, with the field's focus kept.
      const selection = this.selectionOnFocus();
      this.setData(selection.selectionEnd >= 0 ? { focused: true, inputFocus: true, ...selection } : { focused: true });
      this.updateCancelState(true);
      this.model.editingChanged(true);
      this.updateBottomSearching(true);
    },
    onBlur() {
      this.setData({ focused: false, inputFocus: false, selectionStart: -1, selectionEnd: -1 });
      this.updateCancelState(true);
      this.model.isKeyboardRequested = false;
      this.model.editingChanged(false);
      this.updateBottomSearching(true);
      // iOS iconifiedByDefault: the field closes back to its icon when editing ends with no text.
      if (this.properties.iconifiedByDefault && !this.data.text) this.setIconified(true);
    },
    onCancel() {
      // A disabled Cancel (alwaysEnablesCancelButton false, no focus) ignores the tap; an editing bar's action never is.
      if (!this.properties.editingBar && !this.model.isCancelButtonEnabled(this.data.focused)) return;
      this.model.cancelTapped();
      if (this.properties.bottomSearchBarStyle) {
        // Closing the search: the model emptied its text, the field follows.
        this.setData({ text: this.model.text, inputFocus: false });
        this.updateBottomSearching(true);
      }
    },
    // Cancel on screen and enabled for the focus now (iOS showsCancelButtonWhenEditing, alwaysEnablesCancelButton).
    updateCancelState(animated) {
      const model = this.model;
      if (!model) return;
      const shown = model.showsCancelButtonNow(this.data.focused);
      const enabled = model.isCancelButtonEnabled(this.data.focused);
      if (shown === this.data.cancelShown && enabled === this.data.cancelEnabled) return;
      this.setData({ cancelShown: shown, cancelEnabled: enabled, cancelAnimated: !!animated });
      this.updateStyles();
    },
    onCancelBehaviourChange() {
      if (!this.model) return;
      this.model.showsCancelButtonWhenEditing = this.properties.showsCancelButtonWhenEditing;
      this.model.alwaysEnablesCancelButton = this.properties.alwaysEnablesCancelButton;
      this.updateCancelState(false);
    },
    onScopeTitlesChange(titles) {
      if (!this.model) return;
      this.model.scopeButtonTitles = titles;
      this.setData({ scopeTitles: this.model.scopeButtonTitles, selectedScopeIndex: this.model.selectedScopeButtonIndex });
    },
    onScopeTap(event) {
      this.selectScopeButton(Number(event.currentTarget.dataset.index));
    },
    /**
     * Selects a segment of the scope bar, as a tap does (iOS `segmentedControl.selectedSegmentIndex`): `scopechange` fires
     * when the selection changed.
     */
    selectScopeButton(index) {
      return this.model.selectScopeButton(index);
    },
    /**
     * The look of the default search button as plain values (iOS `setSearchButtonLook(_:)`); an empty object takes it back.
     */
    setSearchButtonLook(look) {
      if (!this.model) return;
      this.model.setSearchButtonLook(look || {});
      this.syncItems();
    },
    /**
     * Takes the look that a preset changes as it is drawn now; calling the result puts it back (iOS `saveFieldLook()`).
     * The component draws the field from these properties, so they are what is saved, with the model's values.
     */
    saveFieldLook() {
      const keys = ['navigationFieldStyle', 'navigationFill', 'searchBarStyle', 'showsSearchIcon', 'fieldCornerRadius',
        'fieldShadowOpacity', 'fieldBackgroundColor', 'fieldBorderColor', 'fieldBorderWidth', 'fontSize', 'centersPlaceholder'];
      const saved = {};
      // navigationFill exists once a preset set it; WeChat refuses undefined in setData.
      keys.forEach((key) => { saved[key] = this.data[key] === undefined ? false : this.data[key]; });
      const restoreModel = this.model.saveFieldLook();
      return () => {
        restoreModel();
        this.setData(saved);
        this.updateStyles();
      };
    },
    /**
     * What the keyboard's search key does (iOS `submitFromKeyboard()`): the submit, or an editing bar's `editingsubmit`.
     */
    submitFromKeyboard() {
      this.model.submitFromKeyboard();
    },
    /**
     * Does what a tap on the back arrow does (iOS `goBack()`): the arrow slides out first, then `navigationtap` fires.
     */
    goBack() {
      this.model.goBack();
    },
    onClear() {
      this.model.textChanged('');
      this.setData({ text: '', inputFocus: true });
    },
    onNavigationTap() {
      this.model.navigationTapped();
    },
    onBackTap() {
      this.model.canGoBack = this.properties.canGoBack !== false;
      this.model.backButtonTapped();
    },
    onForwardTap() {
      this.model.canGoForward = this.properties.canGoForward !== false;
      this.model.forwardButtonTapped();
    },
    onVoiceTap() {
      this.model.voiceTapped();
    },
    onSearchButtonTap() {
      this.model.searchButtonTapped();
    },
    onSubmitTap() {
      this.submit();
    },
    onNotEditableTap() {
      if (this.properties.pushesOnTap) this.performFirstLevelTap();
      else this.triggerEvent('tapwhilenoteditable');
    },
    onIconTap() {
      this.setIconified(false);
    },
    /**
     * Sets the text and, with `submit` and a non-empty text, submits it (iOS `-setText:submit:`).
     */
    setText(value, submit) {
      this.model.setText(value || '', false);
      this.setData({ text: this.model.text });
      this.updateBottomSearching(false);
      if (submit) this.model.submit();
    },
    /**
     * Opens (with the expansion animation, then editing) or closes the field (iOS `-setIconified:animated:`).
     */
    setIconified(iconified) {
      if (iconified === this.data.collapsed) return;
      if (iconified) {
        this.setData({ collapsed: true, revealing: false, inputFocus: false });
        this.model.setIconified(true, false);
        return;
      }
      // The field starts hidden at the icon (revealing), then the next frame opens it, so the transition runs.
      this.setData({ collapsed: false, revealing: true });
      this.model.setIconified(false, false);
      setTimeout(() => this.setData({ revealing: false, inputFocus: true }), 30);
    },
    /**
     * Focuses the field, which raises the keyboard.
     */
    showKeyboard() {
      this.model.showKeyboard();
    },
    /**
     * Ends editing, which lowers the keyboard.
     */
    hideKeyboard() {
      this.model.hideKeyboard();
    },
    onItemTap(event) {
      const index = Number(event.currentTarget.dataset.index);
      const item = this.model.items[index];
      if (!item || !item.isEnabled) return;
      // An animated icon plays on each tap (iOS `CYLSearchBarItemButton`).
      if (item.animationURL) {
        const button = this.selectComponent(`#cyl-bar-item-${index}`);
        if (button && typeof button.playAnimation === 'function') button.playAnimation();
      }
      this.model.itemTapped(item);
      this.syncItems();
    },

    // The "multiple" mode.
    syncSearches() {
      const model = this.model;
      const completed = model.completedSearches;
      const itemFormat = text('multisearch.item');
      this.setData({
        editingNewSearch: model.isEditingNewSearch,
        text: model.text,
        selectedSearchIndex: model.selectedSearchIndex,
        searchItems: completed.map((value, index) => ({
          text: value,
          label: `${value}, ${cylFormatString(itemFormat, [index + 1, completed.length])}`,
        })),
      });
    },
    /**
     * Starts a new search and shows the keyboard (iOS `beginNewSearch()`).
     */
    beginNewSearch() {
      this.model.beginNewSearch();
      this.syncSearches();
    },
    /**
     * Completes the search being typed (iOS `completeSearch()`); a search shorter than `minimumTextLength` is dropped.
     */
    completeSearch() {
      this.model.completeSearch();
      this.syncSearches();
    },
    /**
     * Adds a completed search without typing it and selects it (iOS `addSearch(_:)`).
     */
    addSearch(value) {
      this.model.addSearch(value);
      this.syncSearches();
    },
    /**
     * Selects a search, like a tap on it (iOS `selectSearch(at:)`).
     */
    selectSearch(index) {
      this.model.selectSearch(index);
      this.model.hideKeyboard();
      this.syncSearches();
    },
    /**
     * Removes a search, like a tap on its remove button (iOS `removeSearch(at:)`).
     */
    removeSearch(index) {
      this.model.removeSearch(index);
      this.syncSearches();
    },
    /**
     * The searches: the completed ones, then the one being typed (iOS `searches`).
     */
    searches() {
      return this.model.searches;
    },
    // The new-search button: a new search, or the one being typed is completed.
    onNewSearchTap() {
      if (this.model.isEditingNewSearch) this.completeSearch();
      else this.beginNewSearch();
    },
    onSearchInput(event) {
      this.model.textChanged(event.detail.value);
      // The model enforces maximumTextLength; the field shows what it kept.
      this.setData({ text: this.model.text });
    },
    onSearchConfirm() {
      this.completeSearch();
    },
    onSearchTap(event) {
      this.selectSearch(Number(event.currentTarget.dataset.index));
    },
    onRemoveSearchTap(event) {
      this.removeSearch(Number(event.currentTarget.dataset.index));
    },
  },
});
