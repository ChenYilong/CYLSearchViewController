const { CYLSearchResources } = require('../core/CYLSearchResources');

/**
 * UNVERIFIED (static, not run in the WeChat developer tool): the error page of a failed page load (iOS `CYLSearchLoadErrorPage`), drawn over the page.
 */
Component({
  properties: {
    /** UNVERIFIED (static, not run in the WeChat developer tool): whether the page shows (`CYLSearchLoadErrorPage.isShowing`). */
    showing: { type: Boolean, value: false },
    /** UNVERIFIED (static, not run in the WeChat developer tool): the message; empty shows the localized "Something went wrong". */
    message: { type: String, value: '' },
    /** UNVERIFIED (static, not run in the WeChat developer tool): the failure hint under the message (`CYLSearchLoadErrorPage.failureDescription`). */
    hint: { type: String, value: '' },
  },
  data: { defaultMessage: '', retryLabel: '' },
  lifetimes: {
    attached() {
      this.setData({
        defaultMessage: CYLSearchResources.localizedString(undefined, 'placeholder.error'),
        retryLabel: CYLSearchResources.localizedString(undefined, 'search.retry'),
      });
    },
  },
  methods: {
    /** UNVERIFIED (static, not run in the WeChat developer tool): the Retry button was tapped; sends the event `retry`, where the page calls `CYLSearchLoadErrorPage.retry()`. */
    onRetry() {
      this.triggerEvent('retry', {});
    },
  },
});
