package com.cyl.search.example

import android.widget.FrameLayout
import androidx.appcompat.app.AppCompatActivity
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf

/** Rule 14 of docs/instructions/example-demos.md: the two waves, and when they stand still. */
@RunWith(RobolectricTestRunner::class)
class CYLGradientWavesViewTest {

    private val allowed = CYLGradientWavesView.allowsMotion
    private val reduces = CYLGradientWavesView.reducesMotion

    @After
    fun restore() {
        CYLGradientWavesView.allowsMotion = allowed
        CYLGradientWavesView.reducesMotion = reduces
    }

    private fun attached(): CYLGradientWavesView {
        val activity = Robolectric.buildActivity(AppCompatActivity::class.java).setup().get()
        val view = CYLGradientWavesView(activity)
        activity.setContentView(FrameLayout(activity).apply { addView(view) })
        shadowOf(android.os.Looper.getMainLooper()).idleFor(java.time.Duration.ofMillis(10))
        return view
    }

    @Test
    fun theWavesStandStillInUnitTestsAndWithReduceMotion() {
        assertFalse("unit tests keep the waves still", CYLGradientWavesView.allowsMotion)
        assertFalse(attached().isMoving)
        CYLGradientWavesView.allowsMotion = true
        CYLGradientWavesView.reducesMotion = { true }
        assertFalse(attached().isMoving)
        CYLGradientWavesView.reducesMotion = { false }
        val view = attached()
        view.updateMotion()
        assertTrue(view.isMoving)
        CYLGradientWavesView.reducesMotion = { true }
        view.updateMotion()
        assertFalse(view.isMoving)
    }

    @Test
    fun eachWaveRepeatsWithoutAJumpAndTheTwoMoveInOppositeDirections() {
        val (first, second) = CYL_DEMO_WAVES
        assertEquals(listOf(9_000L, 14_000L), CYL_DEMO_WAVES.map { it.periodMillis })
        for (wave in CYL_DEMO_WAVES) {
            val start = cylDemoWaveY(wave, 30f, 400f, 800f, 22f, 0f)
            assertEquals(start, cylDemoWaveY(wave, 30f, 400f, 800f, 22f, 1f), 0.01f)
            assertEquals(start, cylDemoWaveY(wave, 430f, 400f, 800f, 22f, 0f), 0.01f)
        }
        // A quarter period later the first wave shows what was a quarter length to the right: it moved left.
        assertEquals(cylDemoWaveY(first, 130f, 400f, 800f, 22f, 0f), cylDemoWaveY(first, 30f, 400f, 800f, 22f, 0.25f), 0.01f)
        assertEquals(cylDemoWaveY(second, 30f, 400f, 800f, 28f, 0f), cylDemoWaveY(second, 130f, 400f, 800f, 28f, 0.25f), 0.01f)
    }
}
