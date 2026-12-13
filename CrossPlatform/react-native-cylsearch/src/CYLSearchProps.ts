/**
 * One field (`single`, the default) or several searches side by side (`multiple`): iOS and Android `CYLSearchBarMode`.
 */
export type CYLSearchBarMode = 'single' | 'multiple';

/**
 * How an item draws its title or badge text in one state: a color ("#RRGGBB" or "#AARRGGBB"), a size and a weight
 * from 100 to 900. A value left out keeps the item's own.
 */
export type CYLSearchBarItemTextAttributes = {
  color?: string;
  fontSize?: number;
  weight?: number;
};

/**
 * The attributes per state (iOS `UIControlState`).
 */
export type CYLSearchBarItemTextAttributesByState = {
  normal?: CYLSearchBarItemTextAttributes;
  selected?: CYLSearchBarItemTextAttributes;
  disabled?: CYLSearchBarItemTextAttributes;
};

/**
 * An animated icon: its frames, each named as `image` is, shown over `duration` seconds, again and again.
 */
export type CYLSearchBarAnimatedImage = {
  images: string[];
  duration: number;
};

/**
 * One element after the text of a search bar (iOS and Android `CYLSearchBarItem`, like the FlatDesign tab bar's
 * items). The field stays; the bar only appends items.
 */
export type CYLSearchBarItem = {
  /**
   * "icon" (36-point touch area), "divider" (skipped by screen readers) or "text" (a "Search" button).
   */
  style: 'icon' | 'divider' | 'text';
  /**
   * The text of a text item, and the screen reader label of an icon item.
   */
  title?: string;
  /**
   * `camera`, `mic`, `search` or `back` (drawn by the core), else an app image (iOS asset or SF Symbol, Android drawable).
   */
  image?: string;
  /**
   * A test identifier of the item view.
   */
  accessibilityIdentifier?: string;
  /**
   * False dims the item and ignores taps.
   */
  isEnabled?: boolean;
  /**
   * Each tap toggles the selected state on the native side.
   */
  isSelectable?: boolean;
  /**
   * The selected state.
   */
  isSelected?: boolean;
  /**
   * The badge text; "" draws a dot.
   */
  badgeValue?: string;
  /**
   * The animated file of the item: Lottie `.json`, `.pag`, `.riv`, `.svga` or `.gif`, with `#` options.
   */
  animationURL?: string;
  /**
   * Whether `animationURL` plays again after each pass; false plays once on each tap.
   */
  animationLoops?: boolean;
  /**
   * The playback speed of `animationURL`; 1 is the file's own.
   */
  animationSpeed?: number;
  // The look of the item; leave a value out to keep the core's own. The Android core reads these; the iOS core does not yet.
  /**
   * The icon while the item is selected, named as `image` is (iOS `selectedImage`).
   */
  selectedImage?: string;
  /**
   * What a screen reader reads; null reads `title` (iOS `itemAccessibilityLabel`).
   */
  itemAccessibilityLabel?: string;
  /**
   * The icon and title color (iOS `tintColor`). "#RRGGBB" or "#AARRGGBB".
   */
  tintColor?: string;
  /**
   * The background of the item (iOS `backgroundColor`). "#RRGGBB" or "#AARRGGBB".
   */
  backgroundColor?: string;
  /**
   * The background while selected (iOS `selectedBackgroundColor`). "#RRGGBB" or "#AARRGGBB".
   */
  selectedBackgroundColor?: string;
  /**
   * The color of the outline of the item (iOS `borderColor`). "#RRGGBB" or "#AARRGGBB".
   */
  borderColor?: string;
  /**
   * The badge background (iOS `badgeColor`). "#RRGGBB" or "#AARRGGBB".
   */
  badgeColor?: string;
  /**
   * The corner radius; null follows the item (iOS `cornerRadius` and `automaticCornerRadius`).
   */
  cornerRadius?: number;
  /**
   * The width of the outline (iOS `borderWidth`).
   */
  borderWidth?: number;
  /**
   * The height of the item (iOS `itemHeight`).
   */
  itemHeight?: number;
  /**
   * The smallest badge size (iOS `badgeSize`).
   */
  badgeSize?: number;
  /**
   * The icon size (iOS `imageSize`).
   */
  imageSize?: { width: number; height: number };
  /**
   * The space around the icon and title (iOS `contentInsets`).
   */
  contentInsets?: CYLEdgeInsets;
  /**
   * The space around the badge text (iOS `badgeContentInsets`).
   */
  badgeContentInsets?: CYLEdgeInsets;
  /**
   * Moves the icon without resizing the item (iOS `imagePositionAdjustment`).
   */
  imagePositionAdjustment?: { x: number; y: number };
  /**
   * Moves the title without resizing the item (iOS `titlePositionAdjustment`).
   */
  titlePositionAdjustment?: { x: number; y: number };
  /**
   * Moves the badge from its corner (iOS `badgePositionAdjustment`).
   */
  badgePositionAdjustment?: { x: number; y: number };
  /**
   * An animated icon drawn instead of `image` (iOS `animatedImage`).
   */
  animatedImage?: CYLSearchBarAnimatedImage;
  /**
   * The title attributes per state (iOS `setTitleTextAttributes(_:for:)` and `titleTextAttributes(for:)`).
   */
  titleTextAttributes?: CYLSearchBarItemTextAttributesByState;
  /**
   * The badge text attributes per state (iOS `setBadgeTextAttributes(_:for:)` and `badgeTextAttributes(for:)`).
   */
  badgeTextAttributes?: CYLSearchBarItemTextAttributesByState;
  /**
   * Called on each tap with the selected state after the tap.
   */
  onPress?: (selected: boolean) => void;
};

/**
 * The items as the JSON the native bar reads (`CYLSearchBarItem itemWithDictionary:` / `fromMap`), without handlers.
 */
export function cylSearchBarItemsJSON(
  items: readonly CYLSearchBarItem[]
): string {
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  return JSON.stringify(items.map(({ onPress, ...values }) => wired(values)));
}

// An item as the core's map has it: insets as [left, top, right, bottom], a size as [width, height], an offset as [x, y].
function wired(item: Omit<CYLSearchBarItem, 'onPress'>) {
  const sides = (insets?: CYLEdgeInsets) =>
    insets && [
      insets.left ?? 0,
      insets.top ?? 0,
      insets.right ?? 0,
      insets.bottom ?? 0,
    ];
  const point = (offset?: { x: number; y: number }) =>
    offset && [offset.x, offset.y];
  return {
    ...item,
    imageSize: item.imageSize && [item.imageSize.width, item.imageSize.height],
    contentInsets: sides(item.contentInsets),
    badgeContentInsets: sides(item.badgeContentInsets),
    imagePositionAdjustment: point(item.imagePositionAdjustment),
    titlePositionAdjustment: point(item.titlePositionAdjustment),
    badgePositionAdjustment: point(item.badgePositionAdjustment),
  };
}

/**
 * The tapped item for a native `onItemSelect` event, after calling its own `onPress`; undefined for an unknown index.
 */
export function cylSearchBarSelectedItem(
  items: readonly CYLSearchBarItem[],
  index: number,
  selected: boolean
): CYLSearchBarItem | undefined {
  const item = items[index];
  item?.onPress?.(selected);
  return item;
}

/**
 * Whether the search page lists results: the explicit `showsResults`, else whether `results` is given.
 */
export function cylSearchViewShowsResults(
  showsResults: boolean | undefined,
  results: ReadonlyArray<string> | undefined
): boolean {
  return showsResults ?? results !== undefined;
}

/**
 * The suggestion style `CYLSearchView` sends to the core: `"tags"` (folded, the fold control as the last tag) unless
 * the app asks for `"list"`, as the core's default.
 */
export function cylSearchViewSuggestionStyle(
  style: string | undefined
): string {
  return style ?? 'tags';
}

/**
 * Margins in points (iOS) or dp (Android): `UIEdgeInsets` order.
 */
export type CYLEdgeInsets = {
  top?: number;
  left?: number;
  bottom?: number;
  right?: number;
};

/**
 * The margins as the native [top, left, bottom, right] array; undefined sends none.
 */
export function cylInsetsArray(insets: CYLEdgeInsets | undefined): number[] {
  return insets
    ? [insets.top ?? 0, insets.left ?? 0, insets.bottom ?? 0, insets.right ?? 0]
    : [];
}

/**
 * The props of the bar that cross to the native view as one JSON value (`optionsJSON`), under their iOS names.
 */
export const CYL_SEARCH_BAR_OPTION_KEYS = [
  'isEditable',
  'cursorColor',
  'fieldBorderColor',
  'fieldHeight',
  'contentInsets',
  'fieldBorderWidth',
  'searchIconTintColor',
  'itemTintColor',
  'fieldBackgroundImage',
  'cancelButtonEndsEditing',
  'clearsTextOnCancel',
  'clearsTextOnEndEditing',
  'navigationIcon',
  'navigationImage',
  'navigationAccessibilityLabel',
  'navigationBackgroundColor',
  'navigationShadowOpacity',
  'showsVoiceButton',
  'voiceImage',
  'showsSubmitButton',
  'submitImage',
  'clearImage',
  'keyboardType',
  'returnKeyType',
  'autocapitalizationType',
  'autocorrectionType',
  'isSecureTextEntry',
  'maximumTextLength',
  'isIconified',
  'iconifiedByDefault',
  'expansionAnimation',
  'iconPosition',
  'animationDuration',
  'searchIndicatorColor',
  'unselectedSearchAlpha',
  'searchFieldWidth',
  'newSearchImage',
  'removeSearchImage',
  'dismissesKeyboardOnOutsideTouch',
  'showsCancelButtonWhenEditing',
  'alwaysEnablesCancelButton',
  'scopeButtonTitles',
  'leadingViewMargins',
  'trailingAccessoryViewsMargins',
] as const;

/** The options sent as [top, left, bottom, right]. */
const CYL_SEARCH_BAR_INSET_OPTIONS: ReadonlySet<string> = new Set([
  'contentInsets',
  'leadingViewMargins',
  'trailingAccessoryViewsMargins',
]);

/**
 * Takes the `CYL_SEARCH_BAR_OPTION_KEYS` out of `props`: those that are set become `optionsJSON` ("" for none, which
 * keeps what the native core has); `contentInsets` and the accessory margins are sent as [top, left, bottom, right].
 * `rest` is every other prop.
 */
export function cylSearchBarOptions<T extends object>(
  props: T
): {
  optionsJSON: string;
  rest: Omit<T, (typeof CYL_SEARCH_BAR_OPTION_KEYS)[number]>;
} {
  const rest: Record<string, unknown> = { ...props } as Record<string, unknown>;
  const options: Record<string, unknown> = {};
  for (const key of CYL_SEARCH_BAR_OPTION_KEYS) {
    const value = rest[key];
    delete rest[key];
    if (value === undefined || value === null) continue;
    options[key] = CYL_SEARCH_BAR_INSET_OPTIONS.has(key)
      ? cylInsetsArray(value as CYLEdgeInsets)
      : value;
  }
  return {
    optionsJSON: Object.keys(options).length ? JSON.stringify(options) : '',
    rest: rest as Omit<T, (typeof CYL_SEARCH_BAR_OPTION_KEYS)[number]>,
  };
}

/**
 * A view beside the field (`leadingAccessoryView` / `trailingAccessoryView`): a rounded square with a stroke, drawn by the core's
 * wrapper (QDSearchBarViewController's 30 x 30 accessory).
 */
export type CYLSearchBarAccessory = {
  kind: 'square';
  /** Width and height; 30 by default. */
  size?: number;
  /** "#RRGGBB" or "#AARRGGBB". */
  color?: string;
  /** The screen reader label. */
  label?: string;
};

/**
 * The accessory as the JSON the native bar reads; "" for none.
 */
export function cylAccessoryJSON(
  accessory: CYLSearchBarAccessory | undefined
): string {
  return accessory ? JSON.stringify({ size: 30, ...accessory }) : '';
}

/**
 * `CYLSearchBarAppearance`: the values that are set replace the default style's (colors "#RRGGBB" or "#AARRGGBB").
 */
export type CYLSearchBarAppearance = {
  textColor?: string;
  placeholderColor?: string;
  tintColor?: string;
  fieldBackgroundColor?: string;
  cancelTitle?: string;
  /** Negative makes a capsule. */
  fieldCornerRadius?: number;
  fontSize?: number;
  /**
   * The font of the text and of the placeholder (iOS `font`). The members from here on are Android only so far.
   */
  font?: CYLFont;
  /**
   * The border of the field (iOS `textFieldBorderColor`). "#RRGGBB" or "#AARRGGBB", as the other colors.
   */
  fieldBorderColor?: string;
  /**
   * The color behind the whole bar (iOS `barBackgroundColor`).
   */
  barBackgroundColor?: string;
  /**
   * The color of the line under the bar (iOS `barBorderColor`).
   */
  barBorderColor?: string;
  /**
   * False draws the window background behind a bar that has no background of its own (iOS `hidesBarBackground`).
   */
  hidesBarBackground?: boolean;
  /**
   * The magnifier: a URL, a file URI or a resource name (iOS `searchIconImage`), as the next three images.
   */
  searchIconImage?: string;
  /**
   * The clear button (iOS `clearIconImage`).
   */
  clearIconImage?: string;
  /**
   * The background of the field (iOS `textFieldBackgroundImage`); it wins over `fieldBackgroundColor`.
   */
  textFieldBackgroundImage?: string;
  /**
   * The background of the whole bar (iOS `barBackgroundImage`); it wins over the color and the border.
   */
  barBackgroundImage?: string;
};

let defaultSearchBarAppearance: CYLSearchBarAppearance = {};

/**
 * Sets the app-wide style of the bars with `usesDefaultAppearance` (a change to iOS `CYLSearchBarAppearance.default`).
 * A bar takes the value there is when it is created; what is left out keeps the core's own default.
 */
export function setCylDefaultSearchBarAppearance(
  appearance: CYLSearchBarAppearance
): void {
  defaultSearchBarAppearance = { ...appearance };
}

/**
 * A copy of the style `setCylDefaultSearchBarAppearance` set.
 */
export function cylDefaultSearchBarAppearance(): CYLSearchBarAppearance {
  return { ...defaultSearchBarAppearance };
}

/**
 * The style a bar sends: its own, over `defaults` when it uses the default appearance.
 */
export function cylSearchBarAppearance(
  usesDefault: boolean | undefined,
  defaults: CYLSearchBarAppearance,
  own: CYLSearchBarAppearance | undefined
): CYLSearchBarAppearance | undefined {
  return usesDefault ? { ...defaults, ...own } : own;
}

/**
 * Whether `items` holds an item of the style (iOS `hasItem(of:)`).
 */
export function cylSearchBarHasItem(
  items: readonly CYLSearchBarItem[],
  style: CYLSearchBarItem['style']
): boolean {
  return items.some((item) => item.style === style);
}

/**
 * The look of the default search button (iOS `searchButtonItem`): the look values of an item, its badge and its
 * identifier. Android only so far.
 */
export type CYLSearchButtonLook = Omit<
  CYLSearchBarItem,
  | 'style'
  | 'title'
  | 'image'
  | 'isEnabled'
  | 'isSelectable'
  | 'isSelected'
  | 'animationURL'
  | 'animationLoops'
  | 'animationSpeed'
  | 'onPress'
>;

/**
 * The search button's look as the core's map has it; "" for none.
 */
export function cylSearchButtonLookJSON(
  look: CYLSearchButtonLook | undefined
): string {
  return look ? JSON.stringify(wired({ style: 'icon', ...look })) : '';
}

/**
 * What a search bar shows now, as its native view reports it to `getState()`.
 */
export type CYLSearchBarState = {
  /** The index in `items` of the first selected item, -1 when none is (iOS `selectedIndex`). */
  selectedIndex: number;
  /** "multiple" mode: the selected search, -1 when none is (iOS `selectedSearchIndex`). */
  selectedSearchIndex: number;
  /** "multiple" mode: whether a new search is being typed (iOS `isEditingNewSearch`). */
  isEditingNewSearch: boolean;
  /** Whether the back button before the field is shown (iOS `isBackButtonShown`). */
  isBackButtonShown: boolean;
  /** 1 while that button is in, 0 while it is out (iOS `backButtonProgress`). */
  backButtonProgress: number;
  /** Whether the native bar is the title of a native navigation bar (iOS `isEmbeddedInNavigationBar`). */
  isEmbeddedInNavigationBar: boolean;
};

/**
 * The answer to `onShouldSubmitText`: calls `approve` unless `shouldSubmitText` says no.
 */
export async function cylSearchBarAnswerSubmit(
  shouldSubmitText: ((text: string) => boolean | Promise<boolean>) | undefined,
  text: string,
  approve: (text: string) => void
): Promise<void> {
  if ((await shouldSubmitText?.(text)) ?? true) approve(text);
}

/**
 * The open `getState()` questions of one bar: each has a number the native view sends back with its answer.
 */
export function cylSearchBarStateRequests<T = CYLSearchBarState>() {
  let last = 0;
  const open = new Map<number, (state: T | null) => void>();
  return {
    ask(send: (requestId: number) => void) {
      return new Promise<T | null>((resolve) => {
        last += 1;
        open.set(last, resolve);
        send(last);
      });
    },
    answer(requestId: number, state: T | null) {
      open.get(requestId)?.(state);
      open.delete(requestId);
    },
    close() {
      open.forEach((resolve) => resolve(null));
      open.clear();
    },
  };
}

/**
 * How a long suggestion is cut (iOS `NSLineBreakMode`, Android `CYLLineBreakMode`).
 */
export type CYLLineBreakMode =
  | 'wordWrapping'
  | 'charWrapping'
  | 'clipping'
  | 'truncatingHead'
  | 'truncatingTail'
  | 'truncatingMiddle';

/**
 * The optional settings of the search page, under their iOS names. A value left out keeps the native view's own. The
 * Android view applies them; the iOS view does not yet. Colors are "#RRGGBB" or "#AARRGGBB".
 */
export type CYLSearchViewSettings = {
  /**
   * What the header above the results says for a query (iOS `resultsHeaderTitleProvider`); null shows no header. It is
   * asked in JavaScript as the query changes.
   */
  resultsHeaderTitleProvider?: (query: string) => string | null | undefined;
  /**
   * The color of the results header text.
   */
  resultsHeaderTextColor?: string;
  /**
   * The color of the divider under the bar; "#00000000" hides it.
   */
  dividerColor?: string;
  /**
   * Whether a suggestion matches the query (iOS `suggestionFilter`), in place of the native "contains" test. It runs in
   * JavaScript over `suggestions` and the submitted queries as the query changes. An empty query lists as without it.
   */
  suggestionFilter?: (suggestion: string, query: string) => boolean;
  /**
   * The icon before each suggestion: an image location; "" shows none.
   */
  suggestionImage?: string;
  /**
   * The tint of that icon.
   */
  suggestionImageTintColor?: string;
  /**
   * The background of the suggestion rows.
   */
  suggestionBackgroundColor?: string;
  /**
   * The color of the suggestion text.
   */
  suggestionTextColor?: string;
  /**
   * How a long suggestion is cut.
   */
  suggestionLineBreakMode?: CYLLineBreakMode;
  /**
   * A text button under the cached queries that clears them.
   */
  suggestionCacheFooterTitle?: string;
  /**
   * Whether a placeholder shows while the query is empty and nothing is cached.
   */
  showsEmptySuggestionsPlaceholder?: boolean;
  /**
   * The CYLTableViewPlaceHolder scenario of that placeholder, such as "noContent".
   */
  emptySuggestionsScenario?: string;
  /**
   * The length of the open and close animations in seconds.
   */
  animationDuration?: number;
  /**
   * Closes the search after a submitted query. In this package the page stays open by default.
   */
  closesOnSubmit?: boolean;
  /**
   * The page background.
   */
  backgroundColor?: string;
  /**
   * Makes the built-in launch view the launch view: the history, else `suggestions`, as folded tags.
   */
  showsSuggestionsLaunchView?: boolean;
  /**
   * Lists `results` even while the query is empty.
   */
  alwaysShowsSearchResultsController?: boolean;
  /**
   * Shows the voice button in the search bar; see `onVoiceButtonTap`.
   */
  showsVoiceButton?: boolean;
  /**
   * Clears the query when the search closes and reports the empty text to `onTextChange` (iOS `clearsQueryOnClose`, as
   * `UISearchController` does on Cancel). The cores' default is false.
   */
  clearsQueryOnClose?: boolean;
  /**
   * Hides the navigation bar (Android: the action bar) of the screen under the page while the search is open (iOS
   * `hidesNavigationBarDuringPresentation`). Left out, each core keeps its own default (iOS false, Android true).
   */
  hidesNavigationBarDuringPresentation?: boolean;
  /**
   * Makes the built-in launch view one tag list with two sections (Android `showsHistoryAndSuggestionsLaunchView`): the
   * submitted queries, newest first, with the clear button, then `suggestions` under `suggestionsSectionTitle`. A section
   * with nothing to list is left out. It wins over `showsSuggestionsLaunchView` when both are set. The core's default is
   * false.
   */
  showsHistoryAndSuggestionsLaunchView?: boolean;
  /**
   * The title of the suggestions section of that launch view (Android `suggestionsSectionTitle`); left out, it is the
   * localized "Popular searches".
   */
  suggestionsSectionTitle?: string;
  /**
   * Whether a launch view also shows while the field has text, until the person changes that text (Android
   * `showsLaunchViewUntilTextChanges`): the page can open with `query` in the field, selected with `selectsAllOnFocus`,
   * over the launch view. The core's default is false.
   */
  showsLaunchViewUntilTextChanges?: boolean;
  /**
   * The URL field preset on the page's search bar (Android `searchBarView.applyURLFieldInput()`): the URL keyboard, no
   * capitalization, no correction, Go as the return key, `selectsAllOnFocus`, Cancel while editing and `isURLField`. It
   * is applied before `selectsAllOnFocus` and `isURLField`, which win over it; false or left out gives the bar back the
   * input settings it had before.
   */
  urlFieldInput?: boolean;
  /**
   * Whether the whole text of the page's search bar is selected when the field gets the focus (Android
   * `searchBarView.selectsAllOnFocus`). Left out, it is what `urlFieldInput` sets, else the core's default, false.
   */
  selectsAllOnFocus?: boolean;
  /**
   * Whether the field of the page's search bar holds an address (Android `searchBarView.isURLField`): a submitted text is
   * recorded in the history as the completed address (`CYLSearchURLCompletion.completedURL`), while `onSubmit` still gets
   * the text as typed. Left out, it is what `urlFieldInput` sets, else the core's default, false.
   */
  isURLField?: boolean;
};

/**
 * The settings as the JSON the Android core reads (`CYLSearchViewSettings`), "" when none is set. The filter and the
 * header answer for `query`; the filter sees the submitted queries (`history`) and `suggestions`.
 */
export function cylSearchViewSettingsJSON(
  settings: CYLSearchViewSettings,
  query: string,
  suggestions: ReadonlyArray<string>,
  history: ReadonlyArray<string>
): string {
  const { resultsHeaderTitleProvider, suggestionFilter, ...values } = settings;
  const sent: Record<string, unknown> = { ...values };
  const header = resultsHeaderTitleProvider?.(query);
  if (header != null) {
    sent.resultsHeaderTitle = header;
    sent.resultsHeaderQuery = query;
  }
  if (suggestionFilter) {
    sent.suggestionFilter = true;
    sent.suggestionMatches = [...new Set([...history, ...suggestions])].filter(
      (item) => suggestionFilter(item, query)
    );
  }
  const json = JSON.stringify(sent);
  return json === '{}' ? '' : json;
}

/**
 * The names of `CYLSearchViewSettings`, which the component takes out of its props.
 */
export const CYL_SEARCH_VIEW_SETTING_KEYS = [
  'resultsHeaderTitleProvider',
  'resultsHeaderTextColor',
  'dividerColor',
  'suggestionFilter',
  'suggestionImage',
  'suggestionImageTintColor',
  'suggestionBackgroundColor',
  'suggestionTextColor',
  'suggestionLineBreakMode',
  'suggestionCacheFooterTitle',
  'showsEmptySuggestionsPlaceholder',
  'emptySuggestionsScenario',
  'animationDuration',
  'closesOnSubmit',
  'backgroundColor',
  'showsSuggestionsLaunchView',
  'alwaysShowsSearchResultsController',
  'showsVoiceButton',
  'clearsQueryOnClose',
  'hidesNavigationBarDuringPresentation',
  'showsHistoryAndSuggestionsLaunchView',
  'suggestionsSectionTitle',
  'showsLaunchViewUntilTextChanges',
  'urlFieldInput',
  'selectsAllOnFocus',
  'isURLField',
] as const satisfies ReadonlyArray<keyof CYLSearchViewSettings>;

/**
 * Splits the settings off the other props of the search page.
 */
export function cylSearchViewSplit<T extends CYLSearchViewSettings>(props: T) {
  const settings: Record<string, unknown> = {};
  const rest: Record<string, unknown> = { ...props };
  for (const key of CYL_SEARCH_VIEW_SETTING_KEYS) {
    if (rest[key] !== undefined) settings[key] = rest[key];
    delete rest[key];
  }
  return {
    settings: settings as CYLSearchViewSettings,
    rest: rest as Omit<T, keyof CYLSearchViewSettings>,
  };
}

/**
 * What the native search page shows now (`getState()`).
 */
export type CYLSearchViewState = {
  /**
   * The submitted queries of the page's cache, newest first (`historyStore.cachedQueries()`).
   */
  history: string[];
  /**
   * Whether the search is open.
   */
  isActive: boolean;
  /**
   * The same state under its other iOS name.
   */
  searchOpen: boolean;
  /**
   * Whether the results refresh.
   */
  isRefreshing: boolean;
  /**
   * Whether the placeholder of `showEmptyView` is on screen.
   */
  isEmptyViewShowing: boolean;
  /**
   * The bottom edge of the search field in the native view, in dp.
   */
  searchBarMaxY: number;
  /**
   * The suggestions that match the current query.
   */
  filteredSuggestions: string[];
  /**
   * False while nothing is listed under the bar.
   */
  listsContent: boolean;
};

/**
 * The values of `showEmptyView`: a placeholder `scenario`, else a text, a detail text and a button.
 */
export type CYLSearchEmptyView = {
  text?: string;
  detailText?: string;
  buttonTitle?: string;
  buttonAction?: () => void;
  scenario?: string;
};

/**
 * The font of Cancel's title (`cancelButtonFont`): a size in points / sp and a weight.
 */
export type CYLFont = {
  size?: number;
  weight?: 'regular' | 'medium' | 'semibold' | 'bold';
};

/**
 * The font as the JSON the native bar reads; "" for none.
 */
export function cylFontJSON(font: CYLFont | undefined): string {
  return font ? JSON.stringify(font) : '';
}

/**
 * The views after the text as the JSON array the native bar reads; "" for none.
 */
export function cylAccessoriesJSON(
  accessories: readonly CYLSearchBarAccessory[] | undefined
): string {
  return accessories && accessories.length > 0
    ? JSON.stringify(
        accessories.map((accessory) => ({ size: 30, ...accessory }))
      )
    : '';
}

/**
 * The appearance as the JSON the native bar reads; "" for none.
 */
export function cylAppearanceJSON(
  appearance: CYLSearchBarAppearance | undefined
): string {
  return appearance ? JSON.stringify(appearance) : '';
}

/**
 * The text split around the first match of `query`, case and diacritic insensitive like the core's
 * `highlightsResultMatches` (`range(of:options: [.caseInsensitive, .diacriticInsensitive])`): `match` is the text of the result
 * as written, not the query. No match, or an empty query, leaves the whole text in `before`.
 */
export function cylSplitMatch(
  text: string,
  query: string
): { before: string; match: string; after: string } {
  const fold = (value: string) =>
    value.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
  // The folded text and, for each of its characters, where it starts in the original (a letter with an accent folds to
  // one character, a ligature or a capital sharp s to more).
  let folded = '';
  const starts: number[] = [];
  const ends: number[] = [];
  let offset = 0;
  for (const character of text) {
    const part = fold(character);
    for (let k = 0; k < part.length; k++) {
      starts.push(offset);
      ends.push(offset + character.length);
    }
    folded += part;
    offset += character.length;
  }
  const needle = fold(query);
  const start = needle.length > 0 ? folded.indexOf(needle) : -1;
  if (start < 0) return { before: text, match: '', after: '' };
  const from = starts[start] ?? 0;
  const to = ends[start + needle.length - 1] ?? text.length;
  return {
    before: text.slice(0, from),
    match: text.slice(from, to),
    after: text.slice(to),
  };
}

/**
 * The results of a text for a list that stands for `resultsQuery`: results of another text are not shown (a late answer never
 * fills the list of a newer text), as the native list does.
 */
export function cylResultsForQuery<T>(
  query: string,
  resultsQuery: string,
  results: readonly T[]
): readonly T[] {
  return query === resultsQuery ? results : [];
}

/**
 * The native values of a bar's accessory, font and appearance props: the iOS names (`leadingView`,
 * `trailingAccessoryViews`, `showsLeadingView`, `showsTrailingAccessoryViews`, `appearanceStyle`) win over the names of
 * the first QMUI port (`leadingAccessory`, `trailingAccessory`, `showsLeadingAccessory`, `showsTrailingAccessory`,
 * `appearance`), which still work.
 */
export function cylBarForwards(props: {
  leadingView?: CYLSearchBarAccessory;
  trailingAccessoryViews?: CYLSearchBarAccessory[];
  showsLeadingView?: boolean;
  showsTrailingAccessoryViews?: boolean;
  appearanceStyle?: CYLSearchBarAppearance;
  cancelButtonFont?: CYLFont;
  leadingAccessory?: CYLSearchBarAccessory;
  trailingAccessory?: CYLSearchBarAccessory;
  showsLeadingAccessory?: boolean;
  showsTrailingAccessory?: boolean;
  appearance?: CYLSearchBarAppearance;
}) {
  return {
    leadingViewJSON: cylAccessoryJSON(
      props.leadingView ?? props.leadingAccessory
    ),
    trailingAccessoryViewsJSON: cylAccessoriesJSON(
      props.trailingAccessoryViews ??
        (props.trailingAccessory ? [props.trailingAccessory] : undefined)
    ),
    showsLeadingView: props.showsLeadingView ?? props.showsLeadingAccessory,
    showsTrailingAccessoryViews:
      props.showsTrailingAccessoryViews ?? props.showsTrailingAccessory,
    appearanceStyleJSON: cylAppearanceJSON(
      props.appearanceStyle ?? props.appearance
    ),
    cancelButtonFontJSON: cylFontJSON(props.cancelButtonFont),
  };
}

/**
 * The native values of a list's props that were renamed for the iOS names: `noResultsText` (was `emptyViewText`),
 * `scrimColor` (`dimmingColor`), `suggestions` (`launchSuggestions`), `suggestionCachePolicy` (`historyPolicy`) and
 * `suggestionCacheName` (`historyName`); the old names still work. The presentation events answer to the names of
 * `CYLSearchViewDelegate` too: `onWillShow` for `onWillPresent`, `onDidShow`, `onWillClose` for `onWillDismiss`, `onDidClose`.
 */
export function cylListForwards<Handler>(props: {
  noResultsText?: string;
  scrimColor?: string;
  suggestions?: ReadonlyArray<string>;
  suggestionCachePolicy?: string;
  suggestionCacheName?: string;
  emptyViewText?: string;
  dimmingColor?: string;
  launchSuggestions?: ReadonlyArray<string>;
  historyPolicy?: string;
  historyName?: string;
  onWillPresent?: Handler;
  onDidPresent?: Handler;
  onWillDismiss?: Handler;
  onDidDismiss?: Handler;
  onWillShow?: Handler;
  onDidShow?: Handler;
  onWillClose?: Handler;
  onDidClose?: Handler;
}) {
  return {
    onWillPresent: props.onWillPresent ?? props.onWillShow,
    onDidPresent: props.onDidPresent ?? props.onDidShow,
    onWillDismiss: props.onWillDismiss ?? props.onWillClose,
    onDidDismiss: props.onDidDismiss ?? props.onDidClose,
    noResultsText: props.noResultsText ?? props.emptyViewText,
    scrimColor: props.scrimColor ?? props.dimmingColor,
    suggestions: props.suggestions ?? props.launchSuggestions,
    suggestionCachePolicy: props.suggestionCachePolicy ?? props.historyPolicy,
    suggestionCacheName: props.suggestionCacheName ?? props.historyName,
  };
}

/** `titleMaxLines` of a tag list: one line, the default; a title too wide for its tag is truncated. */
export const CYL_TAG_TITLE_SINGLE_LINE = 1;

/** `titleMaxLines` of a tag list: no limit, a title wraps onto as many lines as it needs. */
export const CYL_TAG_TITLE_UNLIMITED = 0;

/**
 * The `tagSubtitles` of a tag list for `count` tags: one entry per tag, "" where a tag has no subtitle, so a list shorter
 * or longer than the tags never misaligns the callouts.
 */
export function cylTagSubtitles(
  count: number,
  subtitles?: ReadonlyArray<string | undefined>
): string[] {
  return Array.from(
    { length: Math.max(0, count) },
    (_, index) => subtitles?.[index] ?? ''
  );
}
