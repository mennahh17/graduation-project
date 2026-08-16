import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static final ThemeProvider _instance = ThemeProvider._internal();
  factory ThemeProvider() => _instance;
  ThemeProvider._internal();

  bool _isDark = false;
  bool get isDark => _isDark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('dark_mode') ?? false;
    notifyListeners();
  }

  Future<void> toggle() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDark);
    notifyListeners();
  }

  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF2F7EE),
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D6A4F),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2D6A4F),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            splashFactory: InkRipple.splashFactory,
          ).copyWith(
            overlayColor: WidgetStateProperty.all(
              Colors.white.withValues(alpha: 0.25),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom().copyWith(
            overlayColor: WidgetStateProperty.all(
              const Color(0xFF2D6A4F).withValues(alpha: 0.15),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom().copyWith(
            overlayColor: WidgetStateProperty.all(
              const Color(0xFF2D6A4F).withValues(alpha: 0.12),
            ),
          ),
        ),
      );

  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1810),
        fontFamily: 'Roboto',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF52B788),
          secondary: Color(0xFF2D6A4F),
          surface: Color(0xFF172212),
          onSurface: Color(0xFFE8F5E9),
          onPrimary: Colors.white,
          background: Color(0xFF0E1810),
          onBackground: Color(0xFFE8F5E9),
        ),
        cardColor: const Color(0xFF172212),
        dialogBackgroundColor: const Color(0xFF1A2D1A),
        bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xFF172212)),
        dividerColor: const Color(0xFF2A3D2A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E1810),
          foregroundColor: Color(0xFFE8F5E9),
          elevation: 0,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.all(const Color(0xFF52B788)),
          trackColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? const Color(0xFF2D6A4F)
                  : const Color(0xFF2A3D2A)),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Color(0xFF1E2D1A),
        ),
      );
}
