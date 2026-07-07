import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Custom design tokens that live outside Material 3's standard [ColorScheme].
///
/// Access from any widget with:
/// ```dart
/// final ext = Theme.of(context).extension<AppThemeExtension>()!;
/// Container(color: ext.gold)
/// ```
///
/// Registered in both [AppTheme.light] and [AppTheme.dark] via
/// `ThemeData.extensions`.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.gold,
    required this.goldBright,
    required this.goldMuted,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.nile,
    required this.streakGlow,
    required this.primaryGlow,
    required this.aiBubble,
    required this.userBubble,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.stroke,
    required this.background,
    required this.surfaceVariant,
  });

  /// Pharaonic gold — achievement, streak milestones, premium moments.
  final Color gold;

  /// Vivid gold used for glow animations on streak badges.
  final Color goldBright;

  /// Muted gold chip/tag backgrounds.
  final Color goldMuted;

  /// Positive feedback — completed habits.
  final Color success;

  /// Light tint for success containers (icon backgrounds, banners).
  final Color successContainer;

  /// Warning — overdue habit, low streak risk.
  final Color warning;

  /// Nile deep blue — AI conversation layer, info surfaces.
  final Color nile;

  /// Box-shadow colour for streak count glow effect.
  final Color streakGlow;

  /// Box-shadow colour for primary action glow effect.
  final Color primaryGlow;

  /// AI coach chat bubble background.
  final Color aiBubble;

  /// User chat bubble background.
  final Color userBubble;

  /// Primary text colour.
  final Color textPrimary;

  /// Secondary / caption text colour.
  final Color textSecondary;

  /// Disabled / placeholder text colour.
  final Color textDisabled;

  /// Divider and card stroke colour.
  final Color stroke;

  /// Page-level background (warm sand light / deep night dark).
  final Color background;

  /// Elevated surface (modal sheets, drawers).
  final Color surfaceVariant;

  // ---------------------------------------------------------------------------
  // Light preset
  // ---------------------------------------------------------------------------

  static const AppThemeExtension light = AppThemeExtension(
    gold: AppColors.gold,
    goldBright: AppColors.goldBright,
    goldMuted: AppColors.goldMuted,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    warning: AppColors.warning,
    nile: AppColors.nile,
    streakGlow: AppColors.streakGlow,
    primaryGlow: AppColors.primaryGlow,
    aiBubble: AppColors.aiBubbleLight,
    userBubble: AppColors.userBubbleLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    textDisabled: AppColors.textDisabledLight,
    stroke: AppColors.strokeLight,
    background: AppColors.backgroundLight,
    surfaceVariant: AppColors.surfaceVariantLight,
  );

  // ---------------------------------------------------------------------------
  // Dark preset
  // ---------------------------------------------------------------------------

  static const AppThemeExtension dark = AppThemeExtension(
    gold: AppColors.gold,
    goldBright: AppColors.goldBright,
    goldMuted: AppColors.goldDark,
    success: AppColors.successLight,
    successContainer: AppColors.successContainerDark,
    warning: AppColors.warning,
    nile: AppColors.nileLight,
    streakGlow: AppColors.streakGlow,
    primaryGlow: AppColors.primaryGlow,
    aiBubble: AppColors.aiBubbleDark,
    userBubble: AppColors.userBubbleDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    textDisabled: AppColors.textDisabledDark,
    stroke: AppColors.strokeDark,
    background: AppColors.backgroundDark,
    surfaceVariant: AppColors.surfaceVariantDark,
  );

  // ---------------------------------------------------------------------------
  // ThemeExtension contract
  // ---------------------------------------------------------------------------

  @override
  AppThemeExtension copyWith({
    Color? gold,
    Color? goldBright,
    Color? goldMuted,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? nile,
    Color? streakGlow,
    Color? primaryGlow,
    Color? aiBubble,
    Color? userBubble,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? stroke,
    Color? background,
    Color? surfaceVariant,
  }) =>
      AppThemeExtension(
        gold: gold ?? this.gold,
        goldBright: goldBright ?? this.goldBright,
        goldMuted: goldMuted ?? this.goldMuted,
        success: success ?? this.success,
        successContainer: successContainer ?? this.successContainer,
        warning: warning ?? this.warning,
        nile: nile ?? this.nile,
        streakGlow: streakGlow ?? this.streakGlow,
        primaryGlow: primaryGlow ?? this.primaryGlow,
        aiBubble: aiBubble ?? this.aiBubble,
        userBubble: userBubble ?? this.userBubble,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textDisabled: textDisabled ?? this.textDisabled,
        stroke: stroke ?? this.stroke,
        background: background ?? this.background,
        surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      );

  @override
  AppThemeExtension lerp(
    ThemeExtension<AppThemeExtension>? other,
    double t,
  ) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      gold: Color.lerp(gold, other.gold, t)!,
      goldBright: Color.lerp(goldBright, other.goldBright, t)!,
      goldMuted: Color.lerp(goldMuted, other.goldMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      nile: Color.lerp(nile, other.nile, t)!,
      streakGlow: Color.lerp(streakGlow, other.streakGlow, t)!,
      primaryGlow: Color.lerp(primaryGlow, other.primaryGlow, t)!,
      aiBubble: Color.lerp(aiBubble, other.aiBubble, t)!,
      userBubble: Color.lerp(userBubble, other.userBubble, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      stroke: Color.lerp(stroke, other.stroke, t)!,
      background: Color.lerp(background, other.background, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
    );
  }
}
