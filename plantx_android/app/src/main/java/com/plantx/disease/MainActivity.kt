package com.plantx.disease

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.presentation.PlantXApp
import com.plantx.disease.presentation.theme.PlantXTheme
import com.plantx.disease.presentation.ui.profile.SettingsViewModel
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            val settingsVm: SettingsViewModel = hiltViewModel()
            val darkMode by settingsVm.darkMode.collectAsState()
            val language by settingsVm.language.collectAsState()

            PlantXTheme(darkTheme = darkMode ?: isSystemInDarkTheme()) {
                PlantXApp(language = language ?: "en")
            }
        }
    }
}
