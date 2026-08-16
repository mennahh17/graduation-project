package com.plantx.disease.ml

import android.graphics.Bitmap
import android.graphics.Color
import com.plantx.disease.domain.model.Severity
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlin.math.abs

@Singleton
class SeverityEstimator @Inject constructor() {

    /**
     * Estimates disease severity from the classified image.
     * Uses HSV color analysis to detect yellowing, browning, and lesion coverage.
     */
    suspend fun estimate(bitmap: Bitmap, isHealthy: Boolean, confidence: Float): SeverityResult =
        withContext(Dispatchers.Default) {
            if (isHealthy) return@withContext SeverityResult(Severity.HEALTHY, 0f)

            val analysis = analyzePixels(bitmap)
            val infectionPercent = estimateInfectionPercent(analysis)

            val severity = when {
                confidence < 50f           -> Severity.UNKNOWN
                infectionPercent < 10f     -> Severity.MILD
                infectionPercent < 35f     -> Severity.MODERATE
                else                       -> Severity.SEVERE
            }

            SeverityResult(severity, infectionPercent)
        }

    private data class ImageAnalysis(
        val yellowRatio: Float,
        val brownRatio: Float,
        val darkSpotRatio: Float,
        val greenRatio: Float,
        val totalPixels: Int,
    )

    private fun analyzePixels(bitmap: Bitmap): ImageAnalysis {
        val scaled = Bitmap.createScaledBitmap(bitmap, 112, 112, true)
        val pixels = IntArray(112 * 112)
        scaled.getPixels(pixels, 0, 112, 0, 0, 112, 112)

        var yellow = 0; var brown = 0; var dark = 0; var green = 0

        for (pixel in pixels) {
            val r = Color.red(pixel).toFloat()
            val g = Color.green(pixel).toFloat()
            val b = Color.blue(pixel).toFloat()
            val brightness = (r + g + b) / 3f

            when {
                // Yellow pixels: high R, high G, low B
                r > 150 && g > 130 && b < 80 && r > b + 60  -> yellow++
                // Brown pixels: moderate R, low G, low B
                r > 100 && g < 90  && b < 80 && r > g + 20  -> brown++
                // Dark spots: very low brightness
                brightness < 60                               -> dark++
                // Green (healthy)
                g > r + 15 && g > b + 10 && g > 80           -> green++
            }
        }

        val total = pixels.size
        return ImageAnalysis(
            yellowRatio   = yellow.toFloat() / total,
            brownRatio    = brown.toFloat()  / total,
            darkSpotRatio = dark.toFloat()   / total,
            greenRatio    = green.toFloat()  / total,
            totalPixels   = total,
        )
    }

    private fun estimateInfectionPercent(analysis: ImageAnalysis): Float {
        val infected = analysis.yellowRatio + analysis.brownRatio + analysis.darkSpotRatio
        return (infected * 100f).coerceIn(0f, 100f)
    }
}

data class SeverityResult(
    val severity: Severity,
    val infectionPercent: Float,
)
