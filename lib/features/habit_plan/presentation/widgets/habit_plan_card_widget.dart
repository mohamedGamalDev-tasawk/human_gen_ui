import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';


/// Displays a single AI-proposed habit plan with Accept / Adjust / Skip actions.
///
/// **Design tokens:**
/// - Left-side gradient accent strip matching the difficulty colour.
/// - Rationale in italic secondary text — this is the "personal touch."
/// - Accepted state: primary checkmark + confirmation label, buttons hidden.
/// - Skipped state: smooth opacity fade-out via [AnimatedOpacity].
class HabitPlanCardWidget extends StatelessWidget {
  final String name;
  final String rationale;
  final String cadence;
  final List<String> customDays;
  final String difficulty;
  final String? targetTime;
  final bool isAccepted;
  final bool isSkipped;
  final VoidCallback? onAccept;
  final VoidCallback? onAdjust;
  final VoidCallback? onSkip;

  const HabitPlanCardWidget({
    super.key,
    required this.name,
    required this.rationale,
    required this.cadence,
    this.customDays = const [],
    required this.difficulty,
    this.targetTime,
    this.isAccepted = false,
    this.isSkipped = false,
    this.onAccept,
    this.onAdjust,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isSkipped ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 400),
      child: _CardBody(
        name: name,
        rationale: rationale,
        cadence: cadence,
        customDays: customDays,
        difficulty: difficulty,
        targetTime: targetTime,
        isAccepted: isAccepted,
        isSkipped: isSkipped,
        onAccept: onAccept,
        onAdjust: onAdjust,
        onSkip: onSkip,
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.name,
    required this.rationale,
    required this.cadence,
    required this.customDays,
    required this.difficulty,
    this.targetTime,
    required this.isAccepted,
    required this.isSkipped,
    this.onAccept,
    this.onAdjust,
    this.onSkip,
  });

  final String name;
  final String rationale;
  final String cadence;
  final List<String> customDays;
  final String difficulty;
  final String? targetTime;
  final bool isAccepted;
  final bool isSkipped;
  final VoidCallback? onAccept;
  final VoidCallback? onAdjust;
  final VoidCallback? onSkip;

  Color get _accentColor => switch (difficulty) {
        'easy' => const Color(0xFF34C759),
        'medium' => const Color(0xFFFF9500),
        'hard' => const Color(0xFFFF3B30),
        _ => const Color(0xFF007AFF),
      };

  String _formatCadence(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (cadence) {
      'daily' => l10n.habitPlanFreqDaily,
      'weekdays' => l10n.habitPlanFreqWeekdays,
      'weekly' => l10n.habitPlanFreqWeekly,
      'custom' => customDays.join(', '),
      _ => cadence,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: cs.shadow.withAlpha(10),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left accent strip — colour-coded by difficulty.
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _accentColor,
                    _accentColor.withAlpha(160),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Header(
                      name: name,
                      isAccepted: isAccepted,
                      theme: theme,
                    ),
                    const SizedBox(height: 8),
                    _Rationale(rationale: rationale, theme: theme),
                    const SizedBox(height: 12),
                    _InfoRow(
                      cadenceLabel: _formatCadence(context),
                      difficulty: difficulty,
                      targetTime: targetTime,
                      accentColor: _accentColor,
                      theme: theme,
                    ),
                    const SizedBox(height: 16),
                    if (isAccepted)
                      _AcceptedLabel(theme: theme, l10n: l10n)
                    else if (!isSkipped)
                      _ActionRow(
                        onAccept: onAccept,
                        onAdjust: onAdjust,
                        onSkip: onSkip,
                        l10n: l10n,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.isAccepted,
    required this.theme,
  });

  final String name;
  final bool isAccepted;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
        if (isAccepted) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.check_circle_rounded,
            color: theme.colorScheme.primary,
            size: 22,
          ),
        ],
      ],
    );
  }
}

class _Rationale extends StatelessWidget {
  const _Rationale({required this.rationale, required this.theme});

  final String rationale;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      rationale,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
        height: 1.5,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.cadenceLabel,
    required this.difficulty,
    required this.targetTime,
    required this.accentColor,
    required this.theme,
  });

  final String cadenceLabel;
  final String difficulty;
  final String? targetTime;
  final Color accentColor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        _InfoChip(
          icon: Icons.repeat_rounded,
          label: cadenceLabel,
          theme: theme,
        ),
        _DifficultyChip(
          difficulty: difficulty,
          accentColor: accentColor,
          theme: theme,
        ),
        if (targetTime != null)
          _InfoChip(
            icon: Icons.access_time_rounded,
            label: targetTime!,
            theme: theme,
          ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.theme,
  });

  final IconData icon;
  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.difficulty,
    required this.accentColor,
    required this.theme,
  });

  final String difficulty;
  final Color accentColor;
  final ThemeData theme;

  String _label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (difficulty) {
      'easy' => l10n.habitPlanDiffEasy,
      'medium' => l10n.habitPlanDiffMedium,
      'hard' => l10n.habitPlanDiffHard,
      _ => difficulty,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: accentColor.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withAlpha(70), width: 0.8),
      ),
      child: Text(
        _label(context),
        style: theme.textTheme.labelSmall?.copyWith(
          color: accentColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AcceptedLabel extends StatelessWidget {
  const _AcceptedLabel({required this.theme, required this.l10n});

  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.check_rounded,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Text(
          l10n.habitPlanAdded,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    this.onAccept,
    this.onAdjust,
    this.onSkip,
    required this.l10n,
  });

  final VoidCallback? onAccept;
  final VoidCallback? onAdjust;
  final VoidCallback? onSkip;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onAccept,
            child: Text(l10n.habitPlanAccept),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: onAdjust,
          child: Text(l10n.habitPlanAdjust),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: Text(l10n.habitPlanSkip),
        ),
      ],
    );
  }
}
