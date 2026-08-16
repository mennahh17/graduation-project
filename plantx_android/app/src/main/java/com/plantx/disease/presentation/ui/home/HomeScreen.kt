package com.plantx.disease.presentation.ui.home

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.data.repository.DashboardStats
import com.plantx.disease.domain.model.UiState
import com.plantx.disease.presentation.theme.GreenDark
import com.plantx.disease.presentation.theme.GreenPrimary

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    modifier: Modifier = Modifier,
    vm: HomeViewModel = hiltViewModel(),
    onScanClick: () -> Unit,
    onHistoryClick: () -> Unit,
    onDashboardClick: () -> Unit,
    onChatbotClick: () -> Unit,
    onPlantCareClick: () -> Unit,
    language: String,
) {
    val isAr = language == "ar"
    val stats by vm.dashboardStats.collectAsState()
    val userName by vm.userName.collectAsState()

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState()),
    ) {
        // Header
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(Brush.verticalGradient(listOf(GreenPrimary, GreenDark)))
                .padding(24.dp)
        ) {
            Column {
                Text(
                    if (isAr) "مرحباً، ${userName ?: "مستخدم"} 👋"
                    else "Hello, ${userName ?: "User"} 👋",
                    style = MaterialTheme.typography.headlineSmall,
                    color = MaterialTheme.colorScheme.onPrimary,
                    fontWeight = FontWeight.Bold,
                )
                Spacer(Modifier.height(4.dp))
                Text(
                    if (isAr) "كيف يمكنني مساعدتك اليوم؟" else "How can I help you today?",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.85f),
                )
            }
        }

        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {

            // Quick scan CTA
            Card(
                modifier = Modifier.fillMaxWidth().clickable(onClick = onScanClick),
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = GreenPrimary),
            ) {
                Row(Modifier.padding(20.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text("📸", fontSize = 40.sp)
                    Spacer(Modifier.width(16.dp))
                    Column(Modifier.weight(1f)) {
                        Text(if (isAr) "افحص نبتتك الآن" else "Scan Your Plant Now",
                            color = Color.White, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                        Text(if (isAr) "تشخيص فوري بالذكاء الاصطناعي" else "Instant AI-powered diagnosis",
                            color = Color.White.copy(alpha = 0.85f), style = MaterialTheme.typography.bodyMedium)
                    }
                    Icon(Icons.Default.ArrowForward, null, tint = Color.White)
                }
            }

            // Stats row
            if (stats != null) {
                val s = stats!!
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    StatCard(if (isAr) "إجمالي الفحوصات" else "Total Scans",
                        s.totalScans.toString(), Icons.Default.Analytics, Color(0xFF1565C0), Modifier.weight(1f))
                    StatCard(if (isAr) "صحية" else "Healthy",
                        s.healthyScans.toString(), Icons.Default.CheckCircle, Color(0xFF2E7D32), Modifier.weight(1f))
                    StatCard(if (isAr) "مريضة" else "Diseased",
                        s.diseasedScans.toString(), Icons.Default.Warning, Color(0xFFC62828), Modifier.weight(1f))
                }
            }

            // Quick actions grid
            Text(if (isAr) "الميزات الرئيسية" else "Main Features",
                style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)

            QuickActionsGrid(
                isAr = isAr,
                onHistory    = onHistoryClick,
                onDashboard  = onDashboardClick,
                onChatbot    = onChatbotClick,
                onPlantCare  = onPlantCareClick,
            )

            // Most common diseases
            if (stats != null && stats!!.mostCommonDiseases.isNotEmpty()) {
                Text(if (isAr) "الأمراض الأكثر شيوعاً" else "Most Common Diseases",
                    style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp)) {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        stats!!.mostCommonDiseases.forEachIndexed { i, (name, count) ->
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("${i + 1}.", style = MaterialTheme.typography.labelLarge,
                                        color = GreenPrimary, modifier = Modifier.width(24.dp))
                                    Text(name, style = MaterialTheme.typography.bodyMedium)
                                }
                                Badge { Text(count.toString()) }
                            }
                        }
                    }
                }
            }

            Spacer(Modifier.height(80.dp))
        }
    }
}

@Composable
private fun StatCard(label: String, value: String, icon: ImageVector, color: Color, modifier: Modifier) {
    Card(modifier = modifier, shape = RoundedCornerShape(12.dp),
        colors = CardDefaults.cardColors(containerColor = color.copy(alpha = 0.1f))) {
        Column(Modifier.padding(12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Icon(icon, null, tint = color, modifier = Modifier.size(24.dp))
            Spacer(Modifier.height(4.dp))
            Text(value, style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold, color = color)
            Text(label, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurface.copy(0.7f))
        }
    }
}

@Composable
private fun QuickActionsGrid(
    isAr: Boolean,
    onHistory: () -> Unit,
    onDashboard: () -> Unit,
    onChatbot: () -> Unit,
    onPlantCare: () -> Unit,
) {
    val actions = listOf(
        Triple(if (isAr) "السجل" else "History",    Icons.Default.History,    onHistory),
        Triple(if (isAr) "الإحصائيات" else "Dashboard", Icons.Default.Dashboard, onDashboard),
        Triple(if (isAr) "المساعد الذكي" else "AI Chatbot", Icons.Default.Chat,      onChatbot),
        Triple(if (isAr) "دليل الرعاية" else "Plant Care", Icons.Default.LocalFlorist, onPlantCare),
    )
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            actions.take(2).forEach { (label, icon, action) ->
                ActionCard(label, icon, action)
            }
        }
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            actions.drop(2).forEach { (label, icon, action) ->
                ActionCard(label, icon, action)
            }
        }
    }
}

@Composable
private fun ActionCard(label: String, icon: ImageVector, onClick: () -> Unit) {
    Card(
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        shape = RoundedCornerShape(12.dp),
    ) {
        Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, null, tint = GreenPrimary)
            Spacer(Modifier.width(8.dp))
            Text(label, style = MaterialTheme.typography.bodyMedium)
        }
    }
}
