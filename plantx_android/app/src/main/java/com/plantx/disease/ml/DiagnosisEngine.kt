package com.plantx.disease.ml

import android.graphics.Bitmap
import com.plantx.disease.domain.model.DetectionResult
import com.plantx.disease.domain.model.KnowledgeBase
import com.plantx.disease.domain.model.Prediction
import com.plantx.disease.domain.model.Severity
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class DiagnosisEngine @Inject constructor(
    private val classifier: PlantDiseaseClassifier,
    private val gradCAM: GradCAMHelper,
    private val severity: SeverityEstimator,
) {
    suspend fun diagnose(bitmap: Bitmap): DetectionResult {
        // 1. Classify
        val result = classifier.classify(bitmap)
        val isHealthy = result.className.lowercase().contains("healthy")

        // 2. Severity
        val sev = severity.estimate(bitmap, isHealthy, result.confidence)

        // 3. Grad-CAM (only for disease, skip for healthy)
        val gradCamBitmap = if (!isHealthy && result.confidence > 40f) {
            try { gradCAM.generateHeatmap(bitmap, result.classIndex, result.allScores) }
            catch (_: Exception) { null }
        } else null

        // 4. Knowledge
        val knowledge = KnowledgeBase.get(result.className)

        // 5. Confidence gate
        val finalSeverity = when {
            result.confidence < 40f -> Severity.UNKNOWN
            isHealthy               -> Severity.HEALTHY
            else                    -> sev.severity
        }

        return DetectionResult(
            className        = result.className,
            confidence       = result.confidence,
            severity         = finalSeverity,
            infectionPercent = sev.infectionPercent,
            isHealthy        = isHealthy,
            gradCamBitmap    = gradCamBitmap,
            segmentedBitmap  = null,
            knowledge        = knowledge,
            topPredictions   = result.topPredictions.map { Prediction(it.first, it.second) },
        )
    }
}
