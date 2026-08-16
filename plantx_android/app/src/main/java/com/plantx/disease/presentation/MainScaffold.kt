package com.plantx.disease.presentation

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.navigation.NavController

data class BottomNavItem(val label: String, val icon: ImageVector, val route: String)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MainScaffold(
    navController: NavController,
    language: String,
    startTab: Int,
) {
    val isAr = language == "ar"
    val items = listOf(
        BottomNavItem(if (isAr) "الرئيسية" else "Home",    Icons.Default.Home,         Screen.Home.route),
        BottomNavItem(if (isAr) "فحص"      else "Scan",    Icons.Default.CameraAlt,    Screen.Scan.route),
        BottomNavItem(if (isAr) "السجل"    else "History", Icons.Default.History,      Screen.History.route),
        BottomNavItem(if (isAr) "بحث"      else "Search",  Icons.Default.Search,       Screen.Search.route),
        BottomNavItem(if (isAr) "حسابي"   else "Profile", Icons.Default.Person,       Screen.Profile.route),
    )

    var selectedIndex by remember { mutableIntStateOf(startTab) }

    Scaffold(
        bottomBar = {
            NavigationBar {
                items.forEachIndexed { i, item ->
                    NavigationBarItem(
                        icon     = { Icon(item.icon, contentDescription = item.label) },
                        label    = { Text(item.label) },
                        selected = selectedIndex == i,
                        onClick  = {
                            selectedIndex = i
                            if (item.route != Screen.Home.route && item.route != Screen.Scan.route) {
                                navController.navigate(item.route) {
                                    launchSingleTop = true
                                }
                            }
                        }
                    )
                }
            }
        }
    ) { padding ->
        when (selectedIndex) {
            0 -> com.plantx.disease.presentation.ui.home.HomeScreen(
                modifier = Modifier.padding(padding),
                onScanClick      = { selectedIndex = 1 },
                onHistoryClick   = { navController.navigate(Screen.History.route) },
                onDashboardClick = { navController.navigate(Screen.Dashboard.route) },
                onChatbotClick   = { navController.navigate(Screen.Chatbot.route) },
                onPlantCareClick = { navController.navigate(Screen.PlantCare.route) },
                language         = language,
            )
            1 -> com.plantx.disease.presentation.ui.scan.ScanScreen(
                modifier     = Modifier.padding(padding),
                onResultReady = { id -> navController.navigate(Screen.Result.withId(id)) },
                onBack        = { selectedIndex = 0 },
            )
            2 -> com.plantx.disease.presentation.ui.history.HistoryScreen(
                modifier    = Modifier.padding(padding),
                onScanClick = { id -> navController.navigate(Screen.Result.withId(id)) },
                onBack      = { selectedIndex = 0 },
            )
            3 -> com.plantx.disease.presentation.ui.search.SearchScreen(
                modifier = Modifier.padding(padding),
                onBack   = { selectedIndex = 0 },
                language = language,
            )
            4 -> com.plantx.disease.presentation.ui.profile.ProfileScreen(
                modifier = Modifier.padding(padding),
                onBack   = { selectedIndex = 0 },
                onLogout = { navController.navigate(Screen.Login.route) { popUpTo(0) } },
                language = language,
            )
        }
    }
}
