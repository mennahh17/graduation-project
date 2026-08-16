package com.plantx.disease.presentation.ui.auth

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.data.local.UserPreferences
import com.plantx.disease.data.repository.AuthRepository
import com.plantx.disease.domain.model.UiState
import com.plantx.disease.domain.model.User
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AuthViewModel @Inject constructor(
    private val authRepo: AuthRepository,
    private val prefs: UserPreferences,
) : ViewModel() {

    val isLoggedIn = authRepo.authStateFlow()
        .map { it != null }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), authRepo.isLoggedIn)

    val onboarded = prefs.onboarded
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    private val _loginState = MutableStateFlow<UiState<User>>(UiState.Idle)
    val loginState: StateFlow<UiState<User>> = _loginState

    private val _registerState = MutableStateFlow<UiState<User>>(UiState.Idle)
    val registerState: StateFlow<UiState<User>> = _registerState

    fun login(email: String, password: String) {
        if (email.isBlank() || password.isBlank()) {
            _loginState.value = UiState.Error("Please fill all fields")
            return
        }
        viewModelScope.launch {
            _loginState.value = UiState.Loading
            authRepo.signInWithEmail(email, password)
                .onSuccess { _loginState.value = UiState.Success(User(uid = it.uid, email = it.email ?: "")) }
                .onFailure { _loginState.value = UiState.Error(it.message ?: "Login failed") }
        }
    }

    fun register(name: String, email: String, password: String, confirm: String) {
        if (name.isBlank() || email.isBlank() || password.isBlank()) {
            _registerState.value = UiState.Error("Please fill all fields"); return
        }
        if (password != confirm) {
            _registerState.value = UiState.Error("Passwords do not match"); return
        }
        if (password.length < 6) {
            _registerState.value = UiState.Error("Password must be at least 6 characters"); return
        }
        viewModelScope.launch {
            _registerState.value = UiState.Loading
            authRepo.registerWithEmail(name, email, password)
                .onSuccess { _registerState.value = UiState.Success(User(uid = it.uid, name = name, email = email)) }
                .onFailure { _registerState.value = UiState.Error(it.message ?: "Registration failed") }
        }
    }

    fun signOut() = authRepo.signOut()

    fun markOnboarded() = viewModelScope.launch { prefs.setOnboarded(true) }

    fun resetLoginState()    { _loginState.value = UiState.Idle }
    fun resetRegisterState() { _registerState.value = UiState.Idle }
}
