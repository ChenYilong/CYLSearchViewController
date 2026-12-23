// The "Bottom search bar" demo (iOS CYLBottomSearchBarDemoViewController): 30 rows filtered by the bar at the bottom,
// whose button before the field reverses their order. Drawn inside the Examples tab, so the bar sits above the tab bar.
const { cylNavigationMetrics } = require('../../components/core/CYLSearchResources');
const { cylDemoText } = require('../../utils/cyl_demo_text');
const { cylBottomDemoTexts, cylBottomDemoRows } = require('../../utils/cyl_demo_bottom_bar');
const { cylDemoUsesLiquidGlass } = require('../../utils/cyl_demo_appearance');

// The custom tab bar's height without the safe area (as pages/search/index.wxss).
const TAB_BAR_HEIGHT = 50;

Component({
  data: { texts: {}, rows: [], inset: 0, bottomInset: TAB_BAR_HEIGHT, restingGap: 16, sideInset: 12, statusBarHeight: 20, navigationBarHeight: 44, backLabel: '' },
  lifetimes: {
    attached() {
      this.query = '';
      this.reversed = false;
      const metrics = cylNavigationMetrics();
      const info = typeof wx !== 'undefined' && wx.getWindowInfo ? wx.getWindowInfo() : {};
      const safeBottom = info.safeArea ? Math.max(0, info.screenHeight - info.safeArea.bottom) : 0;
      // CYLTabBarController's Liquid Glass capsule: 21px from the sides, 62px high, inside the safe area.
      const glass = cylDemoUsesLiquidGlass();
      this.setData({
        texts: cylBottomDemoTexts(),
        bottomInset: glass ? Math.max(8, safeBottom - 13) + 62 : TAB_BAR_HEIGHT + safeBottom,
        restingGap: glass ? 21 : 16, sideInset: glass ? 21 : 12,
        statusBarHeight: metrics.statusBarHeight, navigationBarHeight: metrics.navigationBarHeight,
        backLabel: cylDemoText('search.back'),
      });
      this.reload();
    },
  },
  methods: {
    reload() {
      this.setData({ rows: cylBottomDemoRows(this.data.texts.row, this.query, this.reversed) });
    },
    onTextChange(event) {
      this.query = event.detail.text;
      this.reload();
    },
    onCancel() {
      this.query = '';
      this.reload();
    },
    onReverse() {
      this.reversed = !this.reversed;
      this.reload();
    },
    onInset(event) {
      this.setData({ inset: event.detail.inset });
    },
    onBack() {
      this.triggerEvent('close');
    },
  },
});
