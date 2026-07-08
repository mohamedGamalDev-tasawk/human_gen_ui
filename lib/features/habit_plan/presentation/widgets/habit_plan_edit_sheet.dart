import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/habit_plan_proposal.dart';

/// Modal bottom sheet allowing the user to tweak a proposed habit.
///
/// Features two modes:
/// 1. Basic properties: cadence and difficulty dropdowns (saves locally).
/// 2. "Ask AI" tab: free-text field to describe a more complex change
///    (triggers an AI regeneration for this specific card).
class HabitPlanEditSheet extends StatefulWidget {
  final HabitPlanProposal proposal;
  final void Function(String cadence, String difficulty, String? targetTime) onSave;
  final void Function(String freeText) onFreeTextSubmit;

  const HabitPlanEditSheet({
    super.key,
    required this.proposal,
    required this.onSave,
    required this.onFreeTextSubmit,
  });

  /// Helper to show this sheet.
  static Future<void> show(
    BuildContext context, {
    required HabitPlanProposal proposal,
    required void Function(String cadence, String difficulty, String? targetTime) onSave,
    required void Function(String freeText) onFreeTextSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: HabitPlanEditSheet(
          proposal: proposal,
          onSave: onSave,
          onFreeTextSubmit: onFreeTextSubmit,
        ),
      ),
    );
  }

  @override
  State<HabitPlanEditSheet> createState() => _HabitPlanEditSheetState();
}

class _HabitPlanEditSheetState extends State<HabitPlanEditSheet> {
  late String _cadence;
  late String _difficulty;
  late TextEditingController _targetTimeController;
  late TextEditingController _freeTextController;

  @override
  void initState() {
    super.initState();
    _cadence = widget.proposal.cadence;
    _difficulty = widget.proposal.difficulty;
    _targetTimeController = TextEditingController(text: widget.proposal.targetTime);
    _freeTextController = TextEditingController();
  }

  @override
  void dispose() {
    _targetTimeController.dispose();
    _freeTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return DefaultTabController(
      length: 2,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withAlpha(50),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                l10n.habitPlanEditTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              labelColor: cs.primary,
              unselectedLabelColor: cs.onSurfaceVariant,
              indicatorColor: cs.primary,
              tabs: [
                Tab(text: l10n.habitPlanEditTabSettings),
                Tab(text: l10n.habitPlanEditTabAi),
              ],
            ),
            SizedBox(
              height: 320, // Fixed height for content area
              child: TabBarView(
                children: [
                  _ManualSettingsTab(
                    cadence: _cadence,
                    difficulty: _difficulty,
                    targetTimeController: _targetTimeController,
                    onCadenceChanged: (v) => setState(() => _cadence = v!),
                    onDifficultyChanged: (v) => setState(() => _difficulty = v!),
                    onSave: () {
                      final time = _targetTimeController.text.trim();
                      widget.onSave(
                        _cadence,
                        _difficulty,
                        time.isEmpty ? null : time,
                      );
                      Navigator.pop(context);
                    },
                    l10n: l10n,
                  ),
                  _AiAdjustmentTab(
                    controller: _freeTextController,
                    onUpdate: () {
                      final text = _freeTextController.text.trim();
                      if (text.isNotEmpty) {
                        widget.onFreeTextSubmit(text);
                        Navigator.pop(context);
                      }
                    },
                    l10n: l10n,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManualSettingsTab extends StatelessWidget {
  final String cadence;
  final String difficulty;
  final TextEditingController targetTimeController;
  final ValueChanged<String?> onCadenceChanged;
  final ValueChanged<String?> onDifficultyChanged;
  final VoidCallback onSave;
  final AppLocalizations l10n;

  const _ManualSettingsTab({
    required this.cadence,
    required this.difficulty,
    required this.targetTimeController,
    required this.onCadenceChanged,
    required this.onDifficultyChanged,
    required this.onSave,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        DropdownButtonFormField<String>(
          initialValue: cadence,
          decoration: InputDecoration(
            labelText: l10n.habitPlanEditFreqLabel,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'daily', child: Text(l10n.habitPlanFreqDaily)),
            DropdownMenuItem(value: 'weekdays', child: Text(l10n.habitPlanFreqWeekdays)),
            DropdownMenuItem(value: 'weekly', child: Text(l10n.habitPlanFreqWeekly)),
            DropdownMenuItem(value: 'custom', child: Text(l10n.habitPlanFreqCustom)),
          ],
          onChanged: onCadenceChanged,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: difficulty,
          decoration: InputDecoration(
            labelText: l10n.habitPlanEditDiffLabel,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'easy', child: Text(l10n.habitPlanDiffEasy)),
            DropdownMenuItem(value: 'medium', child: Text(l10n.habitPlanDiffMedium)),
            DropdownMenuItem(value: 'hard', child: Text(l10n.habitPlanDiffHard)),
          ],
          onChanged: onDifficultyChanged,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: targetTimeController,
          decoration: InputDecoration(
            labelText: l10n.habitPlanEditTimeLabel,
            hintText: l10n.habitPlanEditTimeHint,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: onSave,
          child: Text(l10n.habitPlanEditSave),
        ),
      ],
    );
  }
}

class _AiAdjustmentTab extends StatelessWidget {
  const _AiAdjustmentTab({
    required this.controller,
    required this.onUpdate,
    required this.l10n,
  });

  final TextEditingController controller;
  final VoidCallback onUpdate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.habitPlanEditAiDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l10n.habitPlanEditAiHint,
              alignLabelWithHint: true,
            ),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: onUpdate,
            icon: const Icon(Icons.auto_awesome_rounded),
            label: Text(l10n.habitPlanEditAiUpdate),
          ),
        ],
      ),
    );
  }
}
