package com.cyl.search

import com.cyl.animateditem.CYLAnimationEngines

/**
 * The animation engines that can play the animated search icon, by the type names of CYLAnimatedItem (iOS
 * `CYLSearchIconEngines`). An engine is in the app when the app adds its animation library (the core adds none).
 */
object CYLSearchIconEngines {

    /**
     * The Lottie engine (a `.json` or `.lottie` file).
     */
    @JvmField val lottie: String = "Lottie"

    /**
     * The GIF engine.
     */
    @JvmField val gif: String = "GIF"

    /**
     * The Rive engine (`CYLSearchIcon.riv`: artboard `SEARCH`, state machine `SEARCH_Interactivity`, input `active`).
     */
    @JvmField val rive: String = "Rive"

    /**
     * The PAG engine.
     */
    @JvmField val pag: String = "PAG"

    /**
     * The SVGA engine.
     */
    @JvmField val svga: String = "SVGA"

    /**
     * Every engine type, in the order the bar prefers one when the app names none and only one is in the build.
     */
    @JvmField
    val all: List<String> = listOf(lottie, gif, rive, pag, svga)

    /**
     * The engines the app loaded: those whose animation library is in the app (`CYLAnimationEngines.isAvailable`); GIF is
     * decoded by the platform, so it is always in the list.
     */
    @JvmStatic
    val available: List<String>
        get() = all.filter { CYLAnimationEngines.isAvailable(it) }

    /**
     * What the bar plays with: `preferred` when it is loaded; else the only engine besides GIF (GIF is built in, not a
     * loaded library, so it plays only when named); else null (none, or several and none named).
     */
    @JvmStatic
    fun resolve(preferred: String?, available: List<String>): String? {
        if (!preferred.isNullOrEmpty()) {
            return available.firstOrNull { it.equals(preferred, ignoreCase = true) }
        }
        val loaded = available.filter { !it.equals(gif, ignoreCase = true) }
        return loaded.singleOrNull()
    }
}
