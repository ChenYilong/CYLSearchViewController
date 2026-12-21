// cylsearch: the search core of CYLSearchViewController in ArkTS, with the iOS names (docs/search-core-merge.md,
// "Target design"): the merged classes (CYLSearchBarView, CYLSearchBarItem, CYLSearchView, CYLSearchResources), the
// components that draw them, the QMUI-shaped fronts of the iOS UIKit classes (CYLSearchBar, CYLSearchController,
// CYLSearchTableViewController, CYLSearchNavigationBar) and the tag list style, with their interfaces and enums.
export {
  CYLSearchBarAppearance,
  CYLSearchBarBackForwardButtonStyle,
  CYLSearchBarCancelButtonStyle,
  CYLSearchBarComponent,
  CYLSearchBarExpansionAnimation,
  CYLSearchBarIconPosition,
  CYLSearchBarItem,
  CYLSearchBarItemCornerRadiusAutomatic,
  CYLSearchBarItemCornerRadiusCapsule,
  CYLSearchBarItemState,
  CYLSearchBarItemStyle,
  CYLSearchBarItemTextAttributes,
  CYLSearchBarMode,
  CYLSearchBarNavigationIcon,
  CYLSearchBarPreset,
  CYLSearchBarSearchButtonStyle,
  CYLSearchBarStyle,
  CYLSearchBarView,
  CYLSearchBarViewDelegate,
  CYLSearchEdgeInsets,
  CYLSearchNavigationPage,
  CYLSearchNavigationTitleBar,
  CYLSearchRefreshButton,
  CYL_SEARCH_NAVIGATION_BAR_HEIGHT,
  CYL_SEARCH_NAVIGATION_FIELD_HEIGHT,
  CYL_SEARCH_SCOPE_BAR_HEIGHT
} from './src/main/ets/CYLSearchBarView';
export {
  CYLMenuFoldControl,
  CYLMenuFoldControlContent,
  CYLMenuFoldControlPosition,
  CYLSearchComponent,
  CYLSearchEmptyView,
  CYLSearchRefreshComponent,
  CYLSearchSuggestionStyle,
  CYLSearchTableComponent,
  CYLSearchTableView,
  CYLSearchView,
  CYLSearchViewDataSource,
  CYLSearchViewDelegate,
  CYLSearchViewSettings
} from './src/main/ets/CYLSearchView';
export { CYLSearchLoadErrorPageView } from './src/main/ets/CYLSearchLoadErrorPageView';
export { CYLSearchBar } from './src/main/ets/CYLSearchBar';
export {
  CYLSearchIconEngines,
  CYLSearchLoadProgressHUD,
  CYLSearchLoadProgressHUDView,
  CYLSearchLoadErrorPage,
  CYLSearchPageLifecycle,
  CYLSearchPageLoadPhase,
  CYLSearchPageLoadState,
  CYLSearchURLCompletion
} from './src/main/ets/CYLSearchPageLoad';
export { CYLSearchPageLoadCoordinator } from './src/main/ets/CYLSearchPageLoadCoordinator';
export type { CYLSearchPageRefresh } from './src/main/ets/CYLSearchPageLoadCoordinator';
export {
  CYLSearchController,
  CYLSearchControllerDelegate,
  CYLSearchStatusBarStyle
} from './src/main/ets/CYLSearchController';
export { CYLSearchBarPosition, CYLSearchNavigationBar } from './src/main/ets/CYLSearchNavigationBar';
export { CYLSearchTableViewController } from './src/main/ets/CYLSearchTableViewController';
export { CYLSearchTagListHeader, CYLSearchTagListStyle } from './src/main/ets/CYLSearchTagListStyle';
export {
  CYLSearchMirroredSuggestionCache,
  CYLSearchResources,
  CYLSearchSuggestionCache,
  CYLSearchSuggestionCachePolicy
} from './src/main/ets/CYLSearchResources';

// Web view support (docs/web-view-support.md): re-exports of this library's own dependencies, so that a module which declares
// cyl-search-view-controller only (CYLWebViewController's cylwebview) can name them. Only public symbols that exist at the
// pinned commits (harmonyos/oh-package.json5). Built with hvigor through CYLWebViewController's HarmonyOS package (2026-12-13).
// The loading HUD (the box, and the thin top bar a container draws with CYLPlaceholderHUDTopBarView in its own Stack), and the
// placeholder with actions for a page that failed to load: CYLPlaceholderScenario.PageLoadFailed, or with the address and the
// error as detail CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(detail) (cyl-table-view-place-holder).
export {
  CYLPlaceholderHUD,
  CYLPlaceholderHUDStyle,
  CYLPlaceholderHUDMaskType,
  CYLPlaceholderHUDProgressStyle,
  CYLPlaceholderHUDState,
  CYLPlaceholderHUDDismissCompletion,
  CYLPlaceholderHUDView,
  CYLPlaceholderHUDTopBarView,
  CYLPlaceholderHUDInstallOverlayPresenter,
  CYLPlaceholderScenario,
  CYLPlaceholderScenarioCatalog,
  CYLPlaceholderAction,
  CYLPlaceholderActions,
  CYLPlaceholderComponent,
  CYLPlaceholderStackView,
  CYLPlaceholderStackViewModel,
  CYLPlaceholderActionHandler
} from 'cyl-table-view-place-holder';
// The lifecycle registry of CYLDeallocBlockExecutor (cyl-dealloc-block-executor, re-exported by cyl-utils): the scope of a page
// and its teardown blocks.
export {
  LifecycleRegistry,
  LifecycleController,
  LifecycleCenter,
  LifecycleEvent,
  LifecycleTiming,
  CYLLifecycleBridge
} from 'cyl-utils';
export type { LifecycleCallback, LifecycleInfo } from 'cyl-utils';
