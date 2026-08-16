package com.plantx.disease.presentation.ui.result

import android.graphics.Bitmap
import androidx.compose.animation.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.domain.model.*
import com.plantx.disease.presentation.theme.*

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ResultScreen(
    modifier: Modifier = Modifier,
    vm: ResultViewModel = hiltViewModel(),
    scanId: String,
    onBack: () -> Unit,
    language: String,
) {
    val state by vm.state.collectAsState()
    val isAr = language == "ar"

    LaunchedEffect(scanId) { vm.load(scanId) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(if (isAr) "نتيجة التشخيص" else "Diagnosis Result") },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null) } },
            )
        }
    ) { padding ->
        when (state) {
            is UiState.Loading -> Box(Modifier.fillMaxSize().padding(padding), Alignment.Center) {
                CircularProgressIndicator()
            }
            is UiState.Success -> {
                val data = (state as UiState.Success<ResultData>).data
                ResultContent(data, isAr, Modifier.padding(padding))
            }
            is UiState.Error -> Box(Modifier.fillMaxSize().padding(padding), Alignment.Center) {
                Text((state as UiState.Error).message, color = MaterialTheme.colorScheme.error)
            }
            else -> {}
        }
    }
}

@Composable
private fun ResultContent(data: ResultData, isAr: Boolean, modifier: Modifier) {
    var showGradCam by remember { mutableStateOf(false) }
    var expandedSection by remember { mutableStateOf<String?>(null) }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        // Image section
        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Box {
                val displayBitmap = if (showGradCam && data.gradCamBitmap != null) data.gradCamBitmap else data.imageBitmap
                displayBitmap?.let {
                    Image(it.asImageBitmap(), contentDescription = null,
                        modifier = Modifier.fillMaxWidth().height(240.dp),
                        contentScale = ContentScale.Crop)
                } ?: Box(Modifier.fillMaxWidth().height(240.dp).background(MaterialTheme.colorScheme.surfaceVariant),
                    Alignment.Center) { Text("🌿", fontSize = 64.sp) }

                // Grad-CAM toggle
                if (data.gradCamBitmap != null) {
                    FilterChip(
                        selected = showGradCam,
                        onClick  = { showGradCam = !showGradCam },
                        label    = { Text(if (showGradCam) "Original" else "Grad-CAM") },
                        leadingIcon = { Icon(Icons.Default.Visibility, null, Modifier.size(16.dp)) },
                        modifier = Modifier.align(Alignment.TopEnd).padding(8.dp),
                    )
                }
            }
        }

        // Main result card
        val severityColor = Color(data.result.severity.color)
        Card(
            modifier = Modifier.fillMaxWidth(),
            colors = CardDefaults.cardColors(containerColor = severityColor.copy(alpha = 0.1f)),
            shape = RoundedCornerShape(16.dp),
        ) {
            Column(Modifier.padding(20.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(if (data.result.isHealthy) "✅" else "⚠️", fontSize = 32.sp)
                    Spacer(Modifier.width(12.dp))
                    Column {
                        Text(
                            if (isAr) data.result.knowledge.arabicName else data.result.className,
                            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
                        )
                        Text(
                            if (isAr) data.result.knowledge.arabicPlantName else data.result.knowledge.plantName,
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f),
                        )
                    }
                }

                Spacer(Modifier.height(16.dp))

                // Confidence bar
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("Confidence", style = MaterialTheme.typography.labelLarge, modifier = Modifier.width(90.dp))
                    LinearProgressIndicator(
                        progress = { data.result.confidence / 100f },
                        modifier = Modifier.weight(1f).height(8.dp).clip(RoundedCornerShape(4.dp)),
                        color = severityColor,
                    )
                    Spacer(Modifier.width(8.dp))
                    Text("${data.result.confidence.toInt()}%", style = MaterialTheme.typography.labelLarge,
                        fontWeight = FontWeight.Bold)
                }

                Spacer(Modifier.height(8.dp))

                // Severity badge
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("Severity", style = MaterialTheme.typography.labelLarge, modifier = Modifier.width(90.dp))
                    AssistChip(
                        onClick = {},
                        label = { Text(if (isAr) data.result.severity.arabicLabel else data.result.severity.label) },
                        colors = AssistChipDefaults.assistChipColors(containerColor = severityColor.copy(alpha = 0.2f)),
                    )
                    if (data.result.infectionPercent > 0) {
                        Spacer(Modifier.width(8.dp))
                        Text("${data.result.infectionPercent.toInt()}% infected",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurface.copy(alpha = 0.7f))
                    }
                }
            }
        }

        // Description
        ExpandableSection(
            title = if (isAr) "الوصف" else "Description",
            icon = Icons.Default.Info,
            expanded = expandedSection == "desc",
            onToggle = { expandedSection = if (expandedSection == "desc") null else "desc" },
        ) {
            Text(if (isAr) data.result.knowledge.arabicDescription else data.result.knowledge.description,
                style = MaterialTheme.typography.bodyMedium)
        }

        // Symptoms
        if (!data.result.isHealthy) {
            ExpandableSection(
                title = if (isAr) "الأعراض" else "Symptoms",
                icon = Icons.Default.LocalHospital,
                expanded = expandedSection == "symptoms",
                onToggle = { expandedSection = if (expandedSection == "symptoms") null else "symptoms" },
            ) {
                val items = if (isAr) data.result.knowledge.arabicSymptoms else data.result.knowledge.symptoms
                items.forEach { BulletItem(it) }
            }

            // Treatment
            ExpandableSection(
                title = if (isAr) "العلاج" else "Treatment",
                icon = Icons.Default.Medication,
                expanded = expandedSection == "treatment",
                onToggle = { expandedSection = if (expandedSection == "treatment") null else "treatment" },
            ) {
                val items = if (isAr) data.result.knowledge.arabicTreatment else data.result.knowledge.treatment
                items.forEach { BulletItem(it) }
            }

            // Prevention
            ExpandableSection(
                title = if (isAr) "الوقاية" else "Prevention",
                icon = Icons.Default.Shield,
                expanded = expandedSection == "prevention",
                onToggle = { expandedSection = if (expandedSection == "prevention") null else "prevention" },
            ) {
                val items = if (isAr) data.result.knowledge.arabicPrevention else data.result.knowledge.prevention
                items.forEach { BulletItem(it) }
            }
        } else {
            // Best practices for healthy
            ExpandableSection(
                title = if (isAr) "أفضل الممارسات" else "Best Practices",
                icon = Icons.Default.Star,
                expanded = expandedSection == "best",
                onToggle = { expandedSection = if (expandedSection == "best") null else "best" },
            ) {
                val items = if (isAr) data.result.knowledge.arabicBestPractices else data.result.knowledge.bestPractices
                items.forEach { BulletItem(it) }
            }
        }

        // Top predictions
        if (data.result.topPredictions.size > 1) {
            ExpandableSection(
                title = if (isAr) "احتمالات أخرى" else "Other Possibilities",
                icon = Icons.Default.List,
                expanded = expandedSection == "top",
                onToggle = { expandedSection = if (expandedSection == "top") null else "top" },
            ) {
                data.result.topPredictions.drop(1).forEach { pred ->
                    Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text(pred.className, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f))
                        Text("${pred.confidence.toInt()}%", style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }

        Spacer(Modifier.height(24.dp))
    }
}

@Composable
private fun ExpandableSection(
    title: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    expanded: Boolean,
    onToggle: () -> Unit,
    content: @Composable ColumnScope.() -> Unit,
) {
    Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp)) {
        Column {
            Row(
                modifier = Modifier.fillMaxWidth().clickable(onClick = onToggle).padding(16.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween,
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(icon, null, tint = GreenPrimary)
                    Spacer(Modifier.width(8.dp))
                    Text(title, style = MaterialTheme.typography.titleMedium)
                }
                Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
            }
            AnimatedVisibility(visible = expanded) {
                Column(Modifier.padding(start = 16.dp, end = 16.dp, bottom = 16.dp)) {
                    content()
                }
            }
        }
    }
}

@Composable
private fun BulletItem(text: String) {
    Row(Modifier.padding(vertical = 3.dp)) {
        Text("• ", color = GreenPrimary, fontWeight = FontWeight.Bold)
        Text(text, style = MaterialTheme.typography.bodyMedium)
    }
}
