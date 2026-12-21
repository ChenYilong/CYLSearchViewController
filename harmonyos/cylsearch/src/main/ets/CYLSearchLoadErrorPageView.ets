// UNVERIFIED (static, not built): the drawing of `CYLSearchLoadErrorPage`. It uses only placeholder calls that this library already
// makes (`initWithScenario`, `initWithComponents`, `setHandler`, `CYLPlaceholderActions.Retry`) and `CYLPlaceholderScenario.PageLoadFailed`
// / `CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(detail)` named in Index.ets; build it with hvigor before relying on it.
import {
  CYLPlaceholderActions,
  CYLPlaceholderComponent,
  CYLPlaceholderScenario,
  CYLPlaceholderScenarioCatalog,
  CYLPlaceholderStackView,
  CYLPlaceholderStackViewModel
} from 'cyl-table-view-place-holder';
import { CYLSearchLoadErrorPage } from './CYLSearchPageLoad';

/**
 * Hosts the V1 `CYLPlaceholderStackView` inside a V2 component (the pattern of `CYLSearchPlaceholderHost`).
 */
@Component
struct CYLSearchLoadErrorPageHost {
  @State model: CYLPlaceholderStackViewModel = CYLPlaceholderStackViewModel.initWithScenario(
    CYLPlaceholderScenario.PageLoadFailed);

  build() {
    CYLPlaceholderStackView({ model: this.model })
  }
}

/**
 * Draws a `CYLSearchLoadErrorPage` (iOS: the placeholder over the container) while `page.isShowing`: `scenario` (iOS
 * `CYLSearchLoadErrorPage.scenario`, `PageLoadFailed` by default; set it before the failure) with a Retry button that calls
 * `page.retry()`. The page's `failureDescription` goes in as the detail of the failed-load components. Place it over the page
 * in a `Stack` and pass `showing` from the state's change observer (this view draws what it is given).
 */
@ComponentV2
export struct CYLSearchLoadErrorPageView {
  /** The error page to draw. */
  @Require @Param page: CYLSearchLoadErrorPage;
  /** Whether the error page shows now (the host sets it from `page.isShowing` in the state's change observer). */
  @Param showing: boolean = false;
  /** The scenario of a failed load. */
  @Param scenario: CYLPlaceholderScenario = CYLPlaceholderScenario.PageLoadFailed;

  /** Built when the error page starts to show, so the failure description of that failure reaches the placeholder. */
  @Local model: CYLPlaceholderStackViewModel = CYLPlaceholderStackViewModel.initWithScenario(CYLPlaceholderScenario.PageLoadFailed);

  // UNVERIFIED: a new failure while the page is already showing keeps the first failureDescription unless the host sets `showing` to
  // false and true again; whether the observer can fire that way is for the emulator run.
  @Monitor('showing')
  onShowingChanged(): void {
    if (this.showing) {
      this.model = this.makeModel();
    }
  }

  aboutToAppear(): void {
    this.model = this.makeModel();
  }

  private makeModel(): CYLPlaceholderStackViewModel {
    const detail: string | null = this.page.failureDescription;
    const components: CYLPlaceholderComponent[] = CYLPlaceholderScenarioCatalog.componentsForScenario(this.scenario);
    // The failure's own text goes before the last component, the Retry button (iOS `CYLSearchLoadErrorPage.show()`).
    if (detail !== null && detail.length > 0 && components.length > 0) {
      components.splice(components.length - 1, 0, CYLPlaceholderComponent.hintComponentWithText(detail));
    }
    const model: CYLPlaceholderStackViewModel = CYLPlaceholderStackViewModel.initWithComponents(components, null);
    model.setHandler((_: CYLPlaceholderStackViewModel, __: string) => {
      this.page.retry();
    }, CYLPlaceholderActions.Retry);
    return model;
  }

  build() {
    if (this.showing) {
      Column() {
        CYLSearchLoadErrorPageHost({ model: this.model })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('sys.color.ohos_id_color_background'))
    }
  }
}
