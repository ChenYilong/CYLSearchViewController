package com.cyl.search

import java.lang.ref.PhantomReference
import java.lang.ref.ReferenceQueue
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

/**
 * UNVERIFIED (static, not compiled).
 *
 * Runs a teardown when a page object (a web view, a fragment) is garbage collected: remove its listeners and handlers there
 * (iOS `CYLSearchPageLifecycle`). The teardown runs on a daemon thread after the collection, not at once as on iOS, and not at
 * all when the process ends first. It must not capture the page itself.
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
                while (true) {
                    val reference = queue.remove()
                    pending.entries.firstOrNull { it.value.first === reference }?.let { runPending(it.key) }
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
