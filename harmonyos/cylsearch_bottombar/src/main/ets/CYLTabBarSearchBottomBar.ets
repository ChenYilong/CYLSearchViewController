import { CYLSearchBarView, CYLSearchBottomBarContainer } from 'cyl-search-view-controller';
import { CYLBottomOverlayInsetStorageKey, CYLTabBarStyleType } from 'cyl-tab-bar-controller';

// MARK: - Pure logic (begin)
/**
 * What a floating tab bar covers: `stored`, the height it last published, only in a floating style (a Default bar never
 * publishes, and the stored value of an earlier floating one stays). A page outside the tab bar passes coveredHeight 0.
 */
function cylTabBarSearchBottomBarCoveredHeight(styleType: CYLTabBarStyleType, stored: number): number {
  return styleType === CYLTabBarStyleType.FlatDesign || styleType === CYLTabBarStyleType.LiquidGlass ? stored : 0;
}

/**
 * The gap above what covers the bottom of the page: the glass capsule's only while it covers the page
 * (iOS `bottomBarRestingGap(in:)`).
 */
function cylTabBarSearchBottomBarRestingGap(styleType: CYLTabBarStyleType, covered: number): number {
  return styleType === CYLTabBarStyleType.LiquidGlass && covered > 0 ? 21 : 16;
}

/**
 * The distance from the page's sides, on the same condition (iOS `bottomBarSideInset(in:)`).
 */
function cylTabBarSearchBottomBarSideInset(styleType: CYLTabBarStyleType, covered: number): number {
  return styleType === CYLTabBarStyleType.LiquidGlass && covered > 0 ? 21 : 12;
}
// MARK: - Pure logic (end)

export {
  cylTabBarSearchBottomBarCoveredHeight,
  cylTabBarSearchBottomBarRestingGap,
  cylTabBarSearchBottomBarSideInset
};

/**
 * The bar of a page above the tab bar (iOS `bottomSearchBar(placeholder:)`). Show it with
 * `CYLTabBarSearchBottomBarContainer`.
 */
export function cylTabBarBottomSearchBar(placeholder: ResourceStr | undefined): CYLSearchBarView {
  return CYLSearchBarView.bottomSearchBar(placeholder);
}

/**
 * `CYLSearchBottomBarContainer` above a `CYLTabBarController`: the gap and the side inset come from `styleType`, the
 * covered height from the tab bar as it shows and hides. Each of the three can be overridden; a page outside the tab
 * bar passes coveredHeight 0.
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

  private covered(): number {
    return this.coveredHeight ?? cylTabBarSearchBottomBarCoveredHeight(this.styleType, this.tabBarCovers);
  }

  build() {
    CYLSearchBottomBarContainer({
      searchBarView: this.searchBarView,
      restingGap: this.restingGap ?? cylTabBarSearchBottomBarRestingGap(this.styleType, this.covered()),
      sideInset: this.sideInset ?? cylTabBarSearchBottomBarSideInset(this.styleType, this.covered()),
      coveredHeight: this.covered(),
      content: () => {
        this.content();
      }
    })
  }
}
