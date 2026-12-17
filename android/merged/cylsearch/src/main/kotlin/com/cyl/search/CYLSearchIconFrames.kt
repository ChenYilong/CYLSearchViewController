package com.cyl.search

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.content.Context
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.min
import kotlin.math.sin

/**
 * The frames of the static magnifier, played when no engine plays the icon: the glass circles while a page loads, a loop in
 * time (iOS `CYLSearchIconFrames`).
 */
internal object CYLSearchIconFrames {

    const val FRAME_COUNT = 24

    /**
     * The seconds one loop takes.
     */
    const val LOOP_DURATION = 1.2

    // The glyph is drawn at this share of the canvas, so that its circling stays inside the canvas and is not cut.
    private const val GLYPH_SCALE = 0.8f
    private const val ORBIT_RADIUS_SHARE = 0.08f
    private const val FALLBACK_SIZE_PX = 96
    private const val MAX_CACHED = 4
    private val cache = HashMap<String, List<Bitmap>>()

    /**
     * The index of the frame at `phase`, the share of the loop that has run (any value; its fraction counts).
     */
    fun index(phase: Double): Int {
        val fraction = phase - floor(phase)
        return min(FRAME_COUNT - 1, (fraction * FRAME_COUNT).toInt())
    }

    /**
     * The offset of the glyph from the centre at `phase`: one turn of a circle per loop.
     */
    fun offset(phase: Double, radius: Float): Pair<Float, Float> {
        val angle = ((phase - floor(phase)) * 2 * Math.PI).toFloat()
        return Pair(cos(angle) * radius, sin(angle) * radius)
    }

    /**
     * The frame of `base` at `phase`, on a canvas as large as `base` so the icon keeps its size.
     */
    fun image(context: Context, base: Drawable, phase: Double): Drawable {
        val width = if (base.intrinsicWidth > 0) base.intrinsicWidth else FALLBACK_SIZE_PX
        val height = if (base.intrinsicHeight > 0) base.intrinsicHeight else FALLBACK_SIZE_PX
        // The constant state is shared by every drawable of one resource; a drawable without one is keyed by itself.
        val key = "${System.identityHashCode(base.constantState ?: base)}-${width}x$height"
        if (cache.size >= MAX_CACHED && key !in cache) cache.clear()
        val frames = cache.getOrPut(key) {
            // A copy: drawing sets the bounds, which a drawable shared with a view must keep.
            val copy = base.constantState?.newDrawable()?.mutate() ?: base
            val glyphWidth = (width * GLYPH_SCALE).toInt()
            val glyphHeight = (height * GLYPH_SCALE).toInt()
            val radius = min(width, height) * ORBIT_RADIUS_SHARE
            (0 until FRAME_COUNT).map { i ->
                val (dx, dy) = offset(i.toDouble() / FRAME_COUNT, radius)
                val left = ((width - glyphWidth) / 2f + dx).toInt()
                val top = ((height - glyphHeight) / 2f + dy).toInt()
                Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888).also {
                    copy.setBounds(left, top, left + glyphWidth, top + glyphHeight)
                    copy.draw(Canvas(it))
                }
            }
        }
        return BitmapDrawable(context.resources, frames[index(phase)])
    }
}
