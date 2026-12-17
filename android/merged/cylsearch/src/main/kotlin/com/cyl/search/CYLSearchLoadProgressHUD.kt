package com.cyl.search

import android.view.ViewGroup
import com.cyl.placeholder.CYLPlaceholderHUD
import com.cyl.placeholder.CYLPlaceholderHUDProgressStyle

/**
 * Shows the load of a page as a thin bar along the top edge of `container` (the view that wraps the web page): it fills with
 * the state's progress while a page loads and ends when the page finishes, fails or is left. It follows the state as one
 * observer, next to the search icon of `CYLSearchBarView.bindLoadState` (iOS `CYLSearchLoadProgressHUD`).
 */
class CYLSearchLoadProgressHUD(state: CYLSearchPageLoadState, container: ViewGroup) {

    /**
     * The HUD that draws the bar (`progressStyle` is `TopBar`): set its `topBarHeight` to restyle it.
     */
    val hud: CYLPlaceholderHUD = CYLPlaceholderHUD(container.context, container).apply {
        progressStyle = CYLPlaceholderHUDProgressStyle.TopBar
    }

    private var state: CYLSearchPageLoadState? = state
    private var token: Any? = state.addChangeObserver { follow(it) }

    init {
        follow(state)
    }

    // A page that loads shows the bar at its progress; every other phase (finished, failed, left) lets it end.
    private fun follow(state: CYLSearchPageLoadState) {
        if (state.phase == CYLSearchPageLoadPhase.Loading && !state.isRefreshing) {
            hud.showProgress(state.progress)
        } else {
            hud.dismiss()
        }
    }

    /**
     * Stops following the state and ends the bar.
     */
    fun stop() {
        token?.let { state?.removeChangeObserver(it) }
        token = null
        state = null
        hud.dismiss()
    }
}
