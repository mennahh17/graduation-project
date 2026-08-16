package com.plantx.disease.presentation.ui.profile

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.presentation.theme.GreenDark
import com.plantx.disease.presentation.theme.GreenPrimary

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProfileScreen(
    modifier: Modifier = Modifier,
    vm: SettingsViewModel = hiltViewModel(),
    language: String,
    onBack: () -> Unit,
    onLogout: () -> Unit,
) {
    val isAr = language == "ar"
    val darkMode by vm.darkMode.collectAsState()
    val lang     by vm.language.collectAsState()
    val user     by vm.user.collectAsState()

    var showLogoutDialog by remember { mutableStateOf(false) }

    if (showLogoutDialog) {
        AlertDialog(
            onDismissRequest = { showLogoutDialog = false },
            title = { Text(if (isAr) "تسجيل الخروج" else "Sign Out") },
            text  = { Text(if (isAr) "هل أنت متأكد من تسجيل الخروج؟" else "Are you sure you want to sign out?") },
            confirmButton = {
                TextButton(onClick = { vm.signOut(); showLogoutDialog = false; onLogout() }) {
                    Text(if (isAr) "خروج" else "Sign Out", color = MaterialTheme.colorScheme.error)
                }
            },
            dismissButton = {
                TextButton(onClick = { showLogoutDialog = false }) {
                    Text(if (isAr) "إلغاء" else "Cancel")
                }
            },
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(if (isAr) "الملف الشخصي" else "Profile") },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null) } },
            )
        }
    ) { padding ->
        Column(
            modifier = modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState()),
        ) {
            // User header
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(Brush.verticalGradient(listOf(GreenPrimary, GreenDark)))
                    .padding(24.dp),
                contentAlignment = Alignment.Center,
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Box(
                        modifier = Modifier
                            .size(80.dp)
                            .clip(CircleShape)
                            .background(Color.White.copy(alpha = 0.3f)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text("👤", fontSize = 40.sp)
                    }
                    Spacer(Modifier.height(12.dp))
                    Text(user?.name ?: "User", color = Color.White,
                        style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                    Text(user?.email ?: "", color = Color.White.copy(0.8f),
                        style = MaterialTheme.typography.bodyMedium)
                    Spacer(Modifier.height(12.dp))
                    // Stats row
                    Row(horizontalArrangement = Arrangement.spacedBy(24.dp)) {
                        ProfileStat((user?.totalScans ?: 0).toString(), if (isAr) "فحوصات" else "Scans")
                        ProfileStat((user?.healthyScans ?: 0).toString(), if (isAr) "صحية" else "Healthy")
                        ProfileStat((user?.diseasedScans ?: 0).toString(), if (isAr) "مريضة" else "Diseased")
                    }
                }
            }

            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {

                // Settings section
                Text(if (isAr) "الإعدادات" else "Settings",
                    style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.padding(vertical = 4.dp))

                // Dark mode
                SettingRow(
                    icon    = Icons.Default.DarkMode,
                    label   = if (isAr) "الوضع الداكن" else "Dark Mode",
                    trailing = {
                        Switch(
                            checked = darkMode ?: false,
                            onCheckedChange = { vm.setDarkMode(it) },
                        )
                    }
                )

                // Language
                SettingRow(
                    icon  = Icons.Default.Language,
                    label = if (isAr) "اللغة" else "Language",
                    trailing = {
                        Row {
                            FilterChip(
                                selected = (lang ?: "en") == "en",
                                onClick  = { vm.setLanguage("en") },
                                label    = { Text("EN") },
                                modifier = Modifier.padding(end = 4.dp),
                            )
                            FilterChip(
                                selected = (lang ?: "en") == "ar",
                                onClick  = { vm.setLanguage("ar") },
                                label    = { Text("AR") },
                            )
                        }
                    }
                )

                Spacer(Modifier.height(8.dp))
                Text(if (isAr) "الحساب" else "Account",
                    style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.padding(vertical = 4.dp))

                // Sign out
                SettingRow(
                    icon  = Icons.Default.Logout,
                    label = if (isAr) "تسجيل الخروج" else "Sign Out",
                    tint  = MaterialTheme.colorScheme.error,
                    trailing = {
                        IconButton(onClick = { showLogoutDialog = true }) {
                            Icon(Icons.Default.ChevronRight, null, tint = MaterialTheme.colorScheme.error)
                        }
                    },
                    onClick = { showLogoutDialog = true },
                )

                Spacer(Modifier.height(16.dp))
                Text(
                    "PlantX v1.0.0 — AI Plant Disease Detector\nPowered by TensorFlow Lite + Firebase",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurface.copy(0.4f),
                    modifier = Modifier.align(Alignment.CenterHorizontally),
                )
                Spacer(Modifier.height(80.dp))
            }
        }
    }
}

@Composable
private fun ProfileStat(value: String, label: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(value, color = Color.White, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
        Text(label,  color = Color.White.copy(0.8f), style = MaterialTheme.typography.labelSmall)
    }
}

@Composable
private fun SettingRow(
    icon: ImageVector,
    label: String,
    tint: Color = MaterialTheme.colorScheme.onSurface,
    trailing: @Composable () -> Unit,
    onClick: (() -> Unit)? = null,
) {
    Card(
        modifier = Modifier.fillMaxWidth().let { if (onClick != null) it.clickable(onClick = onClick) else it },
        shape = RoundedCornerShape(12.dp),
    ) {
        Row(
            Modifier.padding(horizontal = 16.dp, vertical = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(icon, null, tint = tint)
            Spacer(Modifier.width(12.dp))
            Text(label, modifier = Modifier.weight(1f), color = tint)
            trailing()
        }
    }
}
