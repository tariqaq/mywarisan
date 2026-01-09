import 'package:flutter/material.dart';

/// CulturaMY brand palette derived from the heritage experience design system.
class AppColors {
  AppColors._();

  // ==================== PRIMARY COLORS ====================
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color brightGold = Color(0xFFFFD700);
  static const Color primaryTeal = Color(0xFF008B8B);
  static const Color lightTeal = Color(0xFF20B2AA);

  // ==================== ACCENT COLORS ====================
  static const Color accentCoral = Color(0xFFE07A5F);
  static const Color accentPink = Color(0xFFFF6B6B);
  static const Color accentBurgundy = Color(0xFF8B0000);
  static const Color accentYellow = Color(0xFFFFC107);

  // ==================== NEUTRAL COLORS ====================
  static const Color darkBackground = Color(0xFF1A1A2E);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // ==================== TEXT COLORS ====================
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textDisabled = Color(0xFFB2BEC3);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ==================== STATUS COLORS ====================
  static const Color success = Color(0xFF00C853);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF2196F3);

  // ==================== CATEGORY COLORS ====================
  static const Color categoryHeritage = primaryTeal;
  static const Color categoryCulinary = accentCoral;
  static const Color categoryCrafts = primaryGold;

  // ==================== UI ELEMENT COLORS ====================
  static const Color border = Color(0xFFDFE6E9);
  static const Color divider = Color(0xFFECF0F1);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGold, brightGold],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryTeal, lightTeal],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentCoral, accentPink],
  );

  static const LinearGradient darkOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x00000000),
      Color(0x80000000),
    ],
  );

  static const MaterialColor primarySwatch = MaterialColor(
    0xFFD4AF37,
    <int, Color>{
      50: Color(0xFFFAF7EF),
      100: Color(0xFFF3ECD7),
      200: Color(0xFFEBDFBD),
      300: Color(0xFFE3D2A2),
      400: Color(0xFFDDC88E),
      500: Color(0xFFD4AF37),
      600: Color(0xFFCFA831),
      700: Color(0xFFC99F2A),
      800: Color(0xFFC39623),
      900: Color(0xFFB98616),
    },
  );

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'heritage':
      case 'tour':
        return categoryHeritage;
      case 'culinary':
      case 'cooking':
      case 'food':
        return categoryCulinary;
      case 'craft':
      case 'workshop':
      case 'arts':
        return categoryCrafts;
      default:
        return primaryGold;
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
      case 'success':
        return success;
      case 'pending':
      case 'processing':
        return warning;
      case 'cancelled':
      case 'failed':
      case 'error':
        return error;
      default:
        return info;
    }
  }

  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
}
