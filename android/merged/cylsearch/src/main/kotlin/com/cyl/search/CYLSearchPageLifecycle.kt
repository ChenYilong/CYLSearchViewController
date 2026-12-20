package com.cyl.search

import android.os.Handler
import android.os.Looper
import java.lang.ref.PhantomReference
import java.lang.ref.ReferenceQueue
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

/**
 * UNVERIFIED (static, not compiled).
 *
 * Runs a teardown when a page object (a web view, a fragment) is garbage collected: remove its listeners and handlers there
 * (iOS `CYLSearchPageLifecycle`). The watcher thread is a daemon; the teardown itself runs on the main thread (a `Handler` of
 * the main looper) after the collection, so it may touch views, not at once as on iOS, and not at all when the process ends
 * first. An exception of a teardown is caught and never stops the watcher. It must not capture the page itself.
 */
object CYLSearchPageLifecycle {
    private val queue = ReferenceQueue<Any>()
    private val nextIdentifier = AtomicLong(1)
    private val pending = ConcurrentHashMap<Long, Pair<PhantomReference<Any>, () -> Unit>>()

    @Volatile
    private var watcher: Thread? = null

    /**
     * Calls `teardown` once after `page` is collected; returns the identifier for `cancelTeardown`.
     */
    @Synchronized
    fun onPageDealloc(page: Any, teardown: () -> Unit): Long {
        val identifier = nextIdentifier.getAndIncrement()
        pending[identifier] = PhantomReference(page, queue) to teardown
        if (watcher == null) {
            watcher = Thread {
                val main = Handler(Looper.getMainLooper())
                while (true) {
                    val reference = queue.remove()
                    val identifier = pending.entries.firstOrNull { it.value.first === reference }?.key ?: continue
                    // A failing teardown must not end the watcher: `watcher` is never restarted.
                    main.post { runCatching { runPending(identifier) } }
                }
            }.also { it.isDaemon = true; it.start() }
        }
        return identifier
    }

    /**
     * Cancels the teardown that `onPageDealloc` returned `identifier` for; false when it already ran or was cancelled.
     */
    fun cancelTeardown(page: Any, identifier: Long): Boolean = pending.remove(identifier) != null

    /**
     * The watcher's callback: runs the teardown of `identifier` if it is still pending, at most once.
     */
    fun runPending(identifier: Long): Boolean {
        val entry = pending.remove(identifier) ?: return false
        entry.second()
        return true
    }
}
