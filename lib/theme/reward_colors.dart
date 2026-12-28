import 'package:flutter/material.dart';

/// Centralized palette for both appearance modes.
/// The active palette is switched before MaterialApp builds its first frame.
abstract final class RewardColors {
  static bool isDark = true;

  static Color get background => isDark ? const Color(0xFF0F1424) : const Color(0xFFF4F7FB);
  static Color get surface => isDark ? const Color(0xFF1B2740) : const Color(0xFFFFFFFF);
  static Color get selected => isDark ? const Color(0xFF26344F) : const Color(0xFFEAF0F6);
  static Color get primary => isDark ? const Color(0xFF00E5FF) : const Color(0xFF007C91);
  static Color get onPrimary => isDark ? const Color(0xFF0F1424) : const Color(0xFFFFFFFF);
  static Color get text => isDark ? const Color(0xFFF4F7FB) : const Color(0xFF172033);
  static Color get muted => isDark ? const Color(0xFFB4C0D6) : const Color(0xFF536176);
  static Color get reward => isDark ? const Color(0xFFFFD27A) : const Color(0xFF946200);
  static Color get success => isDark ? const Color(0xFF6EE7A0) : const Color(0xFF147D46);
  static Color get reserved => isDark ? const Color(0xFFFFB74D) : const Color(0xFF995500);
  static Color get error => isDark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);
  static Color get outline => isDark ? const Color(0xFF40516F) : const Color(0xFFCAD3DF);
}
