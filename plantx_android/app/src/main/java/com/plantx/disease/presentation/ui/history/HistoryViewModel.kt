package com.plantx.disease.presentation.ui.history

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.repository.ScanRepository
import com.plantx.disease.domain.model.ScanRecord
import com.plantx.disease.domain.model.UiState
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class HistoryViewModel @Inject constructor(private val scanRepo: ScanRepository) : ViewModel() {

    private val _state = MutableStateFlow<UiState<List<ScanRecord>>>(UiState.Loading)
    val state: StateFlow<UiState<List<ScanRecord>>> = _state

    init { load() }

    private fun load() {
        viewModelScope.launch {
            _state.value = UiState.Loading
            scanRepo.getScansFlow()
                .catch { e -> _state.value = UiState.Error(e.message ?: "Failed to load") }
                .collect { _state.value = UiState.Success(it) }
        }
    }

    fun refresh() { load() }

    fun delete(scanId: String) {
        viewModelScope.launch { runCatching { scanRepo.deleteScan(scanId) } }
    }
}
