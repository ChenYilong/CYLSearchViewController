package com.cyl.search

/**
 * Where the load of a page stands (`CYLSearchPageLoadState.phase`).
 */
enum class CYLSearchPageLoadPhase {
    /**
     * No page: nothing was loaded yet, or the page was left.
     */
    Idle,

    /**
     * A page is loading.
     */
    Loading,

    /**
     * The page finished loading.
     */
    Finished,

    /**
     * The page could not be loaded.
     */
    Failed,
}

/**
 * The state machine of a page load, without views: `CYLSearchPageLoadCoordinator` feeds it the events of a page and shows
 * what it says. Read it through `CYLSearchPageLoadCoordinator.state`; only the coordinator changes it.
 */
class CYLSearchPageLoadState internal constructor() {

    /**
     * Where the load stands.
     */
    var phase: CYLSearchPageLoadPhase = CYLSearchPageLoadPhase.Idle
        private set(value) {
            val changed = field != value
            field = value
            if (changed) notifyObservers()
        }

    private val observers = mutableListOf<Pair<Any, (CYLSearchPageLoadState) -> Unit>>()

    /**
     * Calls `handler`, on the thread of the event, after `phase` or `progress` changed, or a second failure replaced the text or address. Any number of observers (the search
     * icon of `CYLSearchBarView.bindLoadState`, a progress bar of the page container); keep the token and pass it to
     * `removeChangeObserver`.
     */
    fun addChangeObserver(handler: (CYLSearchPageLoadState) -> Unit): Any {
        val token = Any()
        observers.add(token to handler)
        return token
    }

    /**
     * Stops the calls of the observer that `addChangeObserver` returned `token` for.
     */
    fun removeChangeObserver(token: Any) {
        observers.removeAll { it.first === token }
    }

    private fun notifyObservers() {
        // A copy: an observer may add or remove observers while it is called.
        observers.toList().forEach { it.second(this) }
    }

    /**
     * The address of the page that loads, is shown or failed; null before the first page and after the page was left.
     */
    var url: String? = null
        private set

    /**
     * The load progress, 0 to 1.
     */
    var progress: Float = 0f
        private set(value) {
            val changed = field != value
            field = value
            if (changed) notifyObservers()
        }

    /**
     * The description of the failure while `phase` is `Failed`, else null.
     */
    var failureDescription: String? = null
        private set

    /**
     * True from a pull to refresh until the page finishes, fails or is left.
     */
    var isRefreshing: Boolean = false
        private set

    /**
     * Whether the field shows its stop button: a page is loading.
     */
    val isLoading: Boolean
        get() = phase == CYLSearchPageLoadPhase.Loading

    /**
     * Whether the progress shows: a page is loading, is not at the end yet, and no pull to refresh shows its own indicator.
     */
    val showsProgress: Boolean
        get() = phase == CYLSearchPageLoadPhase.Loading && !isRefreshing && progress < 1f

    /**
     * Whether the error page shows.
     */
    val showsFailure: Boolean
        get() = phase == CYLSearchPageLoadPhase.Failed

    // Whether the start of the load that runs was reported. A web view can report a failure (an HTTP error arrives with
    // the response's headers) or progress before the start of the page (reported when the response is committed).
    private var startReported = false

    // The address whose failure arrived before its start: that start keeps the error page.
    private var failedBeforeStart: String? = null

    internal fun pageStarted(url: String?) {
        val keepsFailure = phase == CYLSearchPageLoadPhase.Failed && url != null && url == failedBeforeStart
        failedBeforeStart = null
        startReported = true
        if (keepsFailure) return
        // Progress that arrived before the start belongs to this load.
        if (phase != CYLSearchPageLoadPhase.Loading) progress = 0f
        phase = CYLSearchPageLoadPhase.Loading
        failureDescription = null
        if (url != null) this.url = url
    }

    internal fun progressChanged(progress: Float) {
        if (phase == CYLSearchPageLoadPhase.Failed) return
        val value = if (progress.isNaN()) 0f else progress.coerceIn(0f, 1f)
        if (value < 1f && phase != CYLSearchPageLoadPhase.Loading) {
            // A load whose start was not reported yet.
            phase = CYLSearchPageLoadPhase.Loading
            startReported = false
        }
        if (phase == CYLSearchPageLoadPhase.Loading) this.progress = value
    }

    internal fun pageFinished(url: String?) {
        failedBeforeStart = null
        startReported = false
        isRefreshing = false
        // A web view also reports the end of a load that failed: the error page stays.
        if (phase == CYLSearchPageLoadPhase.Failed) return
        phase = CYLSearchPageLoadPhase.Finished
        progress = 1f
        if (url != null) this.url = url
    }

    internal fun pageFailed(url: String?, description: String?) {
        // A start was reported, but for another address: this failure is of a load whose start is still to come.
        failedBeforeStart = if (startReported && (url == null || url == this.url)) null else url
        startReported = false
        isRefreshing = false
        // The text and the address first: an observer called by the phase change reads both (as on iOS).
        // A second failure changes no phase, so the observers are told here.
        val replaced = phase == CYLSearchPageLoadPhase.Failed && (failureDescription != description || (url != null && url != this.url))
        failureDescription = description
        if (url != null) this.url = url
        phase = CYLSearchPageLoadPhase.Failed
        if (replaced) notifyObservers()
    }

    internal fun pageLeft() {
        phase = CYLSearchPageLoadPhase.Idle
        url = null
        progress = 0f
        failureDescription = null
        isRefreshing = false
        startReported = false
        failedBeforeStart = null
    }

    internal fun addressChanged(url: String?) {
        if (url != null) this.url = url
    }

    internal fun refreshStarted() {
        isRefreshing = true
        failedBeforeStart = null
    }

    internal fun retryStarted() {
        phase = CYLSearchPageLoadPhase.Loading
        progress = 0f
        failureDescription = null
        failedBeforeStart = null
        startReported = false
    }
}
