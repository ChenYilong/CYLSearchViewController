import type * as React from 'react';
import {
  codegenNativeCommands,
  codegenNativeComponent,
  type CodegenTypes,
  type HostComponent,
  type ViewProps,
} from 'react-native';

type TextEvent = Readonly<{
  text: string;
}>;

type IndexedTextEvent = Readonly<{
  text: string;
  index: CodegenTypes.Int32;
}>;

type IndexEvent = Readonly<{
  index: CodegenTypes.Int32;
}>;

type CancelEvent = Readonly<{}>;

type ItemSelectEvent = Readonly<{
  index: CodegenTypes.Int32;
  selected: boolean;
}>;

type IconifiedEvent = Readonly<{
  iconified: boolean;
}>;

type ActiveEvent = Readonly<{
  active: boolean;
}>;

type BackButtonEvent = Readonly<{
  tapped: boolean;
}>;

type BarStateEvent = Readonly<{
  requestId: CodegenTypes.Int32;
  selectedIndex: CodegenTypes.Int32;
  selectedSearchIndex: CodegenTypes.Int32;
  isEditingNewSearch: boolean;
  isBackButtonShown: boolean;
  backButtonProgress: CodegenTypes.Double;
  isEmbeddedInNavigationBar: boolean;
}>;

export interface NativeProps extends ViewProps {
  /**
   * One of the looks the core ships (`applyPreset(_:)`): "navigationField", "pill", "rounded", "outlined" or
   * "centeredCapsule". While it is set it decides the field's look: `searchBarStyle`, `fieldShadowOpacity`,
   * `centersPlaceholder` and `navigationFieldStyle` are not applied. Android only so far.
   */
  preset?: string;
  /**
   * The URL (navigation field) style of a web view's address bar: the back button on the left and the forward button on the
   * right of the bar (`showsBackForwardButtons`, Android core). Each reports its own tap (`onBackButtonClicked`,
   * `onForwardButtonClicked`) and has its own enabled state (`canGoBack`, `canGoForward`). Default false.
   */
  showsBackForwardButtons?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * Whether the back button is enabled (a web view's `canGoBack`): a disabled button is dimmed and ignores taps. Default true.
   */
  canGoBack?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * Whether the forward button is enabled (a web view's `canGoForward`). Default true.
   */
  canGoForward?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * The look of both buttons (`backForwardButtonStyle`): "flat" (default, a solid circle) or "liquidGlass" (a translucent,
   * lightly bordered circle). Can be switched at any time.
   */
  backForwardButtonStyle?: CodegenTypes.WithDefault<string, 'flat'>;
  /**
   * The look of the Cancel button: its title (the default, "text") or a cross in a grey circle ("icon").
   */
  cancelButtonStyle?: CodegenTypes.WithDefault<string, 'text'>;
  /**
   * The progress of a page load, 0 to 1, that animates the search icon (`searchIconLoadProgress`): from the start of the
   * load (above 0) to its end (1) the icon plays, and at 0 or 1 it rests. Android only so far.
   */
  searchIconLoadProgress?: CodegenTypes.WithDefault<CodegenTypes.Double, 0>;
  /**
   * The animation engine that plays the search icon, one of `CYLSearchIconEngines` (`preferredSearchIconEngine`). Empty
   * takes the engine the app loaded; when the app loaded several, name one here, else none plays. Android only so far.
   */
  preferredSearchIconEngine?: CodegenTypes.WithDefault<string, ''>;
  /**
   * Whether, when no engine plays the icon, the static magnifier is drawn frame by frame while the page loads
   * (`searchIconAnimatesFramesWithoutEngine`). Android only so far.
   */
  searchIconAnimatesFramesWithoutEngine?: CodegenTypes.WithDefault<
    boolean,
    true
  >;
  /**
   * The search engine a typed phrase is sent to in the URL style: a URL with `{query}` where the phrase goes. Default
   * Google.
   */
  searchEngineURLTemplate?: CodegenTypes.WithDefault<
    string,
    'https://www.google.com/search?q={query}'
  >;
  /**
   * The back button was tapped (`searchBarViewBackButtonClicked`): the host calls its web view's `goBack`. Not sent while
   * `canGoBack` is false.
   */
  onBackButtonClicked?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The forward button was tapped (`searchBarViewForwardButtonClicked`): the host calls `goForward`. Not sent while
   * `canGoForward` is false.
   */
  onForwardButtonClicked?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The URL field preset of a field that holds an address (Android core `applyURLFieldInput()`): the URL keyboard, no
   * capitalization, no correction, Go as the return key, `selectsAllOnFocus`, `showsCancelButtonWhenEditing` and
   * `isURLField`. It sets input behaviour only, so it combines with any look (`preset`, `navigationFieldStyle`). The native
   * bar applies it first: `selectsAllOnFocus`, `isURLField` and the settings of `optionsJSON` (`keyboardType`,
   * `returnKeyType`, ...) are written after it and win. False gives the bar back the input settings it had before. Default
   * false. Android only so far; iOS needs the native side.
   */
  urlFieldInput?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * Whether the whole text is selected when the field gets the focus, as a browser's address field does
   * (`selectsAllOnFocus`). The native bar writes the value it gets; the `CYLSearchBarView` component sends the value of
   * `urlFieldInput` while this is left out. Default false. Android only so far; iOS needs the native side.
   */
  selectsAllOnFocus?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * Whether the page of the field's address is loading (`isLoading`): while true the default search button is a stop
   * button and a tap sends `onStopButtonClicked` instead of `onSubmit` or `onSearchButtonTap`. A bar without the default
   * search button shows no stop button. Default false. Android only so far; iOS needs the native side.
   */
  isLoading?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * Whether the field holds an address (`isURLField`); the search page then records a submitted text in its history as
   * the completed address (`CYLSearchURLCompletion.completedURL`). The native bar writes the value it gets; the
   * `CYLSearchBarView` component sends the value of `urlFieldInput` while this is left out. Default false. Android only so
   * far; iOS needs the native side.
   */
  isURLField?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The stop button was tapped (`searchBarViewStopButtonClicked`): the host calls its web view's `stopLoading`. Sent only
   * while `isLoading` is true.
   */
  onStopButtonClicked?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The placeholder.
   */
  placeholder?: string;
  /**
   * The text; "" keeps what the person typed.
   */
  text?: string;
  /**
   * Shows Cancel after the field.
   */
  showsCancelButton?: boolean;
  /**
   * The field's shadow, 0 to 1.
   */
  fieldShadowOpacity?: CodegenTypes.WithDefault<CodegenTypes.Double, 0.06>;
  /**
   * "light" or "dark".
   */
  colorScheme?: string;
  /**
   * The fixed look of the bar: "plain" (default) or "bordered".
   */
  searchBarStyle?: string;
  /**
   * Draws the magnifier at the start of the field.
   */
  showsSearchIcon?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The core navigation field preset (iOS `applyNavigationFieldStyle()`): bordered capsule radius 18, soft shadow 0.06, no
   * magnifier, 16 text that scales, an opaque white (light) or black (dark) fill. It wins over `searchBarStyle`,
   * `fieldShadowOpacity` and `showsSearchIcon`.
   */
  navigationFieldStyle?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The BottomSearchBar style (iOS `bottomSearchBar(placeholder:)`, docs/bottom-search-bar.md): a 44 pt capsule with a
   * magnifier and a round close button while searching. Place it with `CYLSearchBarView.installAtBottom`. On iOS it needs the pod's `BottomBar` subspec.
   */
  bottomSearchBarStyle?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The core's default search button after the field and the items (iOS and Android `showsSearchButton`): true by default; an
   * editing bar (`editingBar`) and `mode="multiple"` never show it. A tap submits the text (`onSubmit`), also when the text is empty.
   */
  showsSearchButton?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * What the default search button shows (`searchButtonStyle`): "icon" (default, the core's
   * magnifier in a filled capsule, 28 high, inverse color).
   */
  searchButtonStyle?: CodegenTypes.WithDefault<string, 'icon'>;
  /**
   * The title of the default search button (`searchButtonTitle`); empty is the localized "Search".
   */
  searchButtonTitle?: string;
  /**
   * The icon of the default search button in the "icon" style (`searchButtonImage`): a URL, a file URI or an image resource
   * name; empty (the default) is the core's built-in magnifier. Android; the iOS side does not read it yet.
   */
  searchButtonImage?: string;
  /**
   * True when the host handles the default search button itself (`searchButtonHandler`): a tap sends `onSearchButtonTap` instead of
   * `onSubmit`. The `CYLSearchBarView` component sets it from its `searchButtonHandler` prop.
   */
  hasSearchButtonHandler?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The field focuses itself (and the keyboard shows) every time the bar appears on screen, like a `viewDidAppear`: the first
   * entry, a tab switch, a push and pop and the return from the background. Default false. Page-depth rule (owner, 2026-11-26): it auto-focuses only on a second-level or deeper page, never on a first-level page (see `pageDepth`). Android: the core
   * (`CYLSearchBarView.focusesOnAppear`) watches attach, visibility, window focus and the Activity's resume, so no JS side
   * moment is needed (an AppState listener cannot tell whether the bar is on screen).
   */
  focusesOnAppear?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The depth of the page that holds the bar for the `focusesOnAppear` page-depth rule: 0 is a first-level page (a root tab, the
   * first page of a stack), 1 or more a second-level or deeper page; pass the navigator stack index (React Navigation
   * `navigation.getState().index`, or `canGoBack() ? 1 : 0`). Default -1: unset, the Android core derives it from the fragment back
   * stack (`CYLSearchBarView.pageDepth`), which an all-React-Native app never fills, so set it there.
   */
  pageDepth?: CodegenTypes.WithDefault<CodegenTypes.Int32, -1>;
  /**
   * The bar sits in a navigation bar the core creates (`CYLSearchNavigationBar`, 44 pt high, the field 36 pt) instead of
   * being a plain view: the page always has its search bar in a navigation bar. Default true, as on iOS; pass false to keep
   * the bar a plain view where it is laid out.
   */
  embedsInNavigationBar?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * With `embedsInNavigationBar`: the navigation bar has the back button of a second-level page on its leading side and
   * the search bar takes the width that is left; a tap reports `onBackButtonTap` (the host closes the page). Default
   * false.
   */
  showsBackButton?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * With `showsBackButton`: the bar starts whole and the back button slides in while the width shrinks (the continuation of the
   * first-level bar that pushed this page; Android core `showBackButton(animated)`); a later change of `showsBackButton`
   * animates too. False: at once. Default true.
   */
  animatesBackButton?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * First-level page (with `embedsInNavigationBar`): the bar is shown whole and a tap on its field does not edit. The native core
   * brings the back button in (animated) and sends `onFirstLevelTap`, where the page pushes the second-level search page, whose
   * bar sets `showsBackButton`. Default false.
   */
  pushesOnTap?: CodegenTypes.WithDefault<boolean, false>;
  /**
   * The appended items as JSON (an array of `CYLSearchBarItem` values; see `CYLSearchBarView` in index.tsx).
   */
  itemsJSON?: string;
  /**
   * "single" (one field, the default) or "multiple" (several searches side by side, `CYLSearchBarMode`).
   */
  mode?: string;
  /**
   * "multiple" mode: the completed searches; a new list replaces the native ones, the last one selected.
   */
  searches?: ReadonlyArray<string>;
  /**
   * "multiple" mode: a search shorter than this is dropped when it is completed (3 by default).
   */
  minimumTextLength?: CodegenTypes.WithDefault<CodegenTypes.Int32, 3>;
  /**
   * The editing bar (iOS `CYLSearchBarView.editingBar(placeholder:actionTitle:)`): no magnifier, `actionTitle` ("Add",
   * "Done") as the trailing button, which submits the trimmed text as the return key does (`onEditingSubmit`). The host keeps
   * it above the keyboard (`KeyboardAvoidingView`). Given a `text` (a tag's title to rename), the editing bar takes the
   * keyboard with the text selected.
   */
  editingBar?: boolean;
  actionTitle?: string;
  /**
   * Applies `CYLSearchBarAppearance.default` (`applyDefaultAppearance()`) before the other style options. The options
   * below (`centersPlaceholder` to `onActiveChange`) are members of `CYLSearchBarView` on iOS and Android.
   */
  usesDefaultAppearance?: boolean;
  /**
   * The placeholder and its magnifier sit in the middle of the field at rest and at the start while editing (`centersPlaceholder`).
   */
  centersPlaceholder?: boolean;
  /**
   * Colors as "#RRGGBB" or "#AARRGGBB"; empty keeps the appearance's.
   */
  placeholderColor?: string;
  textColor?: string;
  /**
   * The field's margins in points / dp, [top, left, bottom, right], at rest and while searching (`textFieldMarginsProvider(bar, active)`);
   * empty means none.
   */
  fieldMargins?: ReadonlyArray<CodegenTypes.Double>;
  searchingFieldMargins?: ReadonlyArray<CodegenTypes.Double>;
  /**
   * Cancel's margins, [top, left, bottom, right], at rest and while searching (`cancelButtonMarginsProvider(bar, active)`); a
   * negative left pulls Cancel toward the field.
   */
  cancelMargins?: ReadonlyArray<CodegenTypes.Double>;
  searchingCancelMargins?: ReadonlyArray<CodegenTypes.Double>;
  /**
   * Cancel and the accessories change with an animation (`setShowsCancelButton(_:animated:)`); false changes at once.
   */
  animatesChanges?: CodegenTypes.WithDefault<boolean, true>;
  /**
   * The view before the field (`leadingView`) and the views after the text (`trailingAccessoryViews`, a JSON array), each a
   * spec drawn by the wrapper (`{"kind":"square","size":30,"color":"#FF3B30","label":"..."}`, a stroked rounded square);
   * shown or hidden by `showsLeadingView` and `showsTrailingAccessoryViews`, animated unless `animatesChanges` is false.
   */
  leadingViewJSON?: string;
  trailingAccessoryViewsJSON?: string;
  showsLeadingView?: boolean;
  showsTrailingAccessoryViews?: boolean;
  /**
   * `appearanceStyle`: a `CYLSearchBarAppearance` as JSON (`{"textColor","placeholderColor","tintColor","cancelTitle","fieldBackgroundColor","fieldCornerRadius","fontSize"}`).
   */
  appearanceStyleJSON?: string;
  /**
   * The font of Cancel's title (`cancelButtonFont`) as JSON (`{"size":17,"weight":"semibold"}`); empty keeps the bar's font.
   */
  cancelButtonFontJSON?: string;
  /**
   * The optional settings of the bar as JSON, under the iOS names (see `CYLSearchBarView` in index.tsx). Android reads it;
   * iOS reads `navigationImage` and `navigationAccessibilityLabel`.
   */
  optionsJSON?: string;
  /**
   * The look of the default search button as JSON (`searchButtonItem`). Android only so far.
   */
  searchButtonLookJSON?: string;
  /**
   * Whether the host decides about each submit: the native view holds it and sends `onShouldSubmitText`. Android only
   * so far.
   */
  asksBeforeSubmit?: boolean;
  /**
   * A submit is held back until `approveSubmit` (`searchBarView(_:shouldSubmitText:)`). Android only so far.
   */
  onShouldSubmitText?: CodegenTypes.DirectEventHandler<TextEvent>;
  /**
   * The answer to the `requestState` command. Android only so far.
   */
  onBarState?: CodegenTypes.DirectEventHandler<BarStateEvent>;
  /**
   * The bar was tapped while `isEditable` is false (`searchBarViewDidTapWhileNotEditable(_:)`). Android only so far.
   */
  onTapWhileNotEditable?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The voice button was tapped (`searchBarViewVoiceButtonClicked(_:)`; `showsVoiceButton`). Android only so far.
   */
  onVoiceButtonTap?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The button of `navigationIcon` or `navigationImage` was tapped (`searchBarViewNavigationButtonClicked(_:)`). iOS
   * has the button of `navigationImage` only.
   */
  onNavigationButtonTap?: CodegenTypes.DirectEventHandler<CancelEvent>;
  /**
   * The field of an iconified bar opened or closed (`searchBarView(_:didChangeIconified:)`). Android only so far.
   */
  onIconifiedChange?: CodegenTypes.DirectEventHandler<IconifiedEvent>;
  /**
   * The field gained or lost the focus (iOS: the bar is editing; `searchController.isActive` once a controller owns it).
   */
  onActiveChange?: CodegenTypes.DirectEventHandler<ActiveEvent>;
  onItemSelect?: CodegenTypes.DirectEventHandler<ItemSelectEvent>;
  /**
   * The back button of the navigation bar was tapped (`showsBackButton`): the host closes the page.
   */
  onBackButtonTap?: CodegenTypes.DirectEventHandler<BackButtonEvent>;
  /**
   * The first-level field was tapped (`pushesOnTap`): push the second-level search page.
   */
  onFirstLevelTap?: CodegenTypes.DirectEventHandler<BackButtonEvent>;
  /**
   * The text changed: `index` is the search being typed in "multiple" mode, -1 in "single" mode.
   */
  onTextChange?: CodegenTypes.DirectEventHandler<IndexedTextEvent>;
  /**
   * "multiple" mode: a typed search was completed and became the search at `index`.
   */
  onCompleteSearch?: CodegenTypes.DirectEventHandler<IndexedTextEvent>;
  /**
   * "multiple" mode: the search at `index` was removed.
   */
  onRemoveSearch?: CodegenTypes.DirectEventHandler<IndexEvent>;
  /**
   * "multiple" mode: the search at `index` was selected by a tap.
   */
  onSelectSearch?: CodegenTypes.DirectEventHandler<IndexedTextEvent>;
  /**
   * The scope bar of `scopeButtonTitles` selected the title at `index` (iOS `segmentedControl`, its value-changed event).
   * Android only so far.
   */
  onScopeChange?: CodegenTypes.DirectEventHandler<IndexEvent>;
  onSubmit?: CodegenTypes.DirectEventHandler<TextEvent>;
  /**
   * The default search button was tapped while `hasSearchButtonHandler` is true (`searchButtonHandler`), with the current text.
   */
  onSearchButtonTap?: CodegenTypes.DirectEventHandler<TextEvent>;
  /**
   * The editing bar's action button or return key, with the trimmed text (not sent for empty text); the field clears after it.
   */
  onEditingSubmit?: CodegenTypes.DirectEventHandler<TextEvent>;
  onCancel?: CodegenTypes.DirectEventHandler<CancelEvent>;
}

export default codegenNativeComponent<NativeProps>(
  'CylsearchBarView'
) as HostComponent<NativeProps>;

interface NativeCommands {
  /**
   * Starts (focus, the keyboard rises) or ends (focus leaves) the search from code (`isActive`).
   */
  setActive: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    active: boolean
  ) => void;
  /**
   * Plays the animation of the item at `index` again from the start (`CYLSearchBarItem.restartAnimation()`).
   */
  restartItemAnimation: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    index: CodegenTypes.Int32
  ) => void;
  /**
   * What a tap on the back arrow does (for the hardware back key): the arrow slides out, then `onBackButtonTap`.
   */
  goBack: (viewRef: React.ElementRef<HostComponent<NativeProps>>) => void;
  /**
   * Sets the text and, with `submit`, submits it (`setText(_:submit:)`). The commands below are Android only so far.
   */
  setText: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    text: string,
    submit: boolean
  ) => void;
  /**
   * Submits the current text (`submit()`).
   */
  submit: (viewRef: React.ElementRef<HostComponent<NativeProps>>) => void;
  /**
   * What a tap on the field of a first-level bar does (`performFirstLevelTap()`).
   */
  performFirstLevelTap: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * Takes the back button before the field out (`hideBackButton(animated:)`).
   */
  hideBackButton: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    animated: boolean
  ) => void;
  /**
   * Ends editing and hides the keyboard (`hideKeyboard()`).
   */
  hideKeyboard: (viewRef: React.ElementRef<HostComponent<NativeProps>>) => void;
  /**
   * Opens or closes the field of an iconified bar (`setIconified(_:animated:)`).
   */
  setIconified: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    iconified: boolean,
    animated: boolean
  ) => void;
  /**
   * "multiple" mode: starts a new search (`beginNewSearch()`).
   */
  beginNewSearch: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * "multiple" mode: completes the search being typed (`completeSearch()`).
   */
  completeSearch: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>
  ) => void;
  /**
   * "multiple" mode: selects a search (`selectSearch(at:)`).
   */
  selectSearch: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    index: CodegenTypes.Int32
  ) => void;
  /**
   * The host's yes to `onShouldSubmitText`.
   */
  approveSubmit: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    text: string
  ) => void;
  /**
   * Asks for what the bar shows now; `onBarState` answers with the same number.
   */
  requestState: (
    viewRef: React.ElementRef<HostComponent<NativeProps>>,
    requestId: CodegenTypes.Int32
  ) => void;
}

export const Commands = codegenNativeCommands<NativeCommands>({
  supportedCommands: [
    'setActive',
    'restartItemAnimation',
    'goBack',
    'setText',
    'submit',
    'performFirstLevelTap',
    'hideBackButton',
    'hideKeyboard',
    'setIconified',
    'beginNewSearch',
    'completeSearch',
    'selectSearch',
    'approveSubmit',
    'requestState',
  ],
});
