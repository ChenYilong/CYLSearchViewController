import {
  useImperativeHandle,
  useRef,
  useState,
  type ElementRef,
  type Ref,
} from 'react';
import { useColorScheme, type ViewProps } from 'react-native';
import CylsearchBarViewNative, {
  Commands as BarCommands,
  type NativeProps as NativeSearchBarProps,
} from './CylsearchBarViewNativeComponent';
import CylsearchListViewNative, {
  Commands as ListCommands,
  type NativeProps as NativeListProps,
} from './CylsearchListViewNativeComponent';
import CylsearchTagListViewNative, {
  type NativeProps as TagListProps,
} from './CylsearchTagListViewNativeComponent';
import CylsearchPlaceholderViewNative, {
  type NativeProps as PlaceholderProps,
} from './CylsearchPlaceholderViewNativeComponent';
import CylsearchViewNative, {
  type NativeProps as NativeSearchViewProps,
} from './CylsearchViewNativeComponent';

import {
  cylBarForwards,
  cylListForwards,
  cylInsetsArray,
  cylSearchBarItemsJSON,
  cylSearchBarOptions,
  cylSearchBarSelectedItem,
  cylSearchViewShowsResults,
  cylSearchViewSuggestionStyle,
  type CYLEdgeInsets,
  type CYLFont,
  type CYLSearchBarAccessory,
  type CYLSearchBarAppearance,
  type CYLSearchBarItem,
  type CYLSearchBarMode,
} from './CYLSearchProps';

export type {
  TagListProps,
  PlaceholderProps,
  CYLSearchBarItem,
  CYLSearchBarMode,
  CYLEdgeInsets,
  CYLFont,
  CYLSearchBarAccessory,
  CYLSearchBarAppearance,
};
export {
  cylBarForwards,
  cylListForwards,
  cylSearchBarOptions,
  CYL_SEARCH_BAR_OPTION_KEYS,
  cylAccessoriesJSON,
  cylAccessoryJSON,
  cylFontJSON,
  cylAppearanceJSON,
  cylInsetsArray,
  cylResultsForQuery,
  cylSplitMatch,
  cylTagSubtitles,
  CYL_TAG_TITLE_SINGLE_LINE,
  CYL_TAG_TITLE_UNLIMITED,
} from './CYLSearchProps';

/**
 * The search page's props: the native props, `showsResults` defaulting to whether `results` is given.
 */
export type SearchViewProps = NativeSearchViewProps;

/**
 * The built-in navigation button before the field (`CYLSearchBarNavigationIcon`).
 */
export type CYLSearchBarNavigationIcon = 'none' | 'arrow' | 'search';
/**
 * Where the button of an iconified bar sits (`CYLSearchBarIconPosition`).
 */
export type CYLSearchBarIconPosition = 'trailing' | 'center' | 'leading';
/**
 * How the field of an iconified bar opens and closes (`CYLSearchBarExpansionAnimation`).
 */
export type CYLSearchBarExpansionAnimation = 'fade' | 'circularReveal';
/**
 * The keyboard of the field (`UIKeyboardType`).
 */
export type CYLSearchKeyboardType =
  'text' | 'emailAddress' | 'url' | 'phone' | 'number' | 'decimal';
/**
 * The return key of the keyboard (`UIReturnKeyType`).
 */
export type CYLSearchReturnKeyType = 'search' | 'go' | 'done' | 'send' | 'next';
/**
 * Automatic capitalization in the field (`UITextAutocapitalizationType`).
 */
export type CYLTextAutocapitalizationType =
  'none' | 'words' | 'sentences' | 'characters';
/**
 * Autocorrection in the field (`UITextAutocorrectionType`).
 */
export type CYLTextAutocorrectionType = 'default' | 'no' | 'yes';

/**
 * The search bar's props: the native props, with `items` in place of their JSON.
 */
export type SearchBarProps = Omit<
  NativeSearchBarProps,
  | 'itemsJSON'
  | 'onItemSelect'
  | 'mode'
  | 'fieldMargins'
  | 'searchingFieldMargins'
  | 'cancelMargins'
  | 'searchingCancelMargins'
  | 'leadingViewJSON'
  | 'trailingAccessoryViewsJSON'
  | 'showsLeadingView'
  | 'showsTrailingAccessoryViews'
  | 'appearanceStyleJSON'
  | 'cancelButtonFontJSON'
  | 'optionsJSON'
  | 'hasSearchButtonHandler'
  | 'onSearchButtonTap'
> & {
  /**
   * The field's margins at rest and while searching (`textFieldMargins` / `textFieldMarginsProvider(bar, active)`).
   */
  fieldMargins?: CYLEdgeInsets;
  searchingFieldMargins?: CYLEdgeInsets;
  /**
   * Cancel's margins at rest and while searching (`cancelButtonMarginsProvider(bar, active)`).
   */
  cancelMargins?: CYLEdgeInsets;
  searchingCancelMargins?: CYLEdgeInsets;
  /**
   * Whether a tap may start editing; false uses the bar as a button, reported by `onTapWhileNotEditable` (a fixed answer to
   * `searchBarViewShouldBeginEditing(_:)`). Default true.
   */
  isEditable?: boolean;
  // The settings below keep what the native core has while they are left out. Only the Android bridge reads them so far.
  /**
   * The color of the text cursor (iOS `cursorColor`; Android needs API 29). "#RRGGBB" or "#AARRGGBB".
   */
  cursorColor?: string;
  /**
   * The height of the field (iOS `fieldHeight`).
   */
  fieldHeight?: number;
  /**
   * The space around the field (iOS `contentInsets`).
   */
  contentInsets?: CYLEdgeInsets;
  /**
   * The width of the field border (iOS `fieldBorderWidth`).
   */
  fieldBorderWidth?: number;
  /**
   * The tint of the magnifier (iOS `searchIconTintColor`). "#RRGGBB" or "#AARRGGBB".
   */
  searchIconTintColor?: string;
  /**
   * The icon and title color of items without their own (iOS `itemTintColor`). "#RRGGBB" or "#AARRGGBB".
   */
  itemTintColor?: string;
  /**
   * An image (a URL, a file URI or a resource name) drawn behind the content of the field (iOS
   * `fieldBackgroundImage`).
   */
  fieldBackgroundImage?: string;
  /**
   * Whether Cancel ends editing (iOS `cancelButtonEndsEditing`).
   */
  cancelButtonEndsEditing?: boolean;
  /**
   * Whether Cancel clears the text (iOS `clearsTextOnCancel`).
   */
  clearsTextOnCancel?: boolean;
  /**
   * Whether ending editing clears the text (iOS `clearsTextOnEndEditing`).
   */
  clearsTextOnEndEditing?: boolean;
  /**
   * A built-in navigation button before the field (iOS `navigationIcon`).
   */
  navigationIcon?: CYLSearchBarNavigationIcon;
  /**
   * An image (a URL, a file URI or a resource name) for the navigation button; it wins over `navigationIcon` (iOS
   * `navigationImage`).
   */
  navigationImage?: string;
  /**
   * What a screen reader reads for the navigation button (iOS `navigationAccessibilityLabel`).
   */
  navigationAccessibilityLabel?: string;
  /**
   * A circle behind the navigation icon (iOS `navigationBackgroundColor`). "#RRGGBB" or "#AARRGGBB".
   */
  navigationBackgroundColor?: string;
  /**
   * The shadow of that circle, 0 to 1 (iOS `navigationShadowOpacity`).
   */
  navigationShadowOpacity?: number;
  /**
   * Shows the voice button while the text is empty (iOS `showsVoiceButton`).
   */
  showsVoiceButton?: boolean;
  /**
   * An image (a URL, a file URI or a resource name) for the voice button (iOS `voiceImage`).
   */
  voiceImage?: string;
  /**
   * Shows the submit button while there is text (iOS `showsSubmitButton`).
   */
  showsSubmitButton?: boolean;
  /**
   * An image (a URL, a file URI or a resource name) for the submit button (iOS `submitImage`).
   */
  submitImage?: string;
  /**
   * An image (a URL, a file URI or a resource name) for the clear button (iOS `clearImage`).
   */
  clearImage?: string;
  /**
   * The keyboard (iOS `keyboardType`).
   */
  keyboardType?: CYLSearchKeyboardType;
  /**
   * The return key (iOS `returnKeyType`).
   */
  returnKeyType?: CYLSearchReturnKeyType;
  /**
   * Automatic capitalization (iOS `autocapitalizationType`).
   */
  autocapitalizationType?: CYLTextAutocapitalizationType;
  /**
   * Autocorrection (iOS `autocorrectionType`).
   */
  autocorrectionType?: CYLTextAutocorrectionType;
  /**
   * Hides the typed characters (iOS `isSecureTextEntry`).
   */
  isSecureTextEntry?: boolean;
  /**
   * The longest text a person can type, 0 for no limit (iOS `maximumTextLength`).
   */
  maximumTextLength?: number;
  /**
   * Shows only a search button instead of the field (iOS `isIconified`). The native view follows a new value; the
   * user opens and closes the field in between, reported by `onIconifiedChange`.
   */
  isIconified?: boolean;
  /**
   * Whether the field closes to its icon when editing ends with no text (iOS `iconifiedByDefault`).
   */
  iconifiedByDefault?: boolean;
  /**
   * How the field opens and closes (iOS `expansionAnimation`).
   */
  expansionAnimation?: CYLSearchBarExpansionAnimation;
  /**
   * Where the button of an iconified bar sits (iOS `iconPosition`).
   */
  iconPosition?: CYLSearchBarIconPosition;
  /**
   * The length of the opening and closing animations (iOS `animationDuration`). In seconds.
   */
  animationDuration?: number;
  /**
   * "multiple" mode: a shorter search is dropped (iOS `minimumTextLength`).
   */
  minimumTextLength?: number;
  /**
   * "multiple" mode: the color of the indicator (iOS `searchIndicatorColor`). "#RRGGBB" or "#AARRGGBB".
   */
  searchIndicatorColor?: string;
  /**
   * "multiple" mode: the opacity of unselected searches (iOS `unselectedSearchAlpha`).
   */
  unselectedSearchAlpha?: number;
  /**
   * "multiple" mode: the width of the field of a new search (iOS `searchFieldWidth`).
   */
  searchFieldWidth?: number;
  /**
   * "multiple" mode: an image (a URL, a file URI or a resource name) for the new search button (iOS
   * `newSearchImage`).
   */
  newSearchImage?: string;
  /**
   * "multiple" mode: an image (a URL, a file URI or a resource name) for the remove button (iOS
   * `removeSearchImage`).
   */
  removeSearchImage?: string;
  /**
   * Whether a touch outside the bar hides the keyboard (iOS `dismissesKeyboardOnOutsideTouch`).
   */
  dismissesKeyboardOnOutsideTouch?: boolean;
  /**
   * The view before the field (`leadingView`) and the views after the text (`trailingAccessoryViews`); give the specs to
   * have the views and `showsLeadingView` / `showsTrailingAccessoryViews` to show them, animated unless `animatesChanges`
   * is false (`setShowsLeadingView(_:animated:)`).
   */
  leadingView?: CYLSearchBarAccessory;
  trailingAccessoryViews?: CYLSearchBarAccessory[];
  showsLeadingView?: boolean;
  showsTrailingAccessoryViews?: boolean;
  /**
   * `CYLSearchBarAppearance` values (`appearanceStyle`).
   */
  appearanceStyle?: CYLSearchBarAppearance;
  /**
   * The font of Cancel's title (`cancelButtonFont`).
   */
  cancelButtonFont?: CYLFont;
  /**
   * @deprecated Use `leadingView`.
   */
  leadingAccessory?: CYLSearchBarAccessory;
  /**
   * @deprecated Use `trailingAccessoryViews`.
   */
  trailingAccessory?: CYLSearchBarAccessory;
  /**
   * @deprecated Use `showsLeadingView`.
   */
  showsLeadingAccessory?: boolean;
  /**
   * @deprecated Use `showsTrailingAccessoryViews`.
   */
  showsTrailingAccessory?: boolean;
  /**
   * @deprecated Use `appearanceStyle`.
   */
  appearance?: CYLSearchBarAppearance;
  /**
   * Called with the text instead of the default submit when the default search button is tapped (`searchButtonHandler`); without
   * it a tap sends `onSubmit`, also for empty text.
   */
  searchButtonHandler?: (text: string) => void;
  /**
   * The handle: `setActive(true)` starts the search (focus, the keyboard rises), `setActive(false)` ends it;
   * `restartItemAnimation(index)` plays that item's animation again from the start.
   */
  ref?: Ref<CYLSearchBarHandle>;
  /**
   * One field (`single`, the default) or several searches side by side (`multiple`).
   */
  mode?: CYLSearchBarMode;
  /**
   * The items appended after the text, in order.
   */
  items?: CYLSearchBarItem[];
  /**
   * An item was tapped, with its index, after the item's own `onPress`.
   */
  onItemSelect?: (
    item: CYLSearchBarItem,
    index: number,
    selected: boolean
  ) => void;
};

/**
 * The search page of CYLSearchViewController (iOS `CYLSearchView`, Android `CYLSearchView`): its search bar at the top,
 * the suggestions (a list or tags, the cached queries first), the `results` of the current query with pull-to-refresh
 * (`refreshEnabled`, `onRefresh`, `refreshing`) and CYLTableViewPlaceHolder's placeholders. Show it as a full screen
 * and leave it in `onClose`.
 */
export function CYLSearchView({
  showsResults,
  suggestionStyle,
  ...props
}: SearchViewProps) {
  const scheme = useColorScheme();
  return (
    <CylsearchViewNative
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      suggestionStyle={cylSearchViewSuggestionStyle(suggestionStyle)}
      showsResults={cylSearchViewShowsResults(showsResults, props.results)}
    />
  );
}

/**
 * The search bar of CYLSearchViewController (iOS and Android `CYLSearchBarView`): the field, then the appended
 * `items`, or several searches side by side with `mode="multiple"` (`searches`, `onCompleteSearch`, `onRemoveSearch`,
 * `onSelectSearch`). Give it a height (about 48).
 */
export function CYLSearchBarView({
  items = [],
  onItemSelect,
  fieldMargins,
  searchingFieldMargins,
  cancelMargins,
  searchingCancelMargins,
  leadingView,
  trailingAccessoryViews,
  showsLeadingView,
  showsTrailingAccessoryViews,
  appearanceStyle,
  cancelButtonFont,
  leadingAccessory,
  trailingAccessory,
  showsLeadingAccessory,
  showsTrailingAccessory,
  appearance,
  searchButtonHandler,
  ref,
  ...allProps
}: SearchBarProps) {
  const { optionsJSON, rest: props } = cylSearchBarOptions(allProps);
  const scheme = useColorScheme();
  const native = useRef<ElementRef<typeof CylsearchBarViewNative>>(null);
  useImperativeHandle(ref, () =>
    cylSearchBarHandle(() => native.current, BarCommands)
  );
  return (
    <CylsearchBarViewNative
      ref={native}
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      fieldMargins={cylInsetsArray(fieldMargins)}
      searchingFieldMargins={cylInsetsArray(searchingFieldMargins)}
      cancelMargins={cylInsetsArray(cancelMargins)}
      searchingCancelMargins={cylInsetsArray(searchingCancelMargins)}
      {...cylBarForwards({
        leadingView,
        trailingAccessoryViews,
        showsLeadingView,
        showsTrailingAccessoryViews,
        appearanceStyle,
        cancelButtonFont,
        leadingAccessory,
        trailingAccessory,
        showsLeadingAccessory,
        showsTrailingAccessory,
        appearance,
      })}
      itemsJSON={cylSearchBarItemsJSON(items)}
      optionsJSON={optionsJSON}
      hasSearchButtonHandler={searchButtonHandler != null}
      onSearchButtonTap={(event) =>
        searchButtonHandler?.(event.nativeEvent.text)
      }
      onItemSelect={(event) => {
        const { index, selected } = event.nativeEvent;
        const item = cylSearchBarSelectedItem(items, index, selected);
        if (item) onItemSelect?.(item, index, selected);
      }}
    />
  );
}

/**
 * CollectionViewClassifyMenu's tag list (the view of the tag style): it takes the height its tags need, folded to two
 * rows behind a chevron by default.
 */
export function CYLTagListView({
  style,
  onHeightChange,
  ...props
}: TagListProps & ViewProps) {
  const scheme = useColorScheme();
  const [height, setHeight] = useState(44);
  return (
    <CylsearchTagListViewNative
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      style={[{ height }, style]}
      onHeightChange={(event) => {
        setHeight(event.nativeEvent.height);
        onHeightChange?.(event);
      }}
    />
  );
}

/**
 * CYLTableViewPlaceHolder's placeholder (`CYLPlaceholderView`): the image of `placeholderStyle` ("empty", "noResults",
 * "personOff", …) above `text`, at its content size (give it a height or let flex size it).
 */
export function CYLPlaceholderView(props: PlaceholderProps & ViewProps) {
  const scheme = useColorScheme();
  return (
    <CylsearchPlaceholderViewNative
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
    />
  );
}
/**
 * What a `CYLSearchBarView` ref offers.
 */
export type CYLSearchBarHandle = {
  /**
   * Starts (focus, the keyboard rises) or ends the search from code (`isActive`).
   */
  setActive: (active: boolean) => void;
  /**
   * Plays the animation of the item at `index` again from the start (`CYLSearchBarItem.restartAnimation()`).
   */
  restartItemAnimation: (index: number) => void;
  /**
   * Does what a tap on the back arrow does: the arrow slides out, then `onBackButtonTap` (call it from the hardware back key).
   */
  goBack: () => void;
};

/**
 * The `CYLSearchBarHandle` of a bar: every method sends its command to the native bar, once that exists.
 * `commands` are the bar's native commands (`Commands` of `CylsearchBarViewNativeComponent`).
 */
export function cylSearchBarHandle<T>(
  native: () => T | null,
  commands: {
    setActive: (view: T, active: boolean) => void;
    restartItemAnimation: (view: T, index: number) => void;
    goBack: (view: T) => void;
  }
): CYLSearchBarHandle {
  return {
    setActive: (active: boolean) => {
      const view = native();
      if (view) commands.setActive(view, active);
    },
    restartItemAnimation: (index: number) => {
      const view = native();
      if (view) commands.restartItemAnimation(view, index);
    },
    goBack: () => {
      const view = native();
      if (view) commands.goBack(view);
    },
  };
}

/**
 * What a `CYLSearchListView` ref offers.
 */
export type CYLSearchListHandle = {
  /**
   * Starts or ends the search from code (`setActive(_:animated:)`).
   */
  setActive: (active: boolean, animated?: boolean) => void;
  /**
   * Removes every query of the history (the launch view's clear button).
   */
  clearHistory: () => void;
};

/**
 * The props of the list with a search bar: the native props, with `ref`, and the names of the first QMUI port, which
 * forward to the iOS names.
 */
export type SearchListProps = NativeListProps & {
  ref?: Ref<CYLSearchListHandle>;
  /**
   * @deprecated Use `noResultsText`.
   */
  emptyViewText?: string;
  /**
   * @deprecated Use `scrimColor`.
   */
  dimmingColor?: string;
  /**
   * @deprecated Use `suggestions`.
   */
  launchSuggestions?: ReadonlyArray<string>;
  /**
   * @deprecated Use `suggestionCachePolicy`.
   */
  historyPolicy?: string;
  /**
   * @deprecated Use `suggestionCacheName`.
   */
  historyName?: string;
  /**
   * The presentation events under the names of `CYLSearchViewDelegate` (`searchViewWillShow`, `searchViewDidShow`,
   * `searchViewWillClose`, `searchViewDidClose`); the same events as `onWillPresent`, `onDidPresent`, `onWillDismiss` and
   * `onDidDismiss` (the names of the core's presentation state), either spelling works.
   */
  onWillShow?: NativeListProps['onWillPresent'];
  onDidShow?: NativeListProps['onDidPresent'];
  onWillClose?: NativeListProps['onWillDismiss'];
  onDidClose?: NativeListProps['onDidDismiss'];
};

/**
 * The list of CYLSearchViewController whose first item is the search bar (iOS: a table under a `CYLSearchBarView` that opens
 * the core's `CYLSearchView`; Android: `CYLSearchListView`) with its search: the `rows`, the `results` of the text (answer `onUpdateResults`) with the match
 * highlighted (`highlightsResultMatches`), the launch area (the core's suggestion area: `suggestions`, the history, tags that
 * submit), `scrimColor`, `noResultsText`, the presentation events, `setActive`, the history and its change event, swipe to
 * dismiss. iOS: `CYLSearchView` over a table of the rows; Android: `CYLSearchListView` and `CYLSearchView`.
 */
export function CYLSearchListView({
  ref,
  emptyViewText,
  dimmingColor,
  launchSuggestions,
  historyPolicy,
  historyName,
  onWillShow,
  onDidShow,
  onWillClose,
  onDidClose,
  ...props
}: SearchListProps) {
  const scheme = useColorScheme();
  const native = useRef<ElementRef<typeof CylsearchListViewNative>>(null);
  useImperativeHandle(ref, () => ({
    setActive: (active: boolean, animated = true) => {
      if (native.current)
        ListCommands.setActive(native.current, active, animated);
    },
    clearHistory: () => {
      if (native.current) ListCommands.clearHistory(native.current);
    },
  }));
  return (
    <CylsearchListViewNative
      ref={native}
      colorScheme={scheme === 'dark' ? 'dark' : 'light'}
      {...props}
      {...cylListForwards({
        ...props,
        emptyViewText,
        dimmingColor,
        launchSuggestions,
        historyPolicy,
        historyName,
        onWillShow,
        onDidShow,
        onWillClose,
        onDidClose,
      })}
    />
  );
}
