package com.plantx.disease.domain.model

import android.graphics.Bitmap

// ── Disease Detection ──────────────────────────────────────────────────────────
data class DetectionResult(
    val className: String,
    val confidence: Float,          // 0-100
    val severity: Severity,
    val infectionPercent: Float,    // 0-100
    val isHealthy: Boolean,
    val gradCamBitmap: Bitmap?,
    val segmentedBitmap: Bitmap?,
    val knowledge: DiseaseKnowledge,
    val topPredictions: List<Prediction>,
)

data class Prediction(
    val className: String,
    val confidence: Float,
)

enum class Severity(val label: String, val arabicLabel: String, val color: Long) {
    HEALTHY  ("Healthy",  "صحية",   0xFF4CAF50),
    MILD     ("Mild",     "خفيفة",  0xFFFFC107),
    MODERATE ("Moderate", "متوسطة", 0xFFFF9800),
    SEVERE   ("Severe",   "شديدة",  0xFFF44336),
    UNKNOWN  ("Unknown",  "غير معروف", 0xFF9E9E9E),
}

// ── Disease Knowledge Base ─────────────────────────────────────────────────────
data class DiseaseKnowledge(
    val diseaseName: String,
    val arabicName: String,
    val plantName: String,
    val arabicPlantName: String,
    val description: String,
    val arabicDescription: String,
    val symptoms: List<String>,
    val arabicSymptoms: List<String>,
    val causes: List<String>,
    val arabicCauses: List<String>,
    val prevention: List<String>,
    val arabicPrevention: List<String>,
    val treatment: List<String>,
    val arabicTreatment: List<String>,
    val bestPractices: List<String>,
    val arabicBestPractices: List<String>,
)

// ── Scan History ───────────────────────────────────────────────────────────────
data class ScanRecord(
    val id: String = "",
    val userId: String = "",
    val imageUrl: String = "",
    val localImagePath: String = "",
    val plantName: String = "",
    val diseaseName: String = "",
    val confidence: Float = 0f,
    val severity: String = Severity.UNKNOWN.name,
    val isHealthy: Boolean = false,
    val timestamp: Long = System.currentTimeMillis(),
    val note: String = "",
)

// ── Auth ───────────────────────────────────────────────────────────────────────
data class User(
    val uid: String = "",
    val name: String = "",
    val email: String = "",
    val photoUrl: String = "",
    val totalScans: Int = 0,
    val healthyScans: Int = 0,
    val diseasedScans: Int = 0,
    val createdAt: Long = System.currentTimeMillis(),
)

// ── Chat ───────────────────────────────────────────────────────────────────────
data class ChatMessage(
    val id: String,
    val content: String,
    val isFromUser: Boolean,
    val timestamp: Long = System.currentTimeMillis(),
)

// ── UI State wrappers ──────────────────────────────────────────────────────────
sealed class UiState<out T> {
    object Idle    : UiState<Nothing>()
    object Loading : UiState<Nothing>()
    data class Success<T>(val data: T) : UiState<T>()
    data class Error(val message: String) : UiState<Nothing>()
}
