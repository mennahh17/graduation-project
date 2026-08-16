package com.plantx.disease.presentation.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.repository.AuthRepository
import com.plantx.disease.data.repository.DashboardStats
import com.plantx.disease.data.repository.ScanRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class HomeViewModel @Inject constructor(
    private val authRepo: AuthRepository,
    private val scanRepo: ScanRepository,
) : ViewModel() {

    val userName: StateFlow<String?> = authRepo.authStateFlow()
        .map { user ->
            user?.uid?.let { uid ->
                authRepo.getUserProfile(uid).getOrNull()?.name ?: user.displayName
            }
        }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    private val _dashboardStats = MutableStateFlow<DashboardStats?>(null)
    val dashboardStats: StateFlow<DashboardStats?> = _dashboardStats

    init {
        viewModelScope.launch {
            try {
                _dashboardStats.value = scanRepo.getDashboardStats()
            } catch (_: Exception) {}
        }
    }
}
