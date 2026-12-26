import { common } from '@kit.AbilityKit';
import { CYLTabBarSearchBottomBarContainer, cylTabBarBottomSearchBar } from 'cyl-search-bottom-bar';
import { CYLSearchBarView } from 'cyl-search-view-controller';
import { CYLTabBarStyleType } from 'cyl-tab-bar-controller';
import { cylDemoUsesLiquidGlass } from '../common/DemoAppearance';
import { cylAppText, CYLDemoNavBar, cylDemoText } from '../common/DemoCommon';

/**
 * The Bottom search bar demo (iOS `CYLBottomSearchBarDemoViewController`): 30 rows filtered by the bar at the bottom of
 * the page, whose button before the field reverses their order.
 */
@ComponentV2
export struct BottomSearchBarPage {
  @Require @Param stack: NavPathStack;
  private context: common.Context = this.getUIContext().getHostContext() as common.Context;
  private searchBar: CYLSearchBarView =
    cylTabBarBottomSearchBar(cylDemoText(this.context, 'search.placeholder'));
  @Local reversed: boolean = false;
  // The style the tab pages give CYLTabBarController.
  private styleType: CYLTabBarStyleType =
    cylDemoUsesLiquidGlass() ? CYLTabBarStyleType.LiquidGlass : CYLTabBarStyleType.FlatDesign;

  aboutToAppear(): void {
    // Debug (UI tests): `--ps CYLDebugQuery 29` sets the query from code, as an app restoring a search does.
    const debugQuery = AppStorage.get<string>('CYLDebugQuery');
    if (debugQuery !== undefined && debugQuery.length > 0) {
      this.searchBar.setText(debugQuery, false);
    }
    this.searchBar.navigationImage = $r('app.media.demo_slider_horizontal');
    this.searchBar.navigationAccessibilityLabel = $r('app.string.demo_bottomSearchBar_reverse');
    this.searchBar.navigationHandler = () => {
      this.reversed = !this.reversed;
    };
  }

  private rows(): string[] {
    const query = this.searchBar.text.toLowerCase();
    const rows: string[] = [];
    for (let index = 1; index <= 30; index++) {
      const row = cylDemoText(this.context, 'sample.result', index);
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
          CYLTabBarSearchBottomBarContainer({
            searchBarView: this.searchBar,
            styleType: this.styleType,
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
