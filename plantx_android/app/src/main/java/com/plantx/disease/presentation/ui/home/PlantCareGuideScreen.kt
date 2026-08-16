package com.plantx.disease.presentation.ui.home

import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

data class PlantCareCard(
    val emoji: String,
    val titleEn: String,
    val titleAr: String,
    val tipsEn: List<String>,
    val tipsAr: List<String>,
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PlantCareGuideScreen(
    language: String,
    onBack: () -> Unit,
) {
    val isAr = language == "ar"
    val cards = listOf(
        PlantCareCard("💧", "Watering", "الري",
            listOf("Water at the base, not on leaves", "Check soil moisture before watering", "Morning watering reduces evaporation", "Use drip irrigation for best results"),
            listOf("الري عند القاعدة وليس على الأوراق", "تحقق من رطوبة التربة قبل الري", "الري الصباحي يقلل التبخر", "استخدم الري بالتنقيط للحصول على أفضل النتائج")),
        PlantCareCard("☀️", "Sunlight", "ضوء الشمس",
            listOf("Most vegetables need 6-8 hours of sun", "Observe shade patterns in your garden", "Rotate pots to ensure even light exposure", "Use grow lights indoors if needed"),
            listOf("تحتاج معظم الخضروات 6-8 ساعات من الشمس", "راقب أنماط الظل في حديقتك", "دوّر الأواني لضمان تعرض متساوٍ للضوء", "استخدم مصابيح النمو في الداخل عند الحاجة")),
        PlantCareCard("🌱", "Soil & Fertilizer", "التربة والتسميد",
            listOf("Test soil pH (ideal 6-7 for most plants)", "Add compost annually", "Fertilize during growing season", "Avoid over-fertilizing — causes leaf burn"),
            listOf("اختبر درجة حموضة التربة (6-7 مثالي لمعظم النباتات)", "أضف السماد العضوي سنوياً", "سمّد خلال موسم النمو", "تجنب الإفراط في التسميد — يسبب احتراق الأوراق")),
        PlantCareCard("✂️", "Pruning", "التقليم",
            listOf("Remove dead or yellowing leaves", "Prune to improve air circulation", "Use clean, sharp tools to prevent disease", "Prune in the morning when plants are hydrated"),
            listOf("أزل الأوراق الميتة أو الصفراء", "قلّم لتحسين تدفق الهواء", "استخدم أدوات نظيفة وحادة لمنع الأمراض", "قلّم في الصباح عندما تكون النباتات مرطبة")),
        PlantCareCard("🐛", "Pest Control", "مكافحة الآفات",
            listOf("Inspect plants weekly", "Use neem oil for organic pest control", "Introduce beneficial insects (ladybugs)", "Remove infected parts immediately"),
            listOf("افحص النباتات أسبوعياً", "استخدم زيت النيم للمكافحة العضوية", "أدخل حشرات مفيدة (أبو العيد)", "أزل الأجزاء المصابة فوراً")),
        PlantCareCard("🔄", "Crop Rotation", "تدوير المحاصيل",
            listOf("Never plant same family in same spot 2 years in a row", "Rotate: Tomato→Bean→Carrot→Brassica", "Reduces disease buildup in soil", "Improves soil health naturally"),
            listOf("لا تزرع نفس العائلة في نفس المكان سنتين متتاليتين", "دوّر: طماطم → فاصوليا → جزر → كرنب", "يقلل تراكم الأمراض في التربة", "يحسن صحة التربة بشكل طبيعي")),
    )

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(if (isAr) "دليل رعاية النباتات" else "Plant Care Guide") },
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
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            cards.forEach { card ->
                PlantCareCardItem(card, isAr)
            }
            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun PlantCareCardItem(card: PlantCareCard, isAr: Boolean) {
    var expanded by remember { mutableStateOf(false) }
    Card(modifier = Modifier.fillMaxWidth().clickable { expanded = !expanded }, shape = RoundedCornerShape(12.dp)) {
        Column(Modifier.padding(16.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier.fillMaxWidth()) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(card.emoji, fontSize = 28.sp)
                    Spacer(Modifier.width(12.dp))
                    Text(if (isAr) card.titleAr else card.titleEn,
                        style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                }
                Icon(if (expanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore, null)
            }
            if (expanded) {
                Spacer(Modifier.height(12.dp))
                val tips = if (isAr) card.tipsAr else card.tipsEn
                tips.forEach { tip ->
                    Row(Modifier.padding(vertical = 3.dp)) {
                        Text("✓ ", color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.Bold)
                        Text(tip, style = MaterialTheme.typography.bodyMedium)
                    }
                }
            }
        }
    }
}
