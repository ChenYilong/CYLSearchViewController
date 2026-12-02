package com.cyl.search.example

import android.content.Context
import android.graphics.Color
import com.cyl.classifymenu.CYLTagBackgroundStyle
import com.cyl.search.CYLSearchTagListStyle
import com.cyl.tabbar.CYLEnums

/**
 * The example's look (docs/instructions/example-demos.md, "Liquid Glass first", iOS `CYLDemoAppearance`): Liquid Glass
 * unless the style button on the Examples page (or Discover's style switch, the same one) chose the flat style.
 */
object CYLDemoAppearance {

    /** The preference behind the switch; unset means Liquid Glass. */
    const val FLAT_STYLE_KEY = "CYLDemoFlatStyle"
    private const val PREFERENCES = "CYLDemoAppearance"

    private val NAVY = Color.rgb(0x00, 0x03, 0x3F)
    private val MINT = Color.rgb(0x00, 0xFF, 0xBC)

    /** The look in use, read from the preference by [load]. */
    var usesLiquidGlass: Boolean = true
        private set

    /** The name `CYLSearchTagListStyle.applyBackgroundStyle` takes. */
    val tagListStyle: String get() = if (usesLiquidGlass) "liquidGlass" else "flat"

    /** CYLTabBarController's tab bar style. */
    val tabBarStyle: CYLEnums.CYLTabBarStyleType
        get() = if (usesLiquidGlass) CYLEnums.CYLTabBarStyleType.LiquidGlass else CYLEnums.CYLTabBarStyleType.FlatDesign

    /** Reads the kept choice and hands it to the core's own tag lists (suggestions as tags). */
    fun load(context: Context) {
        usesLiquidGlass = !context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).getBoolean(FLAT_STYLE_KEY, false)
        CYLSearchTagListStyle.tagBackgroundStyle = CYLSearchTagListStyle.backgroundStyleNamed(tagListStyle)
    }

    /** Keeps the choice and applies it as [load] does. The caller rebuilds the pages. */
    fun setFlat(context: Context, flat: Boolean) {
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).edit().putBoolean(FLAT_STYLE_KEY, flat).apply()
        load(context)
    }

    /**
     * The two colors behind the tab pages, top left to bottom right. Light: both mixed into white. Dark: the navy as it
     * is, to a quarter-lit mint on it (the mapping of the iOS example).
     */
    fun gradientColors(night: Boolean): IntArray = if (night) {
        intArrayOf(NAVY, mix(MINT, 0.35f, NAVY))
    } else {
        intArrayOf(mix(MINT, 0.35f, Color.WHITE), mix(NAVY, 0.28f, Color.WHITE))
    }

    private fun mix(color: Int, share: Float, base: Int): Int {
        fun channel(over: Int, under: Int) = Math.round(over * share + under * (1 - share))
        return Color.rgb(
            channel(Color.red(color), Color.red(base)),
            channel(Color.green(color), Color.green(base)),
            channel(Color.blue(color), Color.blue(base)),
        )
    }
}
