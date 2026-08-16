package com.plantx.disease.presentation.ui.chatbot

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.plantx.disease.domain.model.ChatMessage
import com.plantx.disease.domain.model.KnowledgeBase
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import java.util.UUID
import javax.inject.Inject

@HiltViewModel
class ChatbotViewModel @Inject constructor() : ViewModel() {

    private val _messages = MutableStateFlow<List<ChatMessage>>(emptyList())
    val messages: StateFlow<List<ChatMessage>> = _messages

    private val _isThinking = MutableStateFlow(false)
    val isThinking: StateFlow<Boolean> = _isThinking

    fun sendMessage(text: String) {
        val userMsg = ChatMessage(UUID.randomUUID().toString(), text, isFromUser = true)
        _messages.value = _messages.value + userMsg

        viewModelScope.launch {
            _isThinking.value = true
            delay(800L + (200..600).random())   // simulate thinking
            val response = generateResponse(text)
            val botMsg = ChatMessage(UUID.randomUUID().toString(), response, isFromUser = false)
            _messages.value = _messages.value + botMsg
            _isThinking.value = false
        }
    }

    /**
     * Rule-based plant disease chatbot.
     * In production, replace with a call to your backend LLM API (e.g. Gemini/Claude).
     */
    private fun generateResponse(query: String): String {
        val q = query.lowercase()

        // Greeting
        if (q.any { it.isLetter() } && listOf("hi", "hello", "hey", "مرحبا", "السلام").any { q.contains(it) })
            return "Hello! 🌿 I'm your PlantX AI assistant. Ask me anything about plant diseases, treatments, or care tips!"

        // Knowledge base lookup
        val matched = KnowledgeBase.all.values.firstOrNull { k ->
            q.contains(k.diseaseName.lowercase()) ||
            q.contains(k.plantName.lowercase()) ||
            q.contains(k.arabicName) ||
            q.contains(k.arabicPlantName)
        }

        if (matched != null) {
            return buildString {
                appendLine("**${matched.diseaseName}** (${matched.plantName})")
                appendLine()
                appendLine(matched.description)
                appendLine()
                if (matched.treatment.isNotEmpty()) {
                    appendLine("**Treatment:**")
                    matched.treatment.take(3).forEach { appendLine("• $it") }
                }
                if (matched.prevention.isNotEmpty()) {
                    appendLine()
                    appendLine("**Prevention:**")
                    matched.prevention.take(2).forEach { appendLine("• $it") }
                }
            }
        }

        // Topic-specific answers
        return when {
            listOf("blight", "لفحة").any { q.contains(it) } ->
                "Blight is a serious fungal disease. Apply fungicide immediately (metalaxyl or chlorothalonil), remove infected plant parts, and avoid overhead watering. Early detection is key!"

            listOf("fungicide", "مبيد").any { q.contains(it) } ->
                "Common fungicides for plant diseases:\n• Chlorothalonil — broad spectrum\n• Mancozeb — multi-site action\n• Metalaxyl — for oomycetes (blight)\n• Copper-based — for bacteria & fungi\n\nAlways alternate between fungicide classes to prevent resistance."

            listOf("water", "watering", "ري").any { q.contains(it) } ->
                "Best watering practices:\n• Water at the base of plants\n• Morning watering is ideal\n• Avoid wetting leaves to prevent fungal diseases\n• Use drip irrigation when possible\n• Check soil moisture before watering"

            listOf("fertiliz", "تسمي", "سماد").any { q.contains(it) } ->
                "Fertilization tips:\n• Use balanced NPK for general growth\n• Tomatoes prefer potassium-rich fertilizer during fruiting\n• Avoid over-fertilizing — causes leaf burn\n• Apply slow-release granules for steady nutrition\n• Always water after fertilizing"

            listOf("spray", "رش").any { q.contains(it) } ->
                "Spraying tips:\n• Spray in the early morning or evening\n• Ensure complete coverage including leaf undersides\n• Re-apply after rain\n• Wear protective gear\n• Read label instructions carefully"

            listOf("organic", "عضوي").any { q.contains(it) } ->
                "Organic disease control options:\n• Neem oil — effective against fungi, insects, and mites\n• Copper fungicide — controls bacteria and fungi\n• Baking soda solution (1 tsp/litre) — antifungal\n• Compost tea — boosts plant immunity\n• Companion planting (basil near tomatoes)"

            listOf("prevent", "وقاية").any { q.contains(it) } ->
                "General disease prevention:\n• Rotate crops every 3-4 years\n• Use certified disease-free seeds\n• Space plants for air circulation\n• Remove plant debris after harvest\n• Sanitize tools between plants\n• Monitor plants weekly for early detection"

            listOf("apple", "تفاح").any { q.contains(it) } ->
                "Apple diseases I know about:\n• Apple Scab — fungal spots on leaves and fruit\n• Apple Black Rot — brown rot starting at calyx\n• Cedar Apple Rust — orange spots, requires cedar trees nearby\n\nAsk about any of these specifically for detailed treatment!"

            listOf("tomato", "طماطم").any { q.contains(it) } ->
                "Tomato diseases in my database:\n• Bacterial Spot\n• Early Blight\n• Late Blight (most dangerous!)\n• Leaf Mold\n• Septoria Leaf Spot\n• Spider Mites\n• Target Spot\n• Yellow Leaf Curl Virus\n• Mosaic Virus\n\nAsk about any specific disease for detailed information!"

            listOf("potato", "بطاطس").any { q.contains(it) } ->
                "Potato diseases I know:\n• Early Blight — target-shaped spots\n• Late Blight — the famous famine disease, very dangerous!\n\nFor potatoes: always use certified seed tubers and rotate crops."

            else ->
                "I can help you with:\n🌿 Plant disease identification\n💊 Treatment recommendations\n🛡️ Prevention strategies\n💧 Watering and care tips\n🌱 Fertilization advice\n\nTry asking about a specific disease like 'tomato blight' or 'apple scab', or a general topic like 'how to prevent disease'."
        }
    }
}
