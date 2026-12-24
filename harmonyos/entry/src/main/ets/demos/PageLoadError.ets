import { common } from '@kit.AbilityKit';
import {
  CYLSearchLoadErrorPageView,
  CYLSearchPageLifecycle,
  CYLSearchPageLoadCoordinator,
  CYLSearchPageLoadState
} from 'cyl-search-view-controller';
import { cylAppText, CYLDemoNavBar } from '../common/DemoCommon';

/** The object the coordinator watches: its collection would end the coordinator's observers. */
class CYLDemoPageLoadContainer {
}

/**
 * The page load error demo: buttons start the page load, fail it with two different texts and stop the coordinator; the
 * error page covers the page content and its Retry button ends the failure. A stopped coordinator ignores later calls,
 * so open the page again after Stop.
 */
@ComponentV2
export struct PageLoadErrorPage {
  @Require @Param stack: NavPathStack;
  private context: common.Context = this.getUIContext().getHostContext() as common.Context;
  private readonly container: CYLDemoPageLoadContainer = new CYLDemoPageLoadContainer();
  private readonly coordinator: CYLSearchPageLoadCoordinator = new CYLSearchPageLoadCoordinator(this.container);
  @Local showing: boolean = false;
  @Local detail: string | null = null;
  @Local retries: number = 0;

  aboutToAppear(): void {
    CYLSearchPageLifecycle.onPageDealloc(this.container, (): void => console.info('CYLDemoPageLoad: page collected'));
    console.info(`CYLDemoPageLoad: FinalizationRegistry is ${typeof FinalizationRegistry}`);
    this.coordinator.state.addChangeObserver((state: CYLSearchPageLoadState): void => {
      this.showing = state.showsFailure;
      this.detail = state.failureDescription;
    });
    this.coordinator.retryHandler = (): void => {
      this.retries += 1;
      this.coordinator.pageFinished(null);
    };
  }

  aboutToDisappear(): void {
    this.coordinator.stop();
  }

  @Builder
  failButton(titleKey: string, detailKey: string, id: string) {
    Button(cylAppText(this.context, titleKey))
      .constraintSize({ minHeight: 44 })
      .id(id)
      .accessibilityText(cylAppText(this.context, titleKey))
      .onClick(() => this.coordinator.pageFailed(null, cylAppText(this.context, detailKey)))
  }

  @Builder
  actionButton(titleKey: string, id: string, action: () => void) {
    Button(cylAppText(this.context, titleKey))
      .constraintSize({ minHeight: 44 })
      .id(id)
      .accessibilityText(cylAppText(this.context, titleKey))
      .onClick(action)
  }

  build() {
    NavDestination() {
      Column() {
        CYLDemoNavBar({
          title: cylAppText(this.context, 'demo_pageLoadError'),
          showsBack: true,
          onBack: () => this.stack.pop()
        })
        Column({ space: 8 }) {
          this.actionButton('demo_pageLoadError_start', 'CYLDemoPageLoadStart',
            () => this.coordinator.pageStarted(null))
          this.failButton('demo_pageLoadError_fail', 'demo_pageLoadError_offline', 'CYLDemoPageLoadFail')
          this.failButton('demo_pageLoadError_failAgain', 'demo_pageLoadError_server', 'CYLDemoPageLoadFailAgain')
          this.actionButton('demo_pageLoadError_stop', 'CYLDemoPageLoadStop', () => this.coordinator.stop())
        }
        .width('100%')
        .padding(12)
        Stack() {
          Text(cylAppText(this.context, 'demo_pageLoadError_content', this.retries))
            .fontSize(17)
            .fontColor($r('sys.color.font_primary'))
            .padding(16)
          CYLSearchLoadErrorPageView({ page: this.coordinator.errorPage, showing: this.showing, detail: this.detail })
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
