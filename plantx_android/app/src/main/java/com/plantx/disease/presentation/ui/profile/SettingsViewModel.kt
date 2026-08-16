package com.plantx.disease.presentation.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.local.UserPreferences
import com.plantx.disease.data.repository.AuthRepository
import com.plantx.disease.domain.model.User
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class SettingsViewModel @Inject constructor(
    private val prefs: UserPreferences,
    private val authRepo: AuthRepository,
) : ViewModel() {

    val darkMode: StateFlow<Boolean?> = prefs.darkMode
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    val language: StateFlow<String?> = prefs.language
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    private val _user = MutableStateFlow<User?>(null)
    val user: StateFlow<User?> = _user

    init {
        viewModelScope.launch {
            authRepo.currentUser?.uid?.let { uid ->
                authRepo.getUserProfile(uid).onSuccess { _user.value = it }
            }
        }
    }

    fun setDarkMode(enabled: Boolean) = viewModelScope.launch { prefs.setDarkMode(enabled) }
    fun setLanguage(lang: String)     = viewModelScope.launch { prefs.setLanguage(lang) }
    fun signOut() = authRepo.signOut()
}
