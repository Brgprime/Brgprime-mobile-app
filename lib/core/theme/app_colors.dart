import 'package:flutter/material.dart';

/// BRG Prime — Official Brand Color Palette
/// Dark Navy #1B2540 | Sky Blue #1CA5F6 | White #FFFFFF
class AppColors {
  AppColors._();

  // ─── Brand Core ────────────────────────────────────────────────────────────
  /// Sky Blue — the vibrant brand accent used for CTAs, icons, highlights
  static const Color primary = Color(0xFF1CA5F6);

  /// Lighter sky blue for hover/focus states and subtle tints
  static const Color primaryLight = Color(0xFF6DCBFB);

  /// Slightly deeper sky for pressed / active states
  static const Color primaryDark = Color(0xFF0D8FD9);

  /// Dark Navy — strong heading colour, sidebar, deep backgrounds
  static const Color secondary = Color(0xFF1B2540);

  /// Navy 80 % — for secondary text on light surfaces
  static const Color secondaryVariant = Color(0xFF2D3D63);

  // ─── Backgrounds ───────────────────────────────────────────────────────────
  /// Pure white — cards, modals, input fills
  static const Color white = Color(0xFFFFFFFF);

  /// Off-white scaffold background — keeps heavy-white layouts breathing
  static const Color background = Color(0xFFF4F7FF);

  /// Card / surface — same as white but semantically clear
  static const Color surface = Color(0xFFFFFFFF);

  /// Card background alias
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ─── Text ──────────────────────────────────────────────────────────────────
  /// Navy-based primary text — strong readability on light backgrounds
  static const Color textPrimary = Color(0xFF1B2540);

  /// Muted secondary text
  static const Color textSecondary = Color(0xFF5E6A8A);

  /// Placeholder / caption text
  static const Color textLight = Color(0xFF9AA3BB);

  /// Text on dark / navy surfaces
  static const Color textOnDark = Color(0xFFFFFFFF);

  // ─── Borders ───────────────────────────────────────────────────────────────
  static const Color border = Color(0xFFDDE3F0);
  static const Color borderLight = Color(0xFFEEF2FA);

  // ─── Semantic / Status ─────────────────────────────────────────────────────
  static const Color error = Color(0xFFE63946);
  static const Color success = Color(0xFF2DC875);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF1CA5F6); // alias primary

  // ─── Shadows & Overlays ────────────────────────────────────────────────────
  static const Color cardShadow = Color(0x141B2540); // navy 8 %
  static const Color overlay = Color(0xCC1B2540);    // navy 80 %
  static const Color overlayLight = Color(0x661B2540); // navy 40 %

  // ─── Gradients ─────────────────────────────────────────────────────────────

  /// Sky-blue gradient — splash screens, hero banners, FABs
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1CA5F6), Color(0xFF0D8FD9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Navy gradient — app bars, side drawers, dark section backgrounds
  static const LinearGradient navyGradient = LinearGradient(
    colors: [Color(0xFF2D3D63), Color(0xFF1B2540)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Diagonal hero gradient — navy to sky (signature brand look)
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1B2540), Color(0xFF1CA5F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Soft white-to-offwhite background gradient
  static const LinearGradient lightGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF4F7FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Helpers ───────────────────────────────────────────────────────────────

  /// Returns the primary blue with custom opacity (0.0 – 1.0)
  static Color primaryWithOpacity(double opacity) =>
      primary.withValues(alpha: opacity);

  /// Returns the navy with custom opacity (0.0 – 1.0)
  static Color navyWithOpacity(double opacity) =>
      secondary.withValues(alpha: opacity);
}
