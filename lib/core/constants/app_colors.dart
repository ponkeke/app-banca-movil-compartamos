import 'package:flutter/material.dart';

class AppColors {
  // ── Brand ──
  static const Color primary = Color(0xFFE91E63);
  static const Color primaryDark = Color(0xFFC2185B);
  static const Color primaryLight = Color(0xFFFCE4EC);
  static const Color secondary = Color(0xFFF48FB1);
  static const Color accent = Color(0xFFFFD54F);

  // ── Neutrals ──
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color divider = Color(0xFFEEEEEE);
  static const Color cardBg = Colors.white;
  static const Color inputBg = Color(0xFFF5F5F5);
  static const Color inputBorder = Color(0xFFE0E0E0);
  static const Color shimmerBase = Color(0xFFF0F0F0);
  static const Color shimmerHighlight = Color(0xFFFAFAFA);

  // ── Text ──
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Colors.white;

  // ── Semantic ──
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFFE91E63);

  // ── Gradients ──
  static const List<Color> brandGradient = [Color(0xFFE91E63), Color(0xFFF48FB1)];
  static const List<Color> dashboardGradient = [Color(0xFFE91E63), Color(0xFFC2185B)];
  static const List<Color> buttonGradient = [Color(0xFFE91E63), Color(0xFFF48FB1)];
  static const List<Color> loginGradient = [Color(0xFFE91E63), Color(0xFFC2185B), Color(0xFF880E4F)];
  static const List<Color> successGradient = [Color(0xFF16A34A), Color(0xFF22C55E)];
  static const List<Color> warningGradient = [Color(0xFFF59E0B), Color(0xFFF97316)];
  static const List<Color> errorGradient = [Color(0xFFDC2626), Color(0xFFEF4444)];
  static const List<Color> surfaceGradient = [Color(0xFFFFFFFF), Color(0xFFF8F9FA)];

  // ── Quick Action Colors ──
  static const Color actionTransfer = Color(0xFFE91E63);
  static const Color actionYape = Color(0xFF7C3AED);
  static const Color actionRecarga = Color(0xFF16A34A);
  static const Color actionServicio = Color(0xFFF97316);
  static const Color actionSolicitar = Color(0xFF06B6D4);
  static const Color actionSimular = Color(0xFFFFD54F);
  static const Color actionComprobante = Color(0xFF6B7280);
  static const Color actionContactar = Color(0xFFF48FB1);
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const EdgeInsets screenH = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
  static const EdgeInsets cardPaddingSm = EdgeInsets.all(12);
}
