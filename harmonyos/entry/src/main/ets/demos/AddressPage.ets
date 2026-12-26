import { common } from '@kit.AbilityKit';
import {
  CYLSearchBarComponent,
  CYLSearchBarView,
  CYLSearchComponent,
  CYLSearchLoadErrorPageView,
  CYLSearchLoadProgressHUDView,
  CYLSearchPageLoadCoordinator,
  CYLSearchPageLoadState,
  CYLSearchRefreshComponent,
  CYLSearchSuggestionCachePolicy,
  CYLSearchView
} from 'cyl-search-view-controller';
import { cylAppText, cylDemoContentEndOffset, CYLDemoNavBar } from '../common/DemoCommon';

/**
 * The sample addresses. No page is fetched: a timer plays the load, and the address ending in `missing` fails.
 */
const CYL_ADDRESSES: string[] = ['cyl-demo://example/first', 'cyl-demo://example/second',
  'cyl-demo://example/missing'];

/** The object the coordinator watches: its collection would end the coordinator's observers. */
class CYLDemoAddressContainer {
}

/**
 * The address page: an address field over a page, driven by `CYLSearchPageLoadCoordinator`. A tap on the field opens
 * the search with the URL field preset, the history and the popular searches.
 */
@ComponentV2
export struct AddressPage {
  @Require @Param stack: NavPathStack;
  @Local showsFailure: boolean = false;
  @Local detail: string | null = null;
  @Local shown: string = '';
  private context: common.Context = this.getUIContext().getHostContext() as common.Context;
  private readonly container: CYLDemoAddressContainer = new CYLDemoAddressContainer();
  private readonly scroller: Scroller = new Scroller();
  private readonly bar: CYLSearchBarView = new CYLSearchBarView();
  private readonly search: CYLSearchView = new CYLSearchView();
  private readonly coordinator: CYLSearchPageLoadCoordinator =
    new CYLSearchPageLoadCoordinator(this.container, this.scroller, this.bar);
  private address: string = CYL_ADDRESSES[0];
  private timer: number = -1;

  aboutToAppear(): void {
    this.bar.applyURLFieldInput();
    this.bar.pushesOnTap = true;
    this.bar.onFirstLevelTap = () => this.openSearch();
    this.bar.delegate = {
      searchBarViewStopButtonClicked: () => this.stopLoading()
    };
    this.search.searchBarView.applyURLFieldInput();
    this.search.suggestionCachePolicy = CYLSearchSuggestionCachePolicy.userDefaults;
    this.search.suggestionCacheName = 'CYLAddressDemo';
    this.search.suggestions = CYL_ADDRESSES;
    this.search.submitsOnSuggestionSelection = true;
    this.search.showsHistoryAndSuggestionsLaunchView = true;
    this.search.showsLaunchViewUntilTextChanges = true;
    this.search.delegate = {
      searchViewDidSubmitText: (_: CYLSearchView, text: string): boolean => {
        this.address = text;
        this.search.closeSearch(true);
        this.load();
        return true;
      },
      searchViewDidClose: () => {
        this.bar.hideBackButton(false);
      }
    };
    this.coordinator.state.addChangeObserver((state: CYLSearchPageLoadState): void => {
      this.showsFailure = state.showsFailure;
      this.detail = state.failureDescription;
    });
    this.coordinator.retryHandler = () => this.load();
    this.coordinator.refreshHandler = () => this.load();
    this.load();
  }

  aboutToDisappear(): void {
    clearInterval(this.timer);
    this.coordinator.stop();
  }

  // Loads the address in six steps of half a second.
  private load(): void {
    clearInterval(this.timer);
    const address = this.address;
    let step = 0;
    this.coordinator.pageStarted(address);
    this.timer = setInterval(() => {
      step += 1;
      if (address.endsWith('missing') && step === 2) {
        clearInterval(this.timer);
        this.coordinator.pageFailed(address, cylAppText(this.context, 'demo_addressField_failed'));
      } else if (step === 6) {
        clearInterval(this.timer);
        this.shown = address;
        this.coordinator.pageFinished(address);
      } else {
        this.coordinator.progressChanged(step / 6);
      }
    }, 500);
  }

  private stopLoading(): void {
    clearInterval(this.timer);
    this.coordinator.pageFinished(this.address);
  }

  private openSearch(): void {
    this.search.query = this.address;
    this.search.showSearch(true);
  }

  private rows(): number[] {
    const rows: number[] = [];
    for (let i = 1; this.shown.length > 0 && i <= 60; i++) {
      rows.push(i);
    }
    return rows;
  }

  private rowText(row: number): string {
    return `${this.shown.substring(this.shown.lastIndexOf('/') + 1)} · ` +
      cylAppText(this.context, 'demo_addressField_result', row);
  }

  build() {
    NavDestination() {
      Stack() {
        Column() {
          CYLDemoNavBar({
            title: cylAppText(this.context, 'demo_addressField'),
            showsBack: true,
            onBack: () => this.stack.pop()
          })
          CYLSearchBarComponent({ searchBarView: this.bar })
          Stack({ alignContent: Alignment.Top }) {
            CYLSearchRefreshComponent({ scroller: this.scroller }) {
              List({ scroller: this.scroller }) {
                ForEach(this.rows(), (row: number) => {
                  ListItem() {
                    Text(this.rowText(row))
                      .fontSize(17)
                      .fontColor($r('sys.color.font_primary'))
                      .width('100%')
                      .constraintSize({ minHeight: 44 })
                      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  }
                }, (row: number) => `${this.shown}-${row}`)
              }
              .width('100%')
              .height('100%')
              .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
              .contentEndOffset(cylDemoContentEndOffset())
            }
            CYLSearchLoadErrorPageView({ page: this.coordinator.errorPage, showing: this.showsFailure,
              detail: this.detail })
            CYLSearchLoadProgressHUDView({ hud: this.coordinator.progressHUD })
          }
          .width('100%')
          .layoutWeight(1)
        }
        .width('100%')
        .height('100%')
        .backgroundColor($r('sys.color.background_primary'))

        CYLSearchComponent({ searchView: this.search, contentEndOffset: cylDemoContentEndOffset() })
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    // The system back gesture ends the search first.
    .onBackPressed(() => this.search.handleBackPress())
  }
}
