// The launch screen, as on iOS (CYLLaunchScreen.storyboard): the 2016 launch picture, then the first tab.
// WeChat's own loading page before it has no project setting.
const LAUNCH_PICTURE_MILLIS = 1000;

Page({
  onReady() {
    this.timer = setTimeout(() => wx.switchTab({ url: '/pages/search/index' }), LAUNCH_PICTURE_MILLIS);
  },
  onUnload() {
    clearTimeout(this.timer);
  },
});
