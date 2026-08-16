package com.plantx.disease.presentation.ui.search

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.plantx.disease.domain.model.DiseaseKnowledge
import com.plantx.disease.domain.model.KnowledgeBase
import com.plantx.disease.presentation.theme.GreenPrimary

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SearchScreen(
    modifier: Modifier = Modifier,
    language: String,
    onBack: () -> Unit,
) {
    val isAr = language == "ar"
    var query by remember { mutableStateOf("") }
    var selected by remember { mutableStateOf<DiseaseKnowledge?>(null) }

    val filtered = remember(query) {
        KnowledgeBase.all.values.filter { k ->
            query.isBlank() ||
                k.diseaseName.contains(query, true) ||
                k.arabicName.contains(query, true) ||
                k.plantName.contains(query, true)
        }.sortedBy { it.diseaseName }
    }

    if (selected != null) {
        DiseaseDetailSheet(
            knowledge = selected!!,
            isAr = isAr,
            onDismiss = { selected = null },
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(if (isAr) "بحث في الأمراض" else "Search Diseases") },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null) } },
            )
        }
    ) { padding ->
        Column(modifier = modifier.fillMaxSize().padding(padding)) {
            // Search bar
            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp),
                placeholder = { Text(if (isAr) "ابحث عن مرض أو نبات..." else "Search disease or plant...") },
                leadingIcon = { Icon(Icons.Default.Search, null) },
                trailingIcon = {
                    if (query.isNotBlank()) IconButton(onClick = { query = "" }) {
                        Icon(Icons.Default.Clear, null)
                    }
                },
                shape = RoundedCornerShape(12.dp),
                singleLine = true,
            )

            Text("${filtered.size} results", modifier = Modifier.padding(horizontal = 16.dp, vertical = 4.dp),
                style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurface.copy(0.6f))

            LazyColumn(
                contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                items(filtered, key = { it.diseaseName }) { knowledge ->
                    DiseaseSearchCard(knowledge, isAr) { selected = knowledge }
                }
            }
        }
    }
}

@Composable
private fun DiseaseSearchCard(k: DiseaseKnowledge, isAr: Boolean, onClick: () -> Unit) {
    val isHealthy = k.diseaseName.lowercase().contains("healthy")
    val statusColor = if (isHealthy) Color(0xFF2E7D32) else Color(0xFFC62828)

    Card(
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        shape = RoundedCornerShape(12.dp),
    ) {
        Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(
                if (isHealthy) Icons.Default.CheckCircle else Icons.Default.BugReport,
                null, tint = statusColor, modifier = Modifier.size(28.dp),
            )
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(if (isAr) k.arabicName else k.diseaseName,
                    style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.SemiBold)
                Text(if (isAr) k.arabicPlantName else k.plantName,
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurface.copy(0.6f))
            }
            Icon(Icons.Default.ChevronRight, null, tint = GreenPrimary)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun DiseaseDetailSheet(
    knowledge: DiseaseKnowledge,
    isAr: Boolean,
    onDismiss: () -> Unit,
) {
    ModalBottomSheet(onDismissRequest = onDismiss) {
        Column(
            Modifier
                .fillMaxWidth()
                .padding(horizontal = 24.dp, vertical = 16.dp)
                .navigationBarsPadding(),
        ) {
            Text(if (isAr) knowledge.arabicName else knowledge.diseaseName,
                style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
            Text(if (isAr) knowledge.arabicPlantName else knowledge.plantName,
                style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurface.copy(0.6f))
            Spacer(Modifier.height(12.dp))
            Text(if (isAr) knowledge.arabicDescription else knowledge.description,
                style = MaterialTheme.typography.bodyMedium)
            Spacer(Modifier.height(16.dp))

            val sections = listOf(
                (if (isAr) "الأعراض" else "Symptoms") to (if (isAr) knowledge.arabicSymptoms else knowledge.symptoms),
                (if (isAr) "العلاج" else "Treatment")  to (if (isAr) knowledge.arabicTreatment else knowledge.treatment),
                (if (isAr) "الوقاية" else "Prevention") to (if (isAr) knowledge.arabicPrevention else knowledge.prevention),
            )

            sections.forEach { (title, items) ->
                if (items.isNotEmpty()) {
                    Text(title, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.SemiBold,
                        color = GreenPrimary)
                    Spacer(Modifier.height(4.dp))
                    items.forEach { Row(Modifier.padding(vertical = 2.dp)) {
                        Text("• ", color = GreenPrimary)
                        Text(it, style = MaterialTheme.typography.bodySmall)
                    } }
                    Spacer(Modifier.height(12.dp))
                }
            }
            Spacer(Modifier.height(24.dp))
        }
    }
}
