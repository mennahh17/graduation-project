package com.plantx.disease.presentation.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

// ── Brand colors ──────────────────────────────────────────────────────────────
val Green10  = Color(0xFF002106)
val Green20  = Color(0xFF003910)
val Green30  = Color(0xFF00531A)
val Green40  = Color(0xFF006D26)
val Green80  = Color(0xFF72DC73)
val Green90  = Color(0xFF8EFAAD) // soft mint
val GreenPrimary = Color(0xFF2E7D32)
val GreenLight   = Color(0xFF60AD5E)
val GreenDark    = Color(0xFF005005)

val RedError = Color(0xFFB00020)
val OrangeSevere = Color(0xFFE65100)
val AmberMild    = Color(0xFFF57F17)

private val LightColorScheme = lightColorScheme(
    primary          = GreenPrimary,
    onPrimary        = Color.White,
    primaryContainer = Color(0xFFC8E6C9),
    onPrimaryContainer = Green10,
    secondary        = Color(0xFF52796F),
    onSecondary      = Color.White,
    secondaryContainer = Color(0xFFD0EDE4),
    background       = Color(0xFFF6FBF4),
    onBackground     = Color(0xFF1A1C18),
    surface          = Color(0xFFF6FBF4),
    onSurface        = Color(0xFF1A1C18),
    surfaceVariant   = Color(0xFFDDE5D9),
    error            = RedError,
)

private val DarkColorScheme = darkColorScheme(
    primary          = Green80,
    onPrimary        = Green20,
    primaryContainer = Green30,
    onPrimaryContainer = Green90,
    secondary        = Color(0xFF84BDB3),
    onSecondary      = Color(0xFF003732),
    secondaryContainer = Color(0xFF1F4E48),
    background       = Color(0xFF1A1C18),
    onBackground     = Color(0xFFE2E3DC),
    surface          = Color(0xFF1A1C18),
    onSurface        = Color(0xFFE2E3DC),
    surfaceVariant   = Color(0xFF3F4A3C),
    error            = Color(0xFFCF6679),
)

@Composable
fun PlantXTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    val colors = if (darkTheme) DarkColorScheme else LightColorScheme

    MaterialTheme(
        colorScheme = colors,
        typography  = PlantXTypography,
        content     = content,
    )
}
