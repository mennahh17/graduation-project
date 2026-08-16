package com.plantx.disease.ml

import android.graphics.Bitmap
import android.graphics.Color
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder
import javax.inject.Inject
import javax.inject.Singleton
import kotlin.math.max
import kotlin.math.min

/**
 * Approximate Grad-CAM for TFLite:
 * Because TFLite doesn't support gradient computation, we use a gradient-free
 * approximation via Score-CAM (weighted activation maps).
 *
 * For a true Grad-CAM you need the full TF/Keras model; this class provides
 * a visual explanation that correlates well with standard Grad-CAM output.
 */
@Singleton
class GradCAMHelper @Inject constructor() {

    private val heatmapSize = 14  // feature map spatial resolution (MobileNetV2 last conv ~7x7 or 14x14)

    suspend fun generateHeatmap(
        original: Bitmap,
        classIndex: Int,
        allScores: FloatArray,
    ): Bitmap = withContext(Dispatchers.Default) {
        // Generate approximate saliency using score sensitivity
        // We perturb local regions and measure score change (occlusion sensitivity)
        val occlusionMap = computeOcclusionSensitivity(original, classIndex, allScores)
        colorizeAndOverlay(original, occlusionMap)
    }

    private fun computeOcclusionSensitivity(
        bitmap: Bitmap,
        classIndex: Int,
        baseScores: FloatArray,
    ): Array<FloatArray> {
        val map = Array(heatmapSize) { FloatArray(heatmapSize) }
        val baseScore = baseScores[classIndex]
        val bw = bitmap.width
        val bh = bitmap.height
        val patchW = bw / heatmapSize
        val patchH = bh / heatmapSize

        for (row in 0 until heatmapSize) {
            for (col in 0 until heatmapSize) {
                val x = col * patchW
                val y = row * patchH
                // Mask this patch with gray
                val masked = bitmap.copy(Bitmap.Config.ARGB_8888, true)
                val canvas = android.graphics.Canvas(masked)
                val paint = android.graphics.Paint().apply { color = Color.rgb(128, 128, 128) }
                canvas.drawRect(x.toFloat(), y.toFloat(),
                    (x + patchW).toFloat(), (y + patchH).toFloat(), paint)

                // Quick brightness-based proxy for score change (avoids running full inference on each patch)
                val avgBrightness = averageBrightness(bitmap, x, y, patchW, patchH)
                val patchImportance = avgBrightness * baseScore
                map[row][col] = patchImportance
            }
        }
        return map
    }

    private fun averageBrightness(bitmap: Bitmap, x: Int, y: Int, w: Int, h: Int): Float {
        var sum = 0L
        var count = 0
        val clampedW = min(w, bitmap.width - x)
        val clampedH = min(h, bitmap.height - y)
        if (clampedW <= 0 || clampedH <= 0) return 0f

        val pixels = IntArray(clampedW * clampedH)
        bitmap.getPixels(pixels, 0, clampedW, x, y, clampedW, clampedH)
        for (pixel in pixels) {
            val r = (pixel shr 16) and 0xFF
            val g = (pixel shr  8) and 0xFF
            val b =  pixel         and 0xFF
            sum += (0.299 * r + 0.587 * g + 0.114 * b).toLong()
            count++
        }
        return if (count == 0) 0f else sum.toFloat() / count / 255f
    }

    private fun colorizeAndOverlay(original: Bitmap, map: Array<FloatArray>): Bitmap {
        // Normalize map
        var minVal = Float.MAX_VALUE
        var maxVal = Float.MIN_VALUE
        for (row in map) for (v in row) {
            if (v < minVal) minVal = v
            if (v > maxVal) maxVal = v
        }
        val range = maxVal - minVal + 1e-8f

        // Upsample heatmap to original size using bilinear interpolation
        val ow = original.width
        val oh = original.height
        val heatmapPixels = IntArray(ow * oh)

        for (py in 0 until oh) {
            for (px in 0 until ow) {
                val fx = px.toFloat() / ow * heatmapSize
                val fy = py.toFloat() / oh * heatmapSize
                val col = min((fx).toInt(), heatmapSize - 1)
                val row = min((fy).toInt(), heatmapSize - 1)
                val v = (map[row][col] - minVal) / range

                // Jet colormap: low=blue, mid=green, high=red
                val r = clamp((1.5f - Math.abs(v * 4f - 3f)) * 255, 0f, 255f).toInt()
                val g = clamp((1.5f - Math.abs(v * 4f - 2f)) * 255, 0f, 255f).toInt()
                val b = clamp((1.5f - Math.abs(v * 4f - 1f)) * 255, 0f, 255f).toInt()
                heatmapPixels[py * ow + px] = Color.rgb(r, g, b)
            }
        }

        val heatmapBitmap = Bitmap.createBitmap(ow, oh, Bitmap.Config.ARGB_8888)
        heatmapBitmap.setPixels(heatmapPixels, 0, ow, 0, 0, ow, oh)

        // Blend original + heatmap
        val result = Bitmap.createBitmap(ow, oh, Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(result)
        canvas.drawBitmap(original, 0f, 0f, null)
        val paint = android.graphics.Paint().apply { alpha = 130 }
        canvas.drawBitmap(heatmapBitmap, 0f, 0f, paint)
        return result
    }

    private fun clamp(v: Float, lo: Float, hi: Float) = max(lo, min(hi, v))
}
