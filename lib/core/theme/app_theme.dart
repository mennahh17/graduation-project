import 'package:flutter/material.dart';

// ── Light palette (const) ─────────────────────────────────────────────────────
const kDarkGreen   = Color(0xFF2D6A4F);
const kMedGreen    = Color(0xFF52B788);
const kLightGreen  = Color(0xFFD8F3DC);
const kAccent      = Color(0xFF97B647);
const kBg          = Color(0xFFF2F7EE);
const kCard        = Colors.white;
const kTextDark    = Color(0xFF1B3A2D);
const kTextGrey    = Color(0xFF7A8C82);
const kWater       = Color(0xFF3A9EDD);
const kSun         = Color(0xFFFFB547);
const kDanger      = Color(0xFFE85A5A);
const kWarning     = Color(0xFFE8935A);

// ── Dark palette ──────────────────────────────────────────────────────────────
const kDarkBg        = Color(0xFF0E1810);
const kDarkCard      = Color(0xFF172212);
const kDarkCard2     = Color(0xFF1E2D1A);
const kDarkTextDark  = Color(0xFFE8F5E9);
const kDarkTextGrey  = Color(0xFF8AAF8A);
const kDarkLightGreen = Color(0xFF1A3020);

// ── Context-aware color helpers ───────────────────────────────────────────────
extension AppColorsX on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;

  Color get appBg         => _dark ? kDarkBg        : kBg;
  Color get appCard       => _dark ? kDarkCard       : Colors.white;
  Color get appCard2      => _dark ? kDarkCard2      : Colors.white;
  Color get appTextDark   => _dark ? kDarkTextDark   : kTextDark;
  Color get appTextGrey   => _dark ? kDarkTextGrey   : kTextGrey;
  Color get appLightGreen => _dark ? kDarkLightGreen : kLightGreen;
  Color get appDivider    => _dark ? const Color(0xFF2A3D2A) : kLightGreen;
}

// ── Gradients ─────────────────────────────────────────────────────────────────
const kMainGradient = LinearGradient(
  colors: [kDarkGreen, kMedGreen],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ── TextStyles ────────────────────────────────────────────────────────────────
const kHeading = TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kTextDark);
const kSubtitle = TextStyle(fontSize: 14, color: kTextGrey);
const kLabel    = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kTextDark);

// ── Decoration helpers ────────────────────────────────────────────────────────
BoxDecoration kCardDecoration({double radius = 20}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, 4))],
);

BoxDecoration kGradientDecoration({double radius = 20}) => BoxDecoration(
  gradient: kMainGradient,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [BoxShadow(color: kDarkGreen.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
);

InputDecoration kInputDecoration(String hint, {IconData? icon}) => InputDecoration(
  hintText: hint,
  hintStyle: TextStyle(color: kTextGrey, fontSize: 14),
  prefixIcon: icon != null ? Icon(icon, color: kTextGrey, size: 20) : null,
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLightGreen, width: 1.2)),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kMedGreen, width: 1.5)),
);
