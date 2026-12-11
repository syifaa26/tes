import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primaryNavy = Color(0xFF0B132B);
  static const Color primaryNavyLight = Color(0xFF1C2541);
  static const Color secondaryTeal = Color(0xFF00B4D8);
  static const Color flameOrange = Color(0xFFFF6B00);
  static const Color flameAmber = Color(0xFFFFB703);
  static const Color background = Color(0xFFF4F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDCE3EC);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color statusAvailable = Color(0xFF10B981);
  static const Color statusCritical = Color(0xFFEF4444);

  static const List<Color> reportChart = [
    secondaryTeal,
    Color(0xFF4361EE),
    flameAmber,
    statusAvailable,
    Color(0xFFEF6C57),
    Color(0xFF8B5CF6),
  ];
}
