package com.plantx.disease.presentation.ui.home

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.data.repository.DashboardStats

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DashboardScreen(
    vm: DashboardViewModel = hiltViewModel(),
    onBack: () -> Unit,
) {
    val stats by vm.stats.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Dashboard") },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null) } },
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp),
        ) {
            stats?.let { s ->
                // Summary cards
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    DashCard("Total Scans",   s.totalScans.toString(),   Color(0xFF1565C0), Modifier.weight(1f))
                    DashCard("Healthy",       s.healthyScans.toString(), Color(0xFF2E7D32), Modifier.weight(1f))
                    DashCard("Diseased",      s.diseasedScans.toString(),Color(0xFFC62828), Modifier.weight(1f))
                }

                // Health rate
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp)) {
                    Column(Modifier.padding(16.dp)) {
                        Text("Plant Health Rate", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(8.dp))
                        val rate = if (s.totalScans > 0) s.healthyScans.toFloat() / s.totalScans else 0f
                        LinearProgressIndicator(
                            progress = { rate },
                            modifier = Modifier.fillMaxWidth().height(12.dp),
                            color = Color(0xFF2E7D32),
                        )
                        Spacer(Modifier.height(4.dp))
                        Text("${(rate * 100).toInt()}% healthy plants", style = MaterialTheme.typography.bodySmall)
                    }
                }

                // Most common diseases
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp)) {
                    Column(Modifier.padding(16.dp)) {
                        Text("Top Detected Diseases", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(12.dp))
                        if (s.mostCommonDiseases.isEmpty()) {
                            Text("No disease data yet", color = MaterialTheme.colorScheme.onSurface.copy(0.5f))
                        } else {
                            val maxCount = s.mostCommonDiseases.maxOf { it.second }.toFloat()
                            s.mostCommonDiseases.forEach { (name, count) ->
                                Column(Modifier.padding(vertical = 4.dp)) {
                                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                        Text(name, style = MaterialTheme.typography.bodySmall)
                                        Text(count.toString(), style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.Bold)
                                    }
                                    LinearProgressIndicator(
                                        progress = { count / maxCount },
                                        modifier = Modifier.fillMaxWidth().height(6.dp),
                                        color = Color(0xFFE65100),
                                    )
                                }
                            }
                        }
                    }
                }
            } ?: Box(Modifier.fillMaxSize(), Alignment.Center) { CircularProgressIndicator() }
        }
    }
}

@Composable
private fun DashCard(label: String, value: String, color: Color, modifier: Modifier) {
    Card(modifier = modifier, shape = RoundedCornerShape(12.dp),
        colors = CardDefaults.cardColors(containerColor = color.copy(0.12f))) {
        Column(Modifier.padding(12.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            Text(value, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold, color = color)
            Text(label, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurface.copy(0.7f))
        }
    }
}
