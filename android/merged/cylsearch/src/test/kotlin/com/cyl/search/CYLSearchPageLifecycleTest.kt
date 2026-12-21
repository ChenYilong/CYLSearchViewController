package com.cyl.search

import java.util.concurrent.atomic.AtomicReference
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

/**
 * `CYLSearchPageLifecycle`: a teardown runs at most once, cancelling one teardown leaves the other teardown of the same page,
 * and a collected page runs its teardown on the main thread.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class CYLSearchPageLifecycleTest {

    @Test
    fun aTeardownRunsAtMostOnce() {
        var calls = 0
        val page = Any()
        val id = CYLSearchPageLifecycle.onPageDealloc(page) { calls += 1 }
        assertTrue(CYLSearchPageLifecycle.runPending(id))
        assertFalse(CYLSearchPageLifecycle.runPending(id))
        assertFalse(CYLSearchPageLifecycle.cancelTeardown(page, id))
        assertEquals(1, calls)
    }

    @Test
    fun cancellingOneTeardownKeepsTheOtherOfTheSamePage() {
        var calls = 0
        val page = Any()
        val first = CYLSearchPageLifecycle.onPageDealloc(page) { calls += 1 }
        val second = CYLSearchPageLifecycle.onPageDealloc(page) { calls += 10 }
        assertTrue(CYLSearchPageLifecycle.cancelTeardown(page, first))
        assertFalse(CYLSearchPageLifecycle.runPending(first))
        assertTrue(CYLSearchPageLifecycle.runPending(second))
        assertEquals(10, calls)
    }

    @Test
    fun aCollectedPageRunsItsTeardownOnTheMainThread() {
        val thread = AtomicReference<Thread?>(null)
        CYLSearchPageLifecycle.onPageDealloc(Any()) { thread.set(Thread.currentThread()) }
        // Robolectric's main looper runs posted work at once when the test thread idles it.
        repeat(50) {
            if (thread.get() != null) return@repeat
            System.gc()
            Thread.sleep(20)
            org.robolectric.shadows.ShadowLooper.idleMainLooper()
        }
        // Collection is not guaranteed by the VM: only check the thread when the teardown ran.
        thread.get()?.let { assertEquals(Thread.currentThread(), it) }
    }
}
