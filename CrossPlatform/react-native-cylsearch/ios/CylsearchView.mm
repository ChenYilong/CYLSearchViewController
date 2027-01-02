#import "CylsearchView.h"
#import "CYLRNSearchSupport.h"
#import "CYLRNSearchResults.h"
#import <CYLTableViewPlaceHolder/CYLTableViewPlaceHolder.h>

#import <react/renderer/components/CylsearchViewSpec/ComponentDescriptors.h>
#import <react/renderer/components/CylsearchViewSpec/EventEmitters.h>
#import <react/renderer/components/CylsearchViewSpec/Props.h>
#import <react/renderer/components/CylsearchViewSpec/RCTComponentViewHelpers.h>

using namespace facebook::react;

@interface CylsearchView () <CYLSearchViewDelegate>
@end

/*!
 * CYLSearchView, open from the start: React Native leaves the screen in `onClose`. It is the core's
 * `resultsDataSource` (the `results` prop, through the one data source of both components) and owns its `refreshHandler` (`onRefresh`).
 */
@implementation CylsearchView {
  UIView *_container;
  CYLSearchView *_searchView;
  // Undoes the URL field preset while `urlFieldInput` is on.
  dispatch_block_t _restoreURLFieldInput;
  CYLRNSearchResults *_results;
  BOOL _refreshing;
  BOOL _refreshFromProps;
  BOOL _refreshOnEdge;
}

+ (ComponentDescriptorProvider)componentDescriptorProvider
{
  return concreteComponentDescriptorProvider<CylsearchViewComponentDescriptor>();
}

- (instancetype)initWithFrame:(CGRect)frame
{
  if (self = [super initWithFrame:frame]) {
    static const auto defaultProps = std::make_shared<const CylsearchViewProps>();
    _props = defaultProps;
    _container = [[UIView alloc] initWithFrame:self.bounds];
    _results = [CYLRNSearchResults new];
    _searchView = [[CYLSearchView alloc] initWithFrame:CGRectZero];
    _searchView.delegate = self;
    // The page stays open after a submit: JavaScript decides what a submitted query does.
    _searchView.closesOnSubmit = NO;
    [_searchView installInView:_container];
    self.contentView = _container;
  }
  return self;
}

- (void)updateProps:(Props::Shared const &)props oldProps:(Props::Shared const &)oldProps
{
  const auto &p = *std::static_pointer_cast<CylsearchViewProps const>(props);
  _container.overrideUserInterfaceStyle = CYLRNInterfaceStyle(CYLRNString(p.colorScheme));
  _searchView.suggestions = CYLRNStrings(p.suggestions);
  _searchView.suggestionStyle = [CYLRNString(p.suggestionStyle) isEqualToString:@"tags"] ? CYLSearchSuggestionStyleTags : CYLSearchSuggestionStyleList;
  _searchView.searchBarView.placeholder = CYLRNString(p.placeholder);
  NSString *query = CYLRNString(p.query);
  if (query.length > 0 && ![query isEqualToString:_searchView.query ?: @""]) {
    _searchView.query = query;
  }
  _searchView.showsSuggestionsForEmptyQuery = p.showsSuggestionsForEmptyQuery;
  _searchView.submitsOnSuggestionSelection = p.submitsOnSuggestionSelection;
  _searchView.emptyResultsScenario = [CYLRNString(p.emptyResultsScenario) isEqualToString:@"noContent"]
      ? CYLPlaceholderScenarioNoContent : CYLPlaceholderScenarioNoSearchResults;
  _searchView.showsEmptyResultsPlaceholder = p.showsEmptyResultsPlaceholder;
  CYLRNApplySuggestionCache(_searchView, CYLRNString(p.suggestionCachePolicy), CYLRNString(p.suggestionCacheName), @"CYLSearchView",
                            CYLSearchSuggestionCachePolicyDatabase);
  _searchView.highlightsResultMatches = p.highlightsResultMatches;
  _searchView.resultMatchHighlightColor = CYLRNColor(CYLRNString(p.resultMatchHighlightColor));
  _searchView.focusesSearchFieldOnShow = p.focusesSearchFieldOnShow;
  _searchView.showsSuggestionCacheHeader = p.showsSuggestionCacheHeader;
  _searchView.suggestionsFoldControl = CYLRNFoldControl(CYLRNString(p.suggestionsFoldControlPosition), CYLRNString(p.suggestionsFoldControlContent));
  _searchView.suggestionsFoldedRowCount = (NSUInteger)MAX(0, p.suggestionsFoldedRowCount);
  [self updateResults:CYLRNStrings(p.results) shows:p.showsResults];
  [self updateRefreshEnabled:p.refreshEnabled refreshing:p.refreshing];
  [self updateRefreshTriggerMode:CYLRNString(p.refreshTriggerMode)];
  [self applyAddressSettings:CYLRNString(p.settingsJSON)];
  [super updateProps:props oldProps:oldProps];
}

/*!
 * The `results` and `showsResults` props: the view is the core's data source while results are shown.
 */
- (void)updateResults:(NSArray<NSString *> *)results shows:(BOOL)shows
{
  BOOL changed = ![results isEqualToArray:_results.results];
  _results.results = results;
  id<CYLSearchViewDataSource> dataSource = shows ? _results : nil;
  if (_searchView.resultsDataSource != dataSource) {
    // Setting the data source queries it again.
    _searchView.resultsDataSource = dataSource;
  } else if (changed && shows) {
    [_searchView reloadResults];
  }
}

/*!
 * The `refreshTriggerMode` prop: the header is made again for another mode, so only when it changed.
 */
- (void)updateRefreshTriggerMode:(NSString *)mode
{
  BOOL onEdge = [mode isEqualToString:@"onEdge"];
  void (^handler)(void) = _searchView.refreshHandler;
  if (!handler || onEdge == _refreshOnEdge) {
    return;
  }
  _refreshOnEdge = onEdge;
  [CYLSearchView setRefreshHandler:handler
                     forScrollView:_searchView.resultsTableView
                       triggerMode:onEdge ? CYLRefreshTriggerModeOnEdge : CYLRefreshTriggerModeAnywhere];
}

/*!
 * The `refreshEnabled` and `refreshing` props: the core's `refreshHandler`, `beginRefreshing` and `endRefreshing`.
 */
- (void)updateRefreshEnabled:(BOOL)enabled refreshing:(BOOL)refreshing
{
  BOOL newlyEnabled = enabled && !_searchView.refreshHandler;
  if (newlyEnabled) {
    __weak __typeof(self) weakSelf = self;
    // A new handler makes a header that pulls from anywhere.
    _refreshOnEdge = NO;
    _searchView.refreshHandler = ^{
      [weakSelf refreshStarted];
    };
  } else if (!enabled && _searchView.refreshHandler) {
    [_searchView endRefreshing];
    _searchView.refreshHandler = nil;
  }
  BOOL changed = refreshing != _refreshing;
  _refreshing = refreshing;
  if (refreshing && enabled && (changed || newlyEnabled) && !_searchView.isRefreshing) {
    // Started by JavaScript: the handler does not send `onRefresh` back.
    _refreshFromProps = YES;
    [_searchView beginRefreshing];
  } else if (!refreshing && changed && _searchView.isRefreshing) {
    [_searchView endRefreshing];
  }
}

/*!
 * The refresh handler: a pull sends `onRefresh`; a refresh started by the `refreshing` prop does not.
 */
- (void)refreshStarted
{
  if (_refreshFromProps) {
    _refreshFromProps = NO;
    return;
  }
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)->onRefresh(CylsearchViewEventEmitter::OnRefresh{});
  }
}

- (void)didMoveToWindow
{
  [super didMoveToWindow];
  // Open once the view is on screen, so the keyboard (when focusesSearchFieldOnShow) can rise.
  if (self.window && !_searchView.isSearchOpen) {
    [_searchView showSearchAnimated:NO];
  }
}

// The settings of the address page (docs/web-view-support.md); a setting left out has the core's default.
- (void)applyAddressSettings:(NSString *)json
{
  id parsed = CYLRNJSON(json);
  NSDictionary *values = [parsed isKindOfClass:[NSDictionary class]] ? parsed : @{};
  CYLSearchBarView *bar = _searchView.searchBarView;
  // The preset first, then `selectsAllOnFocus` and `isURLField`, which follow it while they are left out.
  BOOL urlFieldInput = [values[@"urlFieldInput"] boolValue];
  if (urlFieldInput != (_restoreURLFieldInput != nil)) {
    if (urlFieldInput) {
      _restoreURLFieldInput = CYLRNApplyURLFieldInput(bar);
    } else {
      _restoreURLFieldInput();
      _restoreURLFieldInput = nil;
    }
  }
  bar.selectsAllOnFocus = values[@"selectsAllOnFocus"] ? [values[@"selectsAllOnFocus"] boolValue] : urlFieldInput;
  bar.isURLField = values[@"isURLField"] ? [values[@"isURLField"] boolValue] : urlFieldInput;
  // The setters of the two sections, their title and the hold filter the list again: only a changed value is set.
  BOOL listsSections = [values[@"showsHistoryAndSuggestionsLaunchView"] boolValue];
  if (listsSections != _searchView.showsHistoryAndSuggestionsLaunchView) {
    _searchView.showsHistoryAndSuggestionsLaunchView = listsSections;
  }
  NSString *title = [values[@"suggestionsSectionTitle"] isKindOfClass:[NSString class]] ? values[@"suggestionsSectionTitle"] : nil;
  if (title != _searchView.suggestionsSectionTitle && ![title isEqualToString:_searchView.suggestionsSectionTitle ?: @""]) {
    _searchView.suggestionsSectionTitle = title;
  }
  BOOL holds = [values[@"showsLaunchViewUntilTextChanges"] boolValue];
  if (holds != _searchView.showsLaunchViewUntilTextChanges) {
    _searchView.showsLaunchViewUntilTextChanges = holds;
  }
}

- (void)prepareForRecycle
{
  [super prepareForRecycle];
  [_searchView endRefreshing];
  _searchView.refreshHandler = nil;
  _searchView.resultsDataSource = nil;
  _results.results = @[];
  _refreshing = NO;
  _refreshFromProps = NO;
  [_searchView closeSearchAnimated:NO];
  _searchView.query = nil;
}

#pragma mark - CYLSearchViewDelegate

- (void)searchView:(CYLSearchView *)searchView textDidChange:(NSString *)text
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)
        ->onTextChange(CylsearchViewEventEmitter::OnTextChange{.text = std::string(text.UTF8String ?: "")});
  }
}

- (BOOL)searchView:(CYLSearchView *)searchView didSubmitText:(NSString *)text
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)
        ->onSubmit(CylsearchViewEventEmitter::OnSubmit{.text = std::string(text.UTF8String ?: "")});
  }
  return YES;
}

- (void)searchView:(CYLSearchView *)searchView didSelectSuggestion:(NSString *)suggestion atIndex:(NSUInteger)index
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)
        ->onSuggestionSelect(CylsearchViewEventEmitter::OnSuggestionSelect{
            .suggestion = std::string(suggestion.UTF8String ?: ""), .index = (int)index});
  }
}

- (void)searchView:(CYLSearchView *)searchView didSelectResult:(id)result
{
  NSUInteger index = [searchView.searchResults indexOfObject:result];
  if (_eventEmitter && [result isKindOfClass:[NSString class]]) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)
        ->onSelectResult(CylsearchViewEventEmitter::OnSelectResult{
            .result = std::string(((NSString *)result).UTF8String ?: ""), .index = index == NSNotFound ? -1 : (int)index});
  }
}

- (void)searchViewDidClose:(CYLSearchView *)searchView
{
  if (_eventEmitter) {
    std::static_pointer_cast<CylsearchViewEventEmitter const>(_eventEmitter)->onClose(CylsearchViewEventEmitter::OnClose{});
  }
}


@end
