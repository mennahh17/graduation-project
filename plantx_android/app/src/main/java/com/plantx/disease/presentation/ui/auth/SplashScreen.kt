package com.plantx.disease.presentation.ui.auth

import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.presentation.theme.GreenDark
import com.plantx.disease.presentation.theme.GreenPrimary
import kotlinx.coroutines.delay

@Composable
fun SplashScreen(
    vm: AuthViewModel = hiltViewModel(),
    onNavigateToOnboarding: () -> Unit,
    onNavigateToHome: () -> Unit,
) {
    val scale by animateFloatAsState(
        targetValue = 1f,
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessLow),
        label = "logo_scale",
    )
    val isLoggedIn by vm.isLoggedIn.collectAsState()
    val onboarded  by vm.onboarded.collectAsState()

    LaunchedEffect(Unit) {
        delay(2000)
        if (isLoggedIn) onNavigateToHome()
        else if (onboarded == true) onNavigateToOnboarding()
        else onNavigateToOnboarding()
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Brush.verticalGradient(listOf(GreenPrimary, GreenDark))),
        contentAlignment = Alignment.Center,
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
            Text("🌿", fontSize = 80.sp, modifier = Modifier.scale(scale))
            Spacer(Modifier.height(16.dp))
            Text("PlantX", color = MaterialTheme.colorScheme.onPrimary,
                style = MaterialTheme.typography.displayMedium.copy(fontWeight = FontWeight.ExtraBold))
            Spacer(Modifier.height(8.dp))
            Text("AI Plant Disease Detector",
                color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.8f),
                style = MaterialTheme.typography.bodyLarge)
            Spacer(Modifier.height(48.dp))
            CircularProgressIndicator(color = MaterialTheme.colorScheme.onPrimary, strokeWidth = 2.dp)
        }
    }
}
