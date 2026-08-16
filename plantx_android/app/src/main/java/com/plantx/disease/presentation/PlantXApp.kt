package com.plantx.disease.presentation

import androidx.compose.animation.*
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.navigation.NavType
import androidx.navigation.compose.*
import androidx.navigation.navArgument
import com.plantx.disease.presentation.ui.auth.*
import com.plantx.disease.presentation.ui.chatbot.ChatbotScreen
import com.plantx.disease.presentation.ui.history.HistoryScreen
import com.plantx.disease.presentation.ui.home.HomeScreen
import com.plantx.disease.presentation.ui.profile.ProfileScreen
import com.plantx.disease.presentation.ui.profile.SettingsViewModel
import com.plantx.disease.presentation.ui.result.ResultScreen
import com.plantx.disease.presentation.ui.scan.ScanScreen
import com.plantx.disease.presentation.ui.search.SearchScreen
import com.plantx.disease.presentation.ui.home.DashboardScreen
import com.plantx.disease.presentation.ui.home.PlantCareGuideScreen

sealed class Screen(val route: String) {
    object Splash    : Screen("splash")
    object Onboarding: Screen("onboarding")
    object Login     : Screen("login")
    object Register  : Screen("register")
    object Home      : Screen("home")
    object Scan      : Screen("scan")
    object Result    : Screen("result/{scanId}") {
        fun withId(id: String) = "result/$id"
    }
    object History   : Screen("history")
    object Search    : Screen("search")
    object Chatbot   : Screen("chatbot")
    object Profile   : Screen("profile")
    object Dashboard : Screen("dashboard")
    object PlantCare : Screen("plant_care")
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PlantXApp(language: String) {
    val navController = rememberNavController()

    NavHost(
        navController = navController,
        startDestination = Screen.Splash.route,
    ) {
        composable(Screen.Splash.route) {
            SplashScreen(
                onNavigateToOnboarding = { navController.navigate(Screen.Onboarding.route) { popUpTo(0) } },
                onNavigateToHome       = { navController.navigate(Screen.Home.route)       { popUpTo(0) } },
            )
        }

        composable(Screen.Onboarding.route) {
            OnboardingScreen(
                onFinish = { navController.navigate(Screen.Login.route) { popUpTo(0) } }
            )
        }

        composable(Screen.Login.route) {
            LoginScreen(
                onNavigateToRegister  = { navController.navigate(Screen.Register.route) },
                onNavigateToHome      = { navController.navigate(Screen.Home.route) { popUpTo(0) } },
            )
        }

        composable(Screen.Register.route) {
            RegisterScreen(
                onNavigateToLogin = { navController.popBackStack() },
                onNavigateToHome  = { navController.navigate(Screen.Home.route) { popUpTo(0) } },
            )
        }

        composable(Screen.Home.route) {
            MainScaffold(
                navController  = navController,
                language       = language,
                startTab       = 0,
            )
        }

        composable(Screen.Scan.route) {
            ScanScreen(
                onResultReady = { scanId ->
                    navController.navigate(Screen.Result.withId(scanId))
                },
                onBack = { navController.popBackStack() },
            )
        }

        composable(
            route = Screen.Result.route,
            arguments = listOf(navArgument("scanId") { type = NavType.StringType }),
        ) { back ->
            val scanId = back.arguments?.getString("scanId") ?: ""
            ResultScreen(
                scanId = scanId,
                onBack = { navController.popBackStack() },
                language = language,
            )
        }

        composable(Screen.History.route) {
            HistoryScreen(
                onScanClick = { id -> navController.navigate(Screen.Result.withId(id)) },
                onBack      = { navController.popBackStack() },
            )
        }

        composable(Screen.Search.route) {
            SearchScreen(onBack = { navController.popBackStack() }, language = language)
        }

        composable(Screen.Chatbot.route) {
            ChatbotScreen(onBack = { navController.popBackStack() }, language = language)
        }

        composable(Screen.Profile.route) {
            ProfileScreen(
                onBack   = { navController.popBackStack() },
                onLogout = { navController.navigate(Screen.Login.route) { popUpTo(0) } },
                language = language,
            )
        }

        composable(Screen.Dashboard.route) {
            DashboardScreen(onBack = { navController.popBackStack() })
        }

        composable(Screen.PlantCare.route) {
            PlantCareGuideScreen(onBack = { navController.popBackStack() }, language = language)
        }
    }
}
