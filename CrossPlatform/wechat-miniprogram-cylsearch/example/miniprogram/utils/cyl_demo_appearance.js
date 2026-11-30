// The example's look (docs/instructions/example-demos.md, "Liquid Glass first", iOS CYLDemoAppearance): Liquid Glass
// unless the style button on the Examples page chose the flat style. The choice is kept in storage.
const { CYLSearchTagListStyle } = require('../components/core/CYLSearchTagListStyle');

const CYL_DEMO_FLAT_STYLE_KEY = 'CYLDemoFlatStyle';

function cylDemoUsesLiquidGlass() {
  try {
    // Without `wx` (node tests) the switch was never touched.
    return typeof wx === 'undefined' || !wx.getStorageSync(CYL_DEMO_FLAT_STYLE_KEY);
  } catch (error) {
    return true;
  }
}

/** The name CYLSearchTagListStyle.applyBackgroundStyle and a style's backgroundStyle take. */
function cylDemoTagListStyle() {
  return cylDemoUsesLiquidGlass() ? 'liquidGlass' : 'flat';
}

/** CYLTabBarControllerStyleType of cyl-tab-bar. */
function cylDemoTabBarStyle() {
  return cylDemoUsesLiquidGlass() ? 'liquidGlass' : 'flatDesign';
}

/** Hands the look to the core's own tag lists (suggestions as tags). */
function cylLoadDemoLook() {
  CYLSearchTagListStyle.tagBackgroundStyle = cylDemoTagListStyle();
}

/** The one switch: keeps the choice and applies it. The caller rebuilds the pages. */
function cylSetDemoFlatStyle(flat) {
  wx.setStorageSync(CYL_DEMO_FLAT_STYLE_KEY, Boolean(flat));
  cylLoadDemoLook();
}

module.exports = {
  CYL_DEMO_FLAT_STYLE_KEY, cylDemoUsesLiquidGlass, cylDemoTagListStyle, cylDemoTabBarStyle, cylLoadDemoLook, cylSetDemoFlatStyle,
};
