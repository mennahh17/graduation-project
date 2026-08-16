package com.plantx.disease.presentation.ui.chatbot

import androidx.compose.animation.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import androidx.hilt.navigation.compose.hiltViewModel
import com.plantx.disease.domain.model.ChatMessage
import com.plantx.disease.presentation.theme.GreenPrimary

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ChatbotScreen(
    vm: ChatbotViewModel = hiltViewModel(),
    language: String,
    onBack: () -> Unit,
) {
    val isAr = language == "ar"
    var input by remember { mutableStateOf("") }
    val messages by vm.messages.collectAsState()
    val isThinking by vm.isThinking.collectAsState()
    val listState = rememberLazyListState()

    LaunchedEffect(messages.size) {
        if (messages.isNotEmpty()) listState.animateScrollToItem(messages.size - 1)
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text("🌿", fontSize = 24.sp)
                        Spacer(Modifier.width(8.dp))
                        Column {
                            Text(if (isAr) "مساعد النباتات الذكي" else "PlantX AI Assistant",
                                style = MaterialTheme.typography.titleMedium)
                            Text(if (isAr) "متصل" else "Online",
                                style = MaterialTheme.typography.labelSmall, color = GreenPrimary)
                        }
                    }
                },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null) } },
            )
        },
        bottomBar = {
            Surface(tonalElevation = 4.dp) {
                Row(
                    Modifier.padding(8.dp).navigationBarsPadding(),
                    verticalAlignment = Alignment.Bottom,
                ) {
                    OutlinedTextField(
                        value = input,
                        onValueChange = { input = it },
                        modifier = Modifier.weight(1f),
                        placeholder = { Text(if (isAr) "اكتب سؤالك..." else "Ask about plants...") },
                        shape = RoundedCornerShape(24.dp),
                        maxLines = 4,
                    )
                    Spacer(Modifier.width(8.dp))
                    IconButton(
                        onClick = {
                            if (input.isNotBlank()) {
                                vm.sendMessage(input)
                                input = ""
                            }
                        },
                        modifier = Modifier
                            .size(48.dp)
                            .background(GreenPrimary, CircleShape),
                        enabled = !isThinking && input.isNotBlank(),
                    ) {
                        Icon(Icons.Default.Send, "Send", tint = Color.White)
                    }
                }
            }
        }
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding)) {
            if (messages.isEmpty()) {
                // Welcome screen
                Column(
                    Modifier.fillMaxSize().padding(24.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center,
                ) {
                    Text("🌿", fontSize = 64.sp)
                    Spacer(Modifier.height(16.dp))
                    Text(if (isAr) "مساعدك في عالم النباتات" else "Your Plant Care Expert",
                        style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(8.dp))
                    Text(
                        if (isAr) "اسألني عن أمراض النباتات، العلاجات، الوقاية، أو أي شيء عن الزراعة"
                        else "Ask me about plant diseases, treatments, prevention, or any agriculture tips",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onBackground.copy(0.7f),
                    )
                    Spacer(Modifier.height(24.dp))

                    // Suggestion chips
                    val suggestions = if (isAr) listOf(
                        "كيف أعالج لفحة الطماطم؟",
                        "ما هي أعراض التبقع البكتيري؟",
                        "كيف أحمي نباتاتي من الصدأ؟",
                        "متى أتوقع ظهور الآفات؟",
                    ) else listOf(
                        "How to treat tomato blight?",
                        "What are bacterial spot symptoms?",
                        "How do I prevent apple scab?",
                        "When should I spray fungicide?",
                    )

                    suggestions.forEach { s ->
                        SuggestionChip(
                            onClick = { vm.sendMessage(s); },
                            label = { Text(s) },
                            modifier = Modifier.padding(4.dp),
                        )
                    }
                }
            } else {
                LazyColumn(
                    state = listState,
                    contentPadding = PaddingValues(16.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                    modifier = Modifier.weight(1f),
                ) {
                    items(messages, key = { it.id }) { msg ->
                        ChatBubble(msg)
                    }
                    if (isThinking) {
                        item {
                            TypingIndicator()
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ChatBubble(message: ChatMessage) {
    val isUser = message.isFromUser
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = if (isUser) Arrangement.End else Arrangement.Start,
    ) {
        if (!isUser) {
            Text("🌿", fontSize = 20.sp, modifier = Modifier.padding(top = 4.dp, end = 4.dp))
        }
        Surface(
            color = if (isUser) GreenPrimary else MaterialTheme.colorScheme.surfaceVariant,
            shape = RoundedCornerShape(
                topStart = 16.dp, topEnd = 16.dp,
                bottomStart = if (isUser) 16.dp else 4.dp,
                bottomEnd   = if (isUser) 4.dp  else 16.dp,
            ),
            modifier = Modifier.widthIn(max = 280.dp),
        ) {
            Text(
                text = message.content,
                modifier = Modifier.padding(12.dp),
                color = if (isUser) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodyMedium,
            )
        }
    }
}

@Composable
private fun TypingIndicator() {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text("🌿", fontSize = 20.sp, modifier = Modifier.padding(end = 4.dp))
        Surface(
            color = MaterialTheme.colorScheme.surfaceVariant,
            shape = RoundedCornerShape(16.dp),
        ) {
            Text("...", modifier = Modifier.padding(horizontal = 16.dp, vertical = 10.dp),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
