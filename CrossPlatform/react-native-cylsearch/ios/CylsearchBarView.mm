#import "CylsearchBarView.h"
#import "CYLRNSearchSupport.h"

#import <react/renderer/components/CylsearchViewSpec/ComponentDescriptors.h>
#import <react/renderer/components/CylsearchViewSpec/EventEmitters.h>
#import <react/renderer/components/CylsearchViewSpec/Props.h>
#import <react/renderer/components/CylsearchViewSpec/RCTComponentViewHelpers.h>
#import <objc/message.h>

using namespace facebook::react;

@interface CylsearchBarView () <CYLSearchBarViewDelegate, RCTCylsearchBarViewViewProtocol>
@end

/*!
 * CYLSearchBarView filling the component; with `editingBar`, the core's editing bar
 * (CYLSearchBarView `editingBarWithPlaceholder:actionTitle:`), whose submit is sent as `onEditingSubmit`.
 */
@implementation CylsearchBarView {
  CYLSearchBarView *_bar;
  // Undoes the URL field preset while `urlFieldInput` is on.
  dispatch_block_t _restoreURLFieldInput;
  CYLSearchNavigationBar *_navigationBar;
  BOOL _navigationBarShowsBackButton;
  NSString *_itemsJSON;
  NSArray<NSString *> *_searches;
  BOOL _applyingSearches;
  NSString *_actionTitle;
  NSString *_textProp;
  // What was applied last, so a re-render keeps what the native bar changed itself (the show states animate from the second one).
  NSString *_appearanceKey;
  NSString *_leadingJSON;
  NSString *_trailingJSON;
  NSNumber *_shownCancel;
  NSNumber *_shownLeading;
  NSNumber *_shownTrailing;
  // Whether the `bottomSearchBarStyle` prop asks for the style, and whether the bar on screen has it (the optional
  // component is linked): such a bar owns its look, its close button and its missing search button.
  BOOL _bottomStyle;
  BOOL _ownsLook;
  BOOL _notEditable;
  // What the bottom style was created with: all it sets that an appearance changes. The placeholder is not kept: it is
  // the app's, set at every update.
  NSDictionary<NSString *, id> *_styleLook;
  // The `optionsJSON` and the image name of the navigation button applied last.
  NSString *_navigationOptions;
  NSString *_navigationImageName;
  BOOL _navigationImageFailed;
  BOOL _sentNavigationLabel;
  NSString *_loggedImageName;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<CylsearchBarViewComponentDescriptor>();
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const CylsearchBarViewProps>();
    _props = defaultProps;
    _bar = [[CYLSearchBarView alloc] initWithFrame:self.bounds];
    _bar.delegate = self;
    // This view places the bar itself (in its own navigation bar, or plain): the core must not move it again.
    _bar.embedsInNavigationBar = NO;
    [self forwardNavigationTap];
    self.contentView = _bar;
  }
  return self;
}

- (void)handleCommand:(const NSString *)commandName args:(const NSArray *)args
{
  RCTCylsearchBarViewHandleCommand(self, commandName, args);
}

/*!
 * The `setActive` command: the field takes the focus (the keyboard rises) or gives it up.
 */
- (void)setActive:(BOOL)active
{
  if (active) {
    [_bar showKeyboard];
  } else {
    [_bar hideKeyboard];
  }
}

/*!
 * The `restartItemAnimation` command: plays the animation of the item at `index` again from the start.
 */
- (void)restartItemAnimation:(NSInteger)index
{
  if (index >= 0 && index < (NSInteger)_bar.items.count) {
    [_bar.items[index] restartAnimation];
  }
}

/*!
 * The `setText` command: sets the text and, with `submit`, submits it.
 */
- (void)setText:(NSString *)text submit:(BOOL)submit
{
  [_bar setText:text submit:submit];
}

/*!
 * The `goBack` command (the hardware back key of Android): iOS has none, so it sends `onBackButtonTap` as the
 * navigation bar's back button does.
 */
- (void)goBack
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onBackButtonTap(CylsearchBarViewEventEmitter::OnBackButtonTap{.tapped = true});
  }
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &p = *std::static_pointer_cast<CylsearchBarViewProps const>(props);
  if ((BOOL)p.bottomSearchBarStyle != _bottomStyle) {
    // Fabric reuses views: start again from a new bar of the asked style. A bar on screen keeps what its field holds,
    // empty too.
    NSString *typed = self.window ? _bar.text : nil;
    NSString *applied = _textProp;
    _bottomStyle = p.bottomSearchBarStyle;
    _navigationBar.backHandler = nil;
    _navigationBar = nil;
    [self useEditingBar:NO placeholder:CYLRNString(p.placeholder) actionTitle:nil];
    if (self.window) {
      _bar.text = typed;
      // The `text` prop applied so far stays applied: only a change in this update goes over what was typed.
      _textProp = applied;
    }
  }
  if (_navigationBar && (!p.embedsInNavigationBar || _navigationBarShowsBackButton != (BOOL)p.showsBackButton)) {
    // A recycled view (Fabric reuses the Discover bar's view for another field) or new props: no navigation bar, or
    // the other back button. Start again from a plain bar, as at init; the lines below embed it again when asked.
    _navigationBar.backHandler = nil;
    _navigationBar = nil;
    [self useEditingBar:NO placeholder:nil actionTitle:nil];
  }
  if (p.embedsInNavigationBar && !_navigationBar) {
    // The page's search bar always sits in a navigation bar: the core's, with the bar as its title view, and the back
    // button of a second-level page when asked (a tap goes to JavaScript, which closes the page).
    _navigationBar = [CYLSearchNavigationBar navigationBarHoldingSearchBar:_bar showsBackButton:p.showsBackButton];
    _navigationBarShowsBackButton = p.showsBackButton;
    __weak __typeof(self) weakSelf = self;
    _navigationBar.backHandler = ^{
      __strong __typeof(weakSelf) strongSelf = weakSelf;
      if (strongSelf && strongSelf->_eventEmitter) {
        std::static_pointer_cast<CylsearchBarViewEventEmitter const>(strongSelf->_eventEmitter)
            ->onBackButtonTap(CylsearchBarViewEventEmitter::OnBackButtonTap{.tapped = true});
      }
    };
    self.contentView = _navigationBar;
  }
  NSString *actionTitle = CYLRNString(p.actionTitle);
  if ((BOOL)p.editingBar != _bar.isEditingBar) {
    [self useEditingBar:p.editingBar placeholder:CYLRNString(p.placeholder) actionTitle:actionTitle];
  } else if (_bar.isEditingBar && actionTitle.length > 0 && ![actionTitle isEqualToString:_actionTitle ?: @""]) {
    _bar.cancelButtonTitle = actionTitle;
  }
  _actionTitle = actionTitle;
  _bar.overrideUserInterfaceStyle = CYLRNInterfaceStyle(CYLRNString(p.colorScheme));
  NSString *text = CYLRNString(p.text);
  // Only a new value of the prop: any other prop's change must not put the old text back over what the person typed
  // (React Native on Android calls its text setter for a changed prop only).
  if (text.length > 0 && ![text isEqualToString:_textProp ?: @""] && ![text isEqualToString:_bar.text ?: @""]) {
    _bar.text = text;
  }
  // An editing bar given a new title (the host's answer to `onRenameRequest`) takes focus with the title selected, so
  // the rename is typed at once, as the iOS example's `beginRenaming` does.
  if (_bar.isEditingBar && text.length > 0 && ![text isEqualToString:_textProp ?: @""]) {
    CYLSearchBarView *bar = _bar;
    dispatch_async(dispatch_get_main_queue(), ^{
      [bar showKeyboard];
      [bar.textField selectAll:nil];
    });
  }
  _textProp = text;
  _bar.focusesOnAppear = p.focusesOnAppear;
  // React Native knows no navigation stack of its own: the host passes the depth (-1 reads the native stack).
  _bar.pageDepth = p.pageDepth;
  // A first-level bar: the tap sends onFirstLevelTap and the page pushes the second-level page.
  _bar.pushesOnTap = p.pushesOnTap;
  if (p.pushesOnTap) {
    __weak CylsearchBarView *weakFirstLevelSelf = self;
    _bar.onFirstLevelTap = ^(CYLSearchBarView *view) {
      CylsearchBarView *strongSelf = weakFirstLevelSelf;
      if (strongSelf && strongSelf->_eventEmitter) {
        std::static_pointer_cast<CylsearchBarViewEventEmitter const>(strongSelf->_eventEmitter)
            ->onFirstLevelTap(CylsearchBarViewEventEmitter::OnFirstLevelTap{.tapped = true});
      }
    };
  } else {
    _bar.onFirstLevelTap = nil;
  }
  // The core's default search button: shown unless JavaScript hides it; with a JavaScript handler a tap sends onSearchButtonTap.
  // The bottom style has no search button, so JavaScript sends false; without the component the default bar keeps its own.
  if (!_ownsLook) {
    _bar.showsSearchButton = _bottomStyle || p.showsSearchButton;
  }
  CYLSearchBarSearchButtonStyle buttonStyle = [CYLRNString(p.searchButtonStyle) isEqualToString:@"text"] ? CYLSearchBarSearchButtonStyleText : CYLSearchBarSearchButtonStyleIcon;
  if (_bar.searchButtonStyle != buttonStyle) {
    _bar.searchButtonStyle = buttonStyle;
  }
  NSString *buttonTitle = CYLRNString(p.searchButtonTitle);
  if (buttonTitle.length == 0) {
    buttonTitle = nil;
  }
  if (![(_bar.searchButtonTitle ?: @"") isEqualToString:(buttonTitle ?: @"")]) {
    _bar.searchButtonTitle = buttonTitle;
  }
  if (p.hasSearchButtonHandler) {
    __weak CylsearchBarView *weakSelf = self;
    _bar.searchButtonHandler = ^(CYLSearchBarView *view) {
      CylsearchBarView *strongSelf = weakSelf;
      if (strongSelf && strongSelf->_eventEmitter) {
        std::static_pointer_cast<CylsearchBarViewEventEmitter const>(strongSelf->_eventEmitter)
            ->onSearchButtonTap(CylsearchBarViewEventEmitter::OnSearchButtonTap{.text = std::string((view.text ?: @"").UTF8String)});
      }
    };
  } else {
    _bar.searchButtonHandler = nil;
  }
  if (!_bar.isEditingBar) {
    [self applyNavigationButton:CYLRNString(p.optionsJSON)];
  }
  id options = CYLRNJSON(CYLRNString(p.optionsJSON));
  id editable = [options isKindOfClass:[NSDictionary class]] ? options[@"isEditable"] : nil;
  _notEditable = [editable isKindOfClass:[NSNumber class]] && ![editable boolValue];
  if (!_ownsLook && p.navigationFieldStyle) {
    // The core's one navigation field look (bordered capsule, soft shadow, no magnifier, opaque fill).
    [_bar applyNavigationFieldStyle];
  } else if (!_ownsLook) {
    _bar.fieldShadowOpacity = p.fieldShadowOpacity;
    _bar.searchBarStyle = [CYLRNString(p.searchBarStyle) isEqualToString:@"plain"] ? CYLSearchBarStylePlain : CYLSearchBarStyleBordered;
  }
  // The URL field preset, then `selectsAllOnFocus` and `isURLField`, which JavaScript sends with its value while the
  // host leaves them out, so false wins over the preset.
  if (p.urlFieldInput != (_restoreURLFieldInput != nil)) {
    if (p.urlFieldInput) {
      _restoreURLFieldInput = CYLRNApplyURLFieldInput(_bar);
    } else {
      _restoreURLFieldInput();
      _restoreURLFieldInput = nil;
    }
  }
  _bar.selectsAllOnFocus = p.selectsAllOnFocus;
  _bar.isURLField = p.isURLField;
  _bar.isLoading = p.isLoading;
  _bar.showsBackForwardButtons = p.showsBackForwardButtons;
  _bar.canGoBack = p.canGoBack;
  _bar.canGoForward = p.canGoForward;
  _bar.backForwardButtonStyle = [CYLRNString(p.backForwardButtonStyle) isEqualToString:@"liquidGlass"] ? CYLSearchBarBackForwardButtonStyleLiquidGlass : CYLSearchBarBackForwardButtonStyleFlat;
  // An editing bar keeps the core's own setup: no magnifier, its action button always shown.
  if (!_bar.isEditingBar && !_ownsLook) {
    // Cancel changes with an animation from the second change on (`setShowsCancelButton(_:animated:)`).
    if (_shownCancel == nil || _shownCancel.boolValue != (BOOL)p.showsCancelButton) {
      [_bar setShowsCancelButton:p.showsCancelButton animated:p.animatesChanges && _shownCancel != nil];
      _shownCancel = @(p.showsCancelButton);
    }
    if (!p.navigationFieldStyle) {
      _bar.searchIcon = p.showsSearchIcon ? [UIImage systemImageNamed:@"magnifyingglass"] : nil;
    }
  }
  // Rebuilt only when JavaScript sends other items, so a re-render keeps the native selection.
  NSString *itemsJSON = CYLRNString(p.itemsJSON) ?: @"";
  if (![itemsJSON isEqualToString:_itemsJSON ?: @""]) {
    _itemsJSON = itemsJSON;
    NSData *data = [itemsJSON dataUsingEncoding:NSUTF8StringEncoding];
    NSArray *values = data.length > 0 ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSMutableArray<NSDictionary *> *dictionaries = [NSMutableArray array];
    for (id value in [values isKindOfClass:[NSArray class]] ? values : @[]) {
      if ([value isKindOfClass:[NSDictionary class]]) {
        [dictionaries addObject:value];
      }
    }
    // A change of animationLoops or animationSpeed alone keeps the items (the core's setItemsWithDictionaries:).
    [_bar setItemsWithDictionaries:dictionaries];
  }
  CYLSearchBarMode mode = [CYLRNString(p.mode) isEqualToString:@"multiple"] ? CYLSearchBarModeMultiple : CYLSearchBarModeSingle;
  BOOL modeChanged = mode != _bar.mode;
  _bar.mode = mode;
  _bar.minimumTextLength = (NSUInteger)MAX(0, p.minimumTextLength);
  // Replaced only when JavaScript sends another list (or turns "multiple" on), so a re-render keeps the searches
  // typed natively.
  NSArray<NSString *> *searches = CYLRNStrings(p.searches);
  if (modeChanged || ![searches isEqualToArray:_searches ?: @[]]) {
    _searches = searches;
    [self applySearches:searches];
  }
  [self applyStyleProps:p];
  [super updateProps:props oldProps:oldProps];
}

/*!
 * The style options, members of `CYLSearchBarView`: `appearanceStyle` (the default appearance and the values of
 * `appearanceStyleJSON`), `centersPlaceholder`, the colors, `textFieldMarginsProvider` and `cancelButtonMarginsProvider`
 * (from the margins at rest and while searching), `cancelButtonFont`, `leadingView`, `trailingAccessoryViews` and their
 * animated show states. The appearance goes first, so the colors set after it win.
 */
- (void)applyStyleProps:(CylsearchBarViewProps const &)p
{
  NSString *appearanceJSON = CYLRNString(p.appearanceStyleJSON);
  NSString *appearanceKey = [NSString stringWithFormat:@"%d|%@", (int)p.usesDefaultAppearance, appearanceJSON];
  if (![appearanceKey isEqualToString:_appearanceKey ?: @""]) {
    _appearanceKey = appearanceKey;
    NSDictionary *values = [CYLRNJSON(appearanceJSON) isKindOfClass:[NSDictionary class]] ? CYLRNJSON(appearanceJSON) : @{};
    if (p.usesDefaultAppearance || values.count > 0) {
      CYLSearchBarAppearance *appearance = p.usesDefaultAppearance ? [CYLSearchBarAppearance.defaultAppearance copy] : [CYLSearchBarAppearance new];
      NSString *fill = [values[@"fieldBackgroundColor"] isKindOfClass:[NSString class]] ? values[@"fieldBackgroundColor"] : nil;
      NSDictionary<NSString *, NSString *> *colors = @{@"textColor": @"textColor", @"placeholderColor": @"placeholderColor", @"tintColor": @"tintColor",
                                                       @"fieldBackgroundColor": @"textFieldBackgroundColor"};
      for (NSString *key in colors) {
        UIColor *color = [values[key] isKindOfClass:[NSString class]] ? CYLRNColor(values[key]) : nil;
        if (color) {
          [appearance setValue:color forKey:colors[key]];
        }
      }
      if ([values[@"cancelTitle"] isKindOfClass:[NSString class]] && [values[@"cancelTitle"] length] > 0) {
        appearance.cancelTitle = values[@"cancelTitle"];
      }
      if ([values[@"fieldCornerRadius"] isKindOfClass:[NSNumber class]]) {
        appearance.textFieldCornerRadius = [values[@"fieldCornerRadius"] doubleValue];
      }
      if ([values[@"fontSize"] isKindOfClass:[NSNumber class]]) {
        appearance.font = [UIFont systemFontOfSize:[values[@"fontSize"] doubleValue]];
      }
      if (_ownsLook) {
        // An appearance replaces the whole field look: what it leaves out stays the bottom style's.
        // A new appearance has a fill of its own, so it is the JSON that says whether one was asked for.
        if (!(fill && CYLRNColor(fill))) {
          appearance.textFieldBackgroundColor = [self styleValue:@"fieldBackgroundColor"];
        }
        appearance.textFieldBorderColor = appearance.textFieldBorderColor ?: [self styleValue:@"fieldBorderColor"];
      }
      _bar.appearanceStyle = appearance;
    } else {
      [self dropAppearance];
    }
  }
  // The appearance may carry a placeholder of its own; the prop wins.
  _bar.placeholder = p.placeholder.length() > 0 ? CYLRNString(p.placeholder) : (_bar.appearanceStyle.placeholder ?: @"");
  UIColor *placeholderColor = CYLRNColor(CYLRNString(p.placeholderColor));
  if (placeholderColor) {
    _bar.placeholderColor = placeholderColor;
  }
  UIColor *textColor = CYLRNColor(CYLRNString(p.textColor));
  if (textColor) {
    _bar.textColor = textColor;
  }
  _bar.centersPlaceholder = p.centersPlaceholder;
  _bar.textFieldMarginsProvider = [self marginsProviderAtRest:p.fieldMargins searching:p.searchingFieldMargins];
  _bar.cancelButtonMarginsProvider = [self marginsProviderAtRest:p.cancelMargins searching:p.searchingCancelMargins];
  NSDictionary *fontSpec = [CYLRNJSON(CYLRNString(p.cancelButtonFontJSON)) isKindOfClass:[NSDictionary class]] ? CYLRNJSON(CYLRNString(p.cancelButtonFontJSON)) : nil;
  if (fontSpec) {
    NSString *weight = [fontSpec[@"weight"] isKindOfClass:[NSString class]] ? fontSpec[@"weight"] : @"";
    UIFontWeight fontWeight = [weight isEqualToString:@"bold"] ? UIFontWeightBold : [weight isEqualToString:@"semibold"] ? UIFontWeightSemibold
        : [weight isEqualToString:@"medium"] ? UIFontWeightMedium : UIFontWeightRegular;
    CGFloat size = [fontSpec[@"size"] isKindOfClass:[NSNumber class]] ? [fontSpec[@"size"] doubleValue] : 17;
    _bar.cancelButtonFont = [UIFont systemFontOfSize:size weight:fontWeight];
  } else {
    _bar.cancelButtonFont = nil;
  }
  NSString *leadingJSON = CYLRNString(p.leadingViewJSON);
  if (![leadingJSON isEqualToString:_leadingJSON ?: @""]) {
    _leadingJSON = leadingJSON;
    _bar.leadingView = CYLRNSquare(CYLRNJSON(leadingJSON));
  }
  NSString *trailingJSON = CYLRNString(p.trailingAccessoryViewsJSON);
  if (![trailingJSON isEqualToString:_trailingJSON ?: @""]) {
    _trailingJSON = trailingJSON;
    NSMutableArray<UIView *> *views = [NSMutableArray array];
    id specs = CYLRNJSON(trailingJSON);
    for (id spec in [specs isKindOfClass:[NSArray class]] ? specs : @[]) {
      UIView *view = CYLRNSquare(spec);
      if (view) {
        [views addObject:view];
      }
    }
    _bar.trailingAccessoryViews = views;
  }
  // A BottomSearchBar hides and shows its round button itself; the prop's default (false) would hide it.
  if (!_ownsLook && (_shownLeading == nil || _shownLeading.boolValue != (BOOL)p.showsLeadingView)) {
    [_bar setShowsLeadingView:p.showsLeadingView animated:p.animatesChanges && _shownLeading != nil];
    _shownLeading = @(p.showsLeadingView);
  }
  if (_shownTrailing == nil || _shownTrailing.boolValue != (BOOL)p.showsTrailingAccessoryViews) {
    [_bar setShowsTrailingAccessoryViews:p.showsTrailingAccessoryViews animated:p.animatesChanges && _shownTrailing != nil];
    _shownTrailing = @(p.showsTrailingAccessoryViews);
  }
}

/*!
 * The margins provider (`textFieldMarginsProvider(bar, active)`) of the margins at rest and while searching; nil for none.
 */
- (nullable UIEdgeInsets (^)(CYLSearchBarView *, BOOL))marginsProviderAtRest:(const std::vector<double> &)rest searching:(const std::vector<double> &)searching
{
  if (rest.empty() && searching.empty()) {
    return nil;
  }
  UIEdgeInsets restInsets = CYLRNInsets(rest);
  UIEdgeInsets searchingInsets = CYLRNInsets(searching);
  BOOL hasSearching = !searching.empty();
  return ^UIEdgeInsets(CYLSearchBarView *bar, BOOL active) {
    return active && hasSearching ? searchingInsets : restInsets;
  };
}

/*!
 * Swaps in the core's editing bar (or a search bar again): its submit goes to `onEditingSubmit` with the trimmed text,
 * and the field is cleared for the next name.
 */
- (void)useEditingBar:(BOOL)editing placeholder:(NSString *)placeholder actionTitle:(NSString *)actionTitle
{
  [_bar removeFromSuperview];
  _restoreURLFieldInput = nil;
  _itemsJSON = nil;
  _textProp = nil;
  _searches = nil;
  _appearanceKey = nil;
  _leadingJSON = nil;
  _trailingJSON = nil;
  _shownCancel = nil;
  _shownLeading = nil;
  _shownTrailing = nil;
  if (editing) {
    _bar = [CYLSearchBarView editingBarWithPlaceholder:placeholder
                                           actionTitle:actionTitle.length > 0 ? actionTitle : NSLocalizedString(@"Done", nil)];
    __weak __typeof(self) weakSelf = self;
    _bar.editingSubmitHandler = ^(CYLSearchBarView *bar, NSString *text) {
      [weakSelf emitEditingSubmit:text];
      bar.text = @"";
    };
  } else {
    _bar = _bottomStyle ? [self bottomBarWithPlaceholder:placeholder] : nil;
  }
  _ownsLook = !editing && _bar != nil;
  if (_bar == nil) {
    _bar = [[CYLSearchBarView alloc] initWithFrame:self.bounds];
  }
  _bar.delegate = self;
  _bar.embedsInNavigationBar = NO;
  _styleLook = _ownsLook ? [_bar dictionaryWithValuesForKeys:@[@"textColor", @"placeholderColor",
      @"searchIcon", @"fieldBackgroundColor", @"fieldBackgroundImage", @"fieldBorderColor", @"fieldBorderWidth",
      @"fieldCornerRadius", @"cancelButtonTitle", @"backgroundColor"]] : nil;
  _navigationOptions = nil;
  _navigationImageName = nil;
  _navigationImageFailed = NO;
  _sentNavigationLabel = NO;
  if (!editing) {
    [self forwardNavigationTap];
  }
  self.contentView = _bar;
}

/*!
 * The core's `bottomSearchBar(placeholder:)`; nil, with one message in debug builds, when the app did not add the optional
 * component (the pod's `BottomBar` subspec). It is asked at run time: a CocoaPods subspec is part of the core's module,
 * so no import can tell whether it is there. The component's `installAtBottom` is not called: JavaScript places the view.
 */
- (nullable CYLSearchBarView *)bottomBarWithPlaceholder:(NSString *)placeholder
{
  SEL factory = NSSelectorFromString(@"bottomSearchBarWithPlaceholder:");
  if ([CYLSearchBarView respondsToSelector:factory]) {
    return ((CYLSearchBarView * (*)(id, SEL, NSString *)) objc_msgSend)(CYLSearchBarView.class, factory, placeholder);
  }
#if DEBUG
  static dispatch_once_t once;
  dispatch_once(&once, ^{
    NSLog(@"[CYLSearch] bottomSearchBarStyle needs pod 'CYLSearchViewController/BottomBar'; showing the default search bar.");
  });
#endif
  return nil;
}

- (nullable id)styleValue:(NSString *)key
{
  id value = _styleLook[key];
  return value == NSNull.null ? nil : value;
}

/*!
 * Takes the appearance off; the core restores the look it replaced. The bottom style writes its own look again, as it may
 * have been set after the appearance.
 */
- (void)dropAppearance
{
  if (_bar.appearanceStyle == nil) {
    return;
  }
  _bar.appearanceStyle = nil;
  if (_ownsLook) {
    [_bar setValuesForKeysWithDictionary:_styleLook];
    _bar.tintColor = nil;
    // Not saved and set back: nil is the system's text style, which follows the text size.
    _bar.font = nil;
  }
}

- (void)forwardNavigationTap
{
  __weak __typeof(self) weakSelf = self;
  _bar.navigationHandler = ^(CYLSearchBarView *view) {
    [weakSelf emitNavigationButtonTap];
  };
}

/*!
 * The navigation button before the field (the round button of a BottomSearchBar), from `optionsJSON`: `navigationImage`
 * and `navigationAccessibilityLabel`. A bar that was sent neither is left as it is.
 */
- (void)applyNavigationButton:(NSString *)optionsJSON
{
  if (_navigationOptions && [optionsJSON isEqualToString:_navigationOptions]) {
    return;
  }
  id options = CYLRNJSON(optionsJSON);
  NSDictionary *values = [options isKindOfClass:[NSDictionary class]] ? options : @{};
  _navigationOptions = optionsJSON;
  id label = values[@"navigationAccessibilityLabel"];
  if (label || _sentNavigationLabel) {
    _sentNavigationLabel = label != nil;
    _bar.navigationAccessibilityLabel = [label isKindOfClass:[NSString class]] ? label : nil;
  }
  NSString *name = [values[@"navigationImage"] isKindOfClass:[NSString class]] ? values[@"navigationImage"] : @"";
  if (!_navigationImageFailed && [name isEqualToString:_navigationImageName ?: @""]) {
    return;
  }
  _navigationImageName = name;
  _navigationImageFailed = NO;
  NSURL *url = [NSURL URLWithString:name];
  if ([url.scheme.lowercaseString hasPrefix:@"http"]) {
    // A required asset of a debug build comes from Metro.
    // The image shown so far stays until this one is there.
    __weak __typeof(self) weakSelf = self;
    [[NSURLSession.sharedSession dataTaskWithURL:url
                               completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
      // Metro names the scale in the file: icon@3x.png.
      NSString *file = url.lastPathComponent;
      CGFloat scale = [file containsString:@"@3x"] ? 3 : [file containsString:@"@2x"] ? 2 : 1;
      UIImage *image = data ? [UIImage imageWithData:data scale:scale] : nil;
      dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf setNavigationImage:image named:name];
      });
    }] resume];
    return;
  }
  UIImage *image = nil;
  if (url.isFileURL || [name hasPrefix:@"/"]) {
    image = [UIImage imageWithContentsOfFile:url.isFileURL ? url.path : name];
  } else if (name.length > 0) {
    image = [UIImage imageNamed:name] ?: [UIImage systemImageNamed:name];
  }
  [self setNavigationImage:image named:name];
}

/*!
 * Shows the image as a template, unless another name was applied while it loaded.
 */
- (void)setNavigationImage:(nullable UIImage *)image named:(NSString *)name
{
  if (![name isEqualToString:_navigationImageName ?: @""]) {
    return;
  }
  if (!image && name.length > 0) {
    // Forgotten, so that the next update tries again; the image shown so far stays.
    _navigationImageFailed = YES;
    _navigationOptions = nil;
#if DEBUG
    if (![name isEqualToString:_loggedImageName]) {
      _loggedImageName = name;
      NSLog(@"[CYLSearch] navigationImage gave no image: %@", name);
    }
#endif
    return;
  }
  _bar.navigationImage = [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

- (void)emitNavigationButtonTap
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onNavigationButtonTap(CylsearchBarViewEventEmitter::OnNavigationButtonTap{});
  }
}

- (void)emitEditingSubmit:(NSString *)text
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onEditingSubmit(CylsearchBarViewEventEmitter::OnEditingSubmit{.text = std::string(text.UTF8String ?: "")});
  }
}

/*!
 * Replaces the native searches ("multiple" mode) without sending remove events back to JavaScript.
 */
- (void)applySearches:(NSArray<NSString *> *)searches
{
  // The list JavaScript keeps from the events is already on screen: nothing to rebuild.
  if (_bar.mode != CYLSearchBarModeMultiple || [searches isEqualToArray:_bar.searches]) {
    return;
  }
  _applyingSearches = YES;
  for (NSInteger index = (NSInteger)_bar.searches.count - 1; index >= 0; index--) {
    [_bar removeSearchAtIndex:index];
  }
  for (NSString *search in searches) {
    [_bar addSearch:search];
  }
  _applyingSearches = NO;
}

- (void)prepareForRecycle
{
  [super prepareForRecycle];
  if (_ownsLook) {
    // A styled bar keeps what the last page gave it (colors, a leading view): the next use makes a fresh one.
    _bottomStyle = NO;
    _navigationBar.backHandler = nil;
    _navigationBar = nil;
    [self useEditingBar:NO placeholder:nil actionTitle:nil];
  }
  if (_restoreURLFieldInput) {
    _restoreURLFieldInput();
    _restoreURLFieldInput = nil;
  }
  _bar.isLoading = NO;
  _textProp = nil;
  _searches = nil;
  _itemsJSON = nil;
  _appearanceKey = nil;
  _leadingJSON = nil;
  _trailingJSON = nil;
  _shownCancel = nil;
  _shownLeading = nil;
  _shownTrailing = nil;
  [self applySearches:@[]];
  [_bar removeAllItems];
  [self dropAppearance];
  if (!_bar.isEditingBar) {
    [self applyNavigationButton:@""];
  }
  // A reused bar must not open with the text typed on the previous screen.
  _bar.text = @"";
}

#pragma mark - CYLSearchBarViewDelegate

- (void)searchBarView:(CYLSearchBarView *)searchBarView didSelectItem:(CYLSearchBarItem *)item
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onItemSelect(CylsearchBarViewEventEmitter::OnItemSelect{.index = (int)item.index, .selected = (bool)item.isSelected});
  }
}

- (void)searchBarView:(CYLSearchBarView *)searchBarView textDidChange:(NSString *)text
{
  [self emitTextChange:text index:-1];
}

- (void)searchBarView:(CYLSearchBarView *)searchBarView textDidChange:(NSString *)text atIndex:(NSInteger)index
{
  [self emitTextChange:text index:index];
}

/*!
 * `onTextChange` with the index of the search being typed, -1 in "single" mode.
 */
- (void)emitTextChange:(NSString *)text index:(NSInteger)index
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onTextChange(CylsearchBarViewEventEmitter::OnTextChange{.text = std::string(text.UTF8String ?: ""), .index = (int)index});
  }
}

- (void)searchBarView:(CYLSearchBarView *)searchBarView didCompleteSearch:(NSString *)text atIndex:(NSInteger)index
{
  if (_eventEmitter && !_applyingSearches) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onCompleteSearch(CylsearchBarViewEventEmitter::OnCompleteSearch{.text = std::string(text.UTF8String ?: ""), .index = (int)index});
  }
}

- (void)searchBarView:(CYLSearchBarView *)searchBarView didRemoveSearchAtIndex:(NSInteger)index
{
  if (_eventEmitter && !_applyingSearches) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onRemoveSearch(CylsearchBarViewEventEmitter::OnRemoveSearch{.index = (int)index});
  }
}

- (void)searchBarView:(CYLSearchBarView *)searchBarView didSelectSearch:(NSString *)text atIndex:(NSInteger)index
{
  if (_eventEmitter && !_applyingSearches) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onSelectSearch(CylsearchBarViewEventEmitter::OnSelectSearch{.text = std::string(text.UTF8String ?: ""), .index = (int)index});
  }
}

- (void)searchBarViewSearchButtonClicked:(CYLSearchBarView *)searchBarView
{
  // An editing bar reports its submit through `onEditingSubmit` and keeps the keyboard up for the next name.
  if (searchBarView.isEditingBar) {
    return;
  }
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)
        ->onSubmit(CylsearchBarViewEventEmitter::OnSubmit{.text = std::string((searchBarView.text ?: @"").UTF8String)});
  }
  [searchBarView hideKeyboard];
}

- (void)searchBarViewDidBeginEditing:(CYLSearchBarView *)searchBarView
{
  [self emitActive:YES];
}

- (BOOL)searchBarViewShouldBeginEditing:(CYLSearchBarView *)searchBarView
{
  return !_notEditable;
}

- (void)searchBarViewDidTapWhileNotEditable:(CYLSearchBarView *)searchBarView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onTapWhileNotEditable(CylsearchBarViewEventEmitter::OnTapWhileNotEditable{});
  }
}

- (void)searchBarViewDidEndEditing:(CYLSearchBarView *)searchBarView
{
  [self emitActive:NO];
}

/*!
 * `onActiveChange`: the field gained or lost the focus.
 */
- (void)emitActive:(BOOL)active
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onActiveChange(CylsearchBarViewEventEmitter::OnActiveChange{.active = (bool)active});
  }
}

- (void)searchBarViewCancelButtonClicked:(CYLSearchBarView *)searchBarView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onCancel(CylsearchBarViewEventEmitter::OnCancel{});
  }
}

- (void)searchBarViewBackButtonClicked:(CYLSearchBarView *)searchBarView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onBackButtonClicked(CylsearchBarViewEventEmitter::OnBackButtonClicked{});
  }
}

- (void)searchBarViewStopButtonClicked:(CYLSearchBarView *)searchBarView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onStopButtonClicked(CylsearchBarViewEventEmitter::OnStopButtonClicked{});
  }
}

- (void)searchBarViewForwardButtonClicked:(CYLSearchBarView *)searchBarView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchBarViewEventEmitter const>(_eventEmitter)->onForwardButtonClicked(CylsearchBarViewEventEmitter::OnForwardButtonClicked{});
  }
}

@end
