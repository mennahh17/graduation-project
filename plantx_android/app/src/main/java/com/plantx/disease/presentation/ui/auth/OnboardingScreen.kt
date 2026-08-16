package com.plantx.disease.presentation.ui.auth

import androidx.compose.animation.*
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.pager.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.presentation.theme.GreenDark
import com.plantx.disease.presentation.theme.GreenPrimary
import kotlinx.coroutines.launch

data class OnboardingPage(
    val emoji: String,
    val title: String,
    val description: String,
)

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun OnboardingScreen(
    vm: AuthViewModel = hiltViewModel(),
    onFinish: () -> Unit,
) {
    val pages = listOf(
        OnboardingPage("📸", "Scan Your Plants", "Take a photo of any plant leaf and our AI will instantly identify diseases with high accuracy."),
        OnboardingPage("🔬", "AI-Powered Diagnosis", "Using deep learning and Grad-CAM technology, we highlight exactly which part of the leaf is affected."),
        OnboardingPage("💊", "Get Treatment Plans", "Receive detailed treatment recommendations, prevention tips, and best practices for every detected disease."),
        OnboardingPage("📊", "Track Your Progress", "Monitor all your scans, view disease history, and track the health of your plants over time."),
    )

    val pagerState = rememberPagerState { pages.size }
    val scope = rememberCoroutineScope()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background),
    ) {
        HorizontalPager(state = pagerState, modifier = Modifier.weight(1f)) { page ->
            OnboardingPage(pages[page])
        }

        // Dots
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
            repeat(pages.size) { i ->
                val selected = pagerState.currentPage == i
                Box(
                    modifier = Modifier
                        .padding(4.dp)
                        .size(if (selected) 24.dp else 8.dp, 8.dp)
                        .clip(RoundedCornerShape(4.dp))
                        .background(if (selected) GreenPrimary else MaterialTheme.colorScheme.onBackground.copy(alpha = 0.2f))
                )
            }
        }

        Spacer(Modifier.height(32.dp))

        Row(Modifier.fillMaxWidth().padding(horizontal = 24.dp, vertical = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween) {
            if (pagerState.currentPage < pages.size - 1) {
                TextButton(onClick = {
                    vm.markOnboarded()
                    onFinish()
                }) { Text("Skip") }
                Button(
                    onClick = { scope.launch { pagerState.animateScrollToPage(pagerState.currentPage + 1) } },
                    shape = RoundedCornerShape(12.dp),
                ) { Text("Next") }
            } else {
                Button(
                    onClick = { vm.markOnboarded(); onFinish() },
                    modifier = Modifier.fillMaxWidth().height(52.dp),
                    shape = RoundedCornerShape(12.dp),
                ) { Text("Get Started", style = MaterialTheme.typography.titleMedium) }
            }
        }
        Spacer(Modifier.height(16.dp))
    }
}

@Composable
private fun OnboardingPage(page: OnboardingPage) {
    Column(
        modifier = Modifier.fillMaxSize().padding(32.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        Text(page.emoji, fontSize = 96.sp)
        Spacer(Modifier.height(32.dp))
        Text(page.title, style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.Bold),
            textAlign = TextAlign.Center)
        Spacer(Modifier.height(16.dp))
        Text(page.description, style = MaterialTheme.typography.bodyLarge,
            textAlign = TextAlign.Center, color = MaterialTheme.colorScheme.onBackground.copy(alpha = 0.7f))
    }
}
