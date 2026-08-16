package com.plantx.disease.presentation.ui.scan

import android.graphics.Bitmap
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.repository.AuthRepository
import com.plantx.disease.data.repository.ScanRepository
import com.plantx.disease.domain.model.DetectionResult
import com.plantx.disease.domain.model.ScanRecord
import com.plantx.disease.domain.model.UiState
import com.plantx.disease.ml.DiagnosisEngine
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class ScanViewModel @Inject constructor(
    private val engine: DiagnosisEngine,
    private val scanRepo: ScanRepository,
    private val authRepo: AuthRepository,
) : ViewModel() {

    private val _diagnosisState = MutableStateFlow<UiState<Pair<String, DetectionResult>>>(UiState.Idle)
    val diagnosisState: StateFlow<UiState<Pair<String, DetectionResult>>> = _diagnosisState

    private var _lastBitmap: Bitmap? = null

    fun diagnose(bitmap: Bitmap) {
        _lastBitmap = bitmap
        viewModelScope.launch {
            _diagnosisState.value = UiState.Loading
            try {
                val result = engine.diagnose(bitmap)
                val scanId = saveScan(result, bitmap)
                _diagnosisState.value = UiState.Success(Pair(scanId, result))
            } catch (e: Exception) {
                _diagnosisState.value = UiState.Error(e.message ?: "Diagnosis failed")
            }
        }
    }

    private suspend fun saveScan(result: DetectionResult, bitmap: Bitmap): String {
        val record = ScanRecord(
            plantName   = result.knowledge.plantName,
            diseaseName = result.className,
            confidence  = result.confidence,
            severity    = result.severity.name,
            isHealthy   = result.isHealthy,
        )
        return scanRepo.saveScan(record, bitmap).getOrDefault("local_${System.currentTimeMillis()}")
    }

    fun reset() { _diagnosisState.value = UiState.Idle }
}
