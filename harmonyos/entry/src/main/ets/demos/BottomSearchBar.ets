import { common } from '@kit.AbilityKit';
import { CYLSearchBarView, CYLSearchBottomBarContainer } from 'cyl-search-view-controller';
import { cylDemoUsesLiquidGlass } from '../common/DemoAppearance';
import { cylAppText, cylDemoBottomOverlay, CYLDemoBottomOverlay, CYLDemoNavBar } from '../common/DemoCommon';

/**
 * The Bottom search bar demo (iOS `CYLBottomSearchBarDemoViewController`): 30 rows filtered by the bar at the bottom of
 * the page, whose button before the field reverses their order.
 */
@ComponentV2
export struct BottomSearchBarPage {
  @Require @Param stack: NavPathStack;
  private context: common.Context = this.getUIContext().getHostContext() as common.Context;
  private searchBar: CYLSearchBarView =
    CYLSearchBarView.bottomSearchBar(cylAppText(this.context, 'demo_bottomSearchBar_placeholder'));
  @Local reversed: boolean = false;
  // CYLTabBarController's Liquid Glass capsule floats over the page, 21 vp from its edges.
  private glass: boolean = cylDemoUsesLiquidGlass();
  private tabBarOverlay: CYLDemoBottomOverlay = cylDemoBottomOverlay;

  aboutToAppear(): void {
    this.searchBar.navigationImage = $r('sys.symbol.arrow_clockwise');
    this.searchBar.navigationAccessibilityLabel = $r('app.string.demo_bottomSearchBar_reverse');
    this.searchBar.navigationHandler = () => {
      this.reversed = !this.reversed;
    };
  }

  private rows(): string[] {
    const query = this.searchBar.text.toLowerCase();
    const rows: string[] = [];
    for (let index = 1; index <= 30; index++) {
      const row = cylAppText(this.context, 'demo_bottomSearchBar_row', index);
      if (query.length === 0 || row.toLowerCase().includes(query)) {
        rows.push(row);
      }
    }
    return this.reversed ? rows.reverse() : rows;
  }

  @Builder
  list() {
    List() {
      ForEach(this.rows(), (row: string) => {
        ListItem() {
          Text(row)
            .fontSize(17)
            .fontColor($r('sys.color.font_primary'))
            .width('100%')
            .constraintSize({ minHeight: 44 })
            .padding({ left: 16, right: 16 })
        }
      }, (row: string) => row)
    }
    .width('100%')
    .height('100%')
    .contentEndOffset(this.searchBar.bottomContentInset)
  }

  build() {
    NavDestination() {
      Column() {
        CYLDemoNavBar({
          title: cylAppText(this.context, 'demo_bottomSearchBar'),
          showsBack: true,
          onBack: () => this.stack.pop()
        })
        Column() {
          CYLSearchBottomBarContainer({
            searchBarView: this.searchBar,
            restingGap: this.glass ? 21 : 16,
            sideInset: this.glass ? 21 : 12,
            coveredHeight: this.tabBarOverlay.inset,
            content: () => {
              this.list();
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('sys.color.background_primary'))
    }
    .hideTitleBar(true)
  }
}
