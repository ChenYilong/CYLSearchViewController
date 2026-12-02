package com.cyl.search.example

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.os.Build
import android.provider.Settings
import android.view.View
import android.view.animation.LinearInterpolator
import kotlin.math.PI
import kotlin.math.sin

/**
 * One wave (docs/instructions/example-demos.md rule 14): a sine whose length is the view's width, so that moving it by
 * one length repeats without a jump. `baseline` is a share of the height, `amplitude` in dp.
 */
data class CYLDemoWave(
    val baseline: Float,
    val amplitude: Float,
    val periodMillis: Long,
    val movesLeft: Boolean,
    val lightFill: Int,
    val darkFill: Int,
)

/** The two waves of rule 14, in opposite directions. */
val CYL_DEMO_WAVES: List<CYLDemoWave> = listOf(
    CYLDemoWave(0.60f, 22f, 9_000L, movesLeft = true,
        lightFill = Color.argb(89, 255, 255, 255), darkFill = Color.argb(26, 0x00, 0xFF, 0xBC)),
    CYLDemoWave(0.72f, 28f, 14_000L, movesLeft = false,
        lightFill = Color.argb(41, 0x00, 0xFF, 0xBC), darkFill = Color.argb(18, 0x00, 0xFF, 0xBC)),
)

/** The wave's height at `x` after `fraction` (0 to 1) of its period. `amplitude` is in pixels. */
fun cylDemoWaveY(wave: CYLDemoWave, x: Float, width: Float, height: Float, amplitude: Float, fraction: Float): Float {
    val moved = if (wave.movesLeft) fraction else -fraction
    return height * wave.baseline + amplitude * sin(2 * PI * (x / width + moved)).toFloat()
}

/**
 * The backdrop of an example page: the gradient (the view's background) and two waves over it, moved by
 * `ValueAnimator`. With the system's animations removed (reduce motion) and in unit tests the waves stand still.
 */
class CYLGradientWavesView(context: Context) : View(context) {

    companion object {
        /** False under Robolectric: a test must not depend on a running animation. */
        var allowsMotion: Boolean = Build.FINGERPRINT != "robolectric"

        /** The system's "remove animations" setting (a test replaces it). */
        var reducesMotion: (Context) -> Boolean = {
            Settings.Global.getFloat(it.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f) == 0f
        }
    }

    private val night = (context.resources.configuration.uiMode and android.content.res.Configuration.UI_MODE_NIGHT_MASK) ==
        android.content.res.Configuration.UI_MODE_NIGHT_YES
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()
    private val animators = mutableListOf<ValueAnimator>()
    private val fractions = FloatArray(CYL_DEMO_WAVES.size)

    /** True while the waves move. */
    val isMoving: Boolean get() = animators.isNotEmpty()

    init {
        background = cylGradientPageBackground(context)
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        if (width == 0 || height == 0) return
        val density = resources.displayMetrics.density
        val w = width.toFloat()
        val h = height.toFloat()
        val step = 4 * density
        CYL_DEMO_WAVES.forEachIndexed { index, wave ->
            val amplitude = wave.amplitude * density
            path.rewind()
            path.moveTo(0f, h)
            var x = 0f
            while (x < w) {
                path.lineTo(x, cylDemoWaveY(wave, x, w, h, amplitude, fractions[index]))
                x += step
            }
            path.lineTo(w, cylDemoWaveY(wave, w, w, h, amplitude, fractions[index]))
            path.lineTo(w, h)
            path.close()
            paint.color = if (night) wave.darkFill else wave.lightFill
            canvas.drawPath(path, paint)
        }
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        updateMotion()
    }

    override fun onDetachedFromWindow() {
        stop()
        super.onDetachedFromWindow()
    }

    override fun onVisibilityAggregated(isVisible: Boolean) {
        super.onVisibilityAggregated(isVisible)
        if (isVisible) updateMotion() else stop()
    }

    /** Starts or stops the waves, as the setting says now. */
    fun updateMotion() {
        if (!allowsMotion || reducesMotion(context) || !isAttachedToWindow) {
            stop()
            return
        }
        if (isMoving) return
        CYL_DEMO_WAVES.forEachIndexed { index, wave ->
            animators += ValueAnimator.ofFloat(0f, 1f).apply {
                duration = wave.periodMillis
                interpolator = LinearInterpolator()
                repeatCount = ValueAnimator.INFINITE
                addUpdateListener {
                    fractions[index] = it.animatedValue as Float
                    invalidate()
                }
                start()
            }
        }
    }

    private fun stop() {
        animators.forEach { it.cancel() }
        animators.clear()
    }
}
