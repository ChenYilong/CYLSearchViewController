// The "Bottom search bar" demo (iOS CYLBottomSearchBarDemoViewController): 30 rows filtered by the bar at the bottom,
// whose button before the field reverses their order. Drawn inside the Examples tab, so the bar sits above the tab bar.
const { cylNavigationMetrics } = require('../../components/core/CYLSearchResources');
const { cylBottomSearchBarRoom } = require('../../components/core/cyl-bottom-tab-bar');
const { cylDemoText } = require('../../utils/cyl_demo_text');
const { cylBottomDemoTexts, cylBottomDemoRows } = require('../../utils/cyl_demo_bottom_bar');
const { cylDemoUsesLiquidGlass } = require('../../utils/cyl_demo_appearance');

Component({
  data: { texts: {}, rows: [], inset: 0, bottomInset: 48, restingGap: 16, sideInset: 12, statusBarHeight: 20, navigationBarHeight: 44, backLabel: '' },
  lifetimes: {
    attached() {
      this.query = '';
      this.reversed = false;
      const metrics = cylNavigationMetrics();
      const info = typeof wx !== 'undefined' && wx.getWindowInfo ? wx.getWindowInfo() : {};
      const safeBottom = info.safeArea ? Math.max(0, info.screenHeight - info.safeArea.bottom) : 0;
      const room = cylBottomSearchBarRoom(cylDemoUsesLiquidGlass() ? 'liquidGlass' : 'flatDesign', safeBottom);
      this.setData({
        texts: cylBottomDemoTexts(),
        bottomInset: room.bottomInset, restingGap: room.bottomRestingGap, sideInset: room.bottomSideInset,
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
