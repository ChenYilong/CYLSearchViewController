// The first-level search bar of a tab page, in the core's default look: `placeholder`, and `pushUrl` (the second-level
// page; by default pages/searchSecond). With `withItems` the camera sits inside the bar, before the core's default search
// button (the Discover tab).
const { cylNavigationMetrics } = require('../../components/core/CYLSearchResources');
const { cylDemoText } = require('../../utils/cyl_demo_text');

const CAMERA_IMAGE = '/assets/discover/camera.viewfinder.svg';

Component({
  properties: {
    placeholder: { type: String, value: '' },
    pushUrl: { type: String, value: '' },
    withItems: { type: Boolean, value: false },
  },
  data: { url: '', fieldHeight: 36, items: [] },
  lifetimes: {
    attached() {
      const p = this.properties;
      this.setData({
        url: p.pushUrl || '/pages/searchSecond/index',
        fieldHeight: cylNavigationMetrics().fieldHeight,
        items: p.withItems ? [
          { style: 'icon', title: cylDemoText('discover.imageSearch'), image: CAMERA_IMAGE, accessibilityIdentifier: 'camera' },
        ] : [],
      });
    },
  },
  methods: {
    // The bar's field was tapped (the items and the core's default search button take their own taps): the core's push.
    onFieldTap() {
      const navigation = this.selectComponent('#nav');
      if (navigation) navigation.firstLevelTapped();
    },
  },
});
