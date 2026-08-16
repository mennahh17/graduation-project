package com.plantx.disease.presentation.ui.result

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.repository.ScanRepository
import com.plantx.disease.domain.model.*
import com.plantx.disease.ml.DiagnosisEngine
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

data class ResultData(
    val result: DetectionResult,
    val imageBitmap: Bitmap?,
    val gradCamBitmap: Bitmap?,
)

@HiltViewModel
class ResultViewModel @Inject constructor(
    private val scanRepo: ScanRepository,
    private val engine: DiagnosisEngine,
) : ViewModel() {

    private val _state = MutableStateFlow<UiState<ResultData>>(UiState.Loading)
    val state: StateFlow<UiState<ResultData>> = _state

    // In-memory cache of recent results keyed by scanId
    companion object {
        val resultCache = mutableMapOf<String, ResultData>()
    }

    fun load(scanId: String) {
        viewModelScope.launch {
            _state.value = UiState.Loading
            // Check in-memory cache first (populated right after scan)
            val cached = resultCache[scanId]
            if (cached != null) {
                _state.value = UiState.Success(cached)
                return@launch
            }
            // Otherwise load from Firestore history
            try {
                val scans = scanRepo.getScansFlow().first()
                val record = scans.find { it.id == scanId }
                    ?: throw IllegalStateException("Scan not found")

                val knowledge = KnowledgeBase.get(record.diseaseName)
                val severity = try { Severity.valueOf(record.severity) } catch (_: Exception) { Severity.UNKNOWN }

                val result = DetectionResult(
                    className        = record.diseaseName,
                    confidence       = record.confidence,
                    severity         = severity,
                    infectionPercent = 0f,
                    isHealthy        = record.isHealthy,
                    gradCamBitmap    = null,
                    segmentedBitmap  = null,
                    knowledge        = knowledge,
                    topPredictions   = emptyList(),
                )
                _state.value = UiState.Success(ResultData(result, null, null))
            } catch (e: Exception) {
                _state.value = UiState.Error(e.message ?: "Failed to load result")
            }
        }
    }
}
