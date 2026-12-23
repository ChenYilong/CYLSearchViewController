import { CYLSearchBarView, CYLSearchBottomBarContainer } from 'cyl-search-view-controller';
import { CYLBottomOverlayInsetStorageKey, CYLTabBarStyleType } from 'cyl-tab-bar-controller';

/**
 * The gap above what covers the bottom of the page, for a tab bar style (iOS `bottomBarRestingGap(in:)`).
 */
export function cylTabBarSearchBottomBarRestingGap(styleType: CYLTabBarStyleType): number {
  return styleType === CYLTabBarStyleType.LiquidGlass ? 21 : 16;
}

/**
 * The distance from the page's sides, for a tab bar style (iOS `bottomBarSideInset(in:)`).
 */
export function cylTabBarSearchBottomBarSideInset(styleType: CYLTabBarStyleType): number {
  return styleType === CYLTabBarStyleType.LiquidGlass ? 21 : 12;
}

/**
 * The bar of a page above the tab bar (iOS `bottomSearchBar(placeholder:)`). Show it with
 * `CYLTabBarSearchBottomBarContainer`.
 */
export function cylTabBarBottomSearchBar(placeholder: ResourceStr | undefined): CYLSearchBarView {
  return CYLSearchBarView.bottomSearchBar(placeholder);
}

/**
 * `CYLSearchBottomBarContainer` above a `CYLTabBarController`: the gap and the side inset come from `styleType`, the
 * covered height from the tab bar as it shows and hides. Each of the three can be overridden.
 */
@Component
export struct CYLTabBarSearchBottomBarContainer {
  // Set once, from `cylTabBarBottomSearchBar`.
  searchBarView: CYLSearchBarView = cylTabBarBottomSearchBar(undefined);
  /**
   * The `tabBarStyleType` of the tab bar controller, which does not publish it.
   */
  @Prop styleType: CYLTabBarStyleType = CYLTabBarStyleType.Default;
  @Prop restingGap?: number;
  @Prop sideInset?: number;
  @Prop coveredHeight?: number;
  @StorageProp(CYLBottomOverlayInsetStorageKey) private tabBarCovers: number = 0;
  /**
   * The page behind the bar.
   */
  @BuilderParam content: () => void = this.emptyContent;

  @Builder
  emptyContent() {
  }

  build() {
    CYLSearchBottomBarContainer({
      searchBarView: this.searchBarView,
      restingGap: this.restingGap ?? cylTabBarSearchBottomBarRestingGap(this.styleType),
      sideInset: this.sideInset ?? cylTabBarSearchBottomBarSideInset(this.styleType),
      coveredHeight: this.coveredHeight ?? this.tabBarCovers,
      content: () => {
        this.content();
      }
    })
  }
}
