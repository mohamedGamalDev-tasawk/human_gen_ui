import 'package:flutter/material.dart';

/// Design token colour palette for the AI Habit Coach — Egyptian market edition.
///
/// Inspired by three iconic Egyptian visual languages:
///
/// 1. **Egyptian Turquoise** (`primary`) — the ancient stone of health and
///    protection; bridges heritage and modern wellness.
/// 2. **Pharaonic Gold** (`gold`) — achievement, streak milestones, and premium
///    moments in the app.
/// 3. **Nile Deep Blue** (`nile`) — trust, depth, and calm; used for information
///    surfaces and the AI chat layer.
///
/// The full warm-sand background avoids pure white, giving the app a premium,
/// tactile feel on Egyptian device screens in bright daylight.
///
/// Access from widgets via [AppThemeExtension] — never hard-code these values
/// directly in widget files.
abstract final class AppColors {
  // -------------------------------------------------------------------------
  // Primary — Egyptian Turquoise
  // -------------------------------------------------------------------------

  /// Seed colour for Material 3 colour scheme generation.
  static const Color primarySeed = Color(0xFF00695C);

  static const Color primary = Color(0xFF00796B); // Teal 700
  static const Color primaryLight = Color(0xFF00897B); // Teal 600
  static const Color primaryDark = Color(0xFF004D40); // Teal 900
  static const Color primaryContainer = Color(0xFFB2DFDB);
  static const Color primaryContainerDark = Color(0xFF00362E);

  // -------------------------------------------------------------------------
  // Accent — Pharaonic Gold
  // -------------------------------------------------------------------------

  static const Color gold = Color(0xFFF9A825); // Amber 800
  static const Color goldBright = Color(0xFFFFCC02); // Vivid gold for glow fx
  static const Color goldMuted = Color(0xFFFFECB3); // Amber 100 — light tint
  static const Color goldDark = Color(0xFFF57F17); // Amber 900

  // -------------------------------------------------------------------------
  // Secondary — Nile Deep Blue
  // -------------------------------------------------------------------------

  static const Color nile = Color(0xFF1565C0); // Blue 800
  static const Color nileLight = Color(0xFF1976D2); // Blue 700
  static const Color nileMuted = Color(0xFFBBDEFB); // Blue 100

  // -------------------------------------------------------------------------
  // Backgrounds — warm sand, not pure white
  // -------------------------------------------------------------------------

  /// Light mode page background — warm sand.
  static const Color backgroundLight = Color(0xFFF5F2EB);

  /// Light mode card / surface.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Elevated surface (drawer, modal sheet) in light mode.
  static const Color surfaceVariantLight = Color(0xFFECE9E1);

  /// Dark mode page background — deep Egyptian night sky.
  static const Color backgroundDark = Color(0xFF0C1622);

  /// Dark mode card / surface.
  static const Color surfaceDark = Color(0xFF162030);

  /// Elevated surface in dark mode.
  static const Color surfaceVariantDark = Color(0xFF1E2D40);

  // -------------------------------------------------------------------------
  // Semantic colours
  // -------------------------------------------------------------------------

  /// Positive feedback — habit completed, streak alive.
  static const Color success = Color(0xFF2E7D32); // Green 800
  static const Color successLight = Color(0xFF43A047); // Green 600
  static const Color successContainer = Color(0xFFC8E6C9);
  static const Color successContainerDark = Color(0xFF1B5E20);

  /// Warning — habit overdue, low streak risk.
  static const Color warning = Color(0xFFE65100); // Deep Orange 900
  static const Color warningContainer = Color(0xFFFFE0B2);

  /// Error / destructive action.
  static const Color error = Color(0xFFB71C1C); // Red 900
  static const Color errorContainer = Color(0xFFFFCDD2);

  // -------------------------------------------------------------------------
  // AI Chat surface
  // -------------------------------------------------------------------------

  /// AI coach message bubble — light mode.
  static const Color aiBubbleLight = Color(0xFFE8F5E9); // soft green

  /// AI coach message bubble — dark mode.
  static const Color aiBubbleDark = Color(0xFF1B3A28);

  /// User message bubble — light mode.
  static const Color userBubbleLight = Color(0xFFE3F2FD); // soft blue

  /// User message bubble — dark mode.
  static const Color userBubbleDark = Color(0xFF0D253F);

  // -------------------------------------------------------------------------
  // Text
  // -------------------------------------------------------------------------

  static const Color textPrimaryLight = Color(0xFF1A1E2C);
  static const Color textSecondaryLight = Color(0xFF525870);
  static const Color textDisabledLight = Color(0xFFAAABBB);

  static const Color textPrimaryDark = Color(0xFFF0F2FA);
  static const Color textSecondaryDark = Color(0xFFAAB4C8);
  static const Color textDisabledDark = Color(0xFF505868);

  // -------------------------------------------------------------------------
  // Stroke / divider
  // -------------------------------------------------------------------------

  static const Color strokeLight = Color(0xFFDDDAD2);
  static const Color strokeDark = Color(0xFF2A3648);

  // -------------------------------------------------------------------------
  // Streak glow effect (used with BoxShadow)
  // -------------------------------------------------------------------------

  /// Semi-transparent gold for the streak-count glow shadow.
  static const Color streakGlow = Color(0x55F9A825);

  /// Semi-transparent teal for primary action button glow.
  static const Color primaryGlow = Color(0x4400796B);
}
