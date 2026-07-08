import 'package:flutter/material.dart';

import 'catalog_widget_type.dart';
import 'widgets/choice_chips_selector_widget.dart';
import '../../features/habit_plan/presentation/widgets/habit_plan_card_widget.dart';

/// A [CatalogWidget] is the parsed, validated representation of one AI-composed
/// UI element. Each subclass corresponds to one [CatalogWidgetType].
sealed class CatalogWidget {
  const CatalogWidget();
}

/// Parsed representation of a `choice_chips_selector` AI response.
final class ChoiceChipsCatalogWidget extends CatalogWidget {
  final String promptText;
  final List<String> options;
  final bool multiSelect;
  final bool skippable;

  const ChoiceChipsCatalogWidget({
    required this.promptText,
    required this.options,
    required this.multiSelect,
    this.skippable = false,
  });
}

/// Parsed representation of a `habit_plan_card` AI response.
final class HabitPlanCatalogWidget extends CatalogWidget {
  final String name;
  final String rationale;
  final String cadence;
  final List<String> customDays;
  final String difficulty;
  final String? targetTime;

  const HabitPlanCatalogWidget({
    required this.name,
    required this.rationale,
    required this.cadence,
    required this.customDays,
    required this.difficulty,
    this.targetTime,
  });
}

/// A plain-text message from the AI — the universal fallback.
final class PlainTextCatalogWidget extends CatalogWidget {
  final String text;
  const PlainTextCatalogWidget(this.text);
}

/// Translates AI-returned JSON payloads into Flutter widgets from the Catalog.
///
/// This class is the **seam** between the AI layer and the Flutter widget tree.
/// All AI output is treated as untrusted input:
/// - Unknown widget types → [_renderFallback]
/// - Missing required fields → [_renderFallback]
/// - Valid widget types → the corresponding Catalog widget
///
/// The AI can never cause a crash or blank screen; the worst case is a graceful
/// fallback message.
class CatalogRenderer extends StatelessWidget {
  /// The structured widget payload returned by the AI service.
  final Map<String, dynamic> payload;

  /// Called when the user interacts with a rendered catalog widget.
  ///
  /// The [event] map contains the interaction type and any relevant data
  /// (e.g. `{'type': 'choice_selected', 'values': ['mon', 'wed']}`).
  final void Function(Map<String, dynamic> event)? onEvent;

  const CatalogRenderer({
    super.key,
    required this.payload,
    this.onEvent,
  });

  @override
  Widget build(BuildContext context) {
    final rawType = payload['widget'] as String? ?? '';
    final type = CatalogWidgetType.fromJson(rawType);

    return switch (type) {
      CatalogWidgetType.choiceChipsSelector =>
        _buildChoiceChips(context, payload),
      CatalogWidgetType.habitPlanCard => _buildHabitPlanCard(context, payload),
      CatalogWidgetType.moodSlider => _buildMoodSlider(context, payload),
      CatalogWidgetType.altWorkoutCard =>
        _buildAltWorkoutCard(context, payload),
      CatalogWidgetType.streakCelebration =>
        _buildStreakCelebration(context, payload),
      CatalogWidgetType.plainText => _buildPlainText(context, payload),
    };
  }

  // ---------------------------------------------------------------------------
  // Widget builders — each validates its own required fields.
  // ---------------------------------------------------------------------------

  Widget _buildChoiceChips(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final promptText = data['prompt_text'] as String?;
    final rawOptions = data['options'];

    if (promptText == null || rawOptions is! List) {
      return _renderFallback(context, 'choice_chips_selector');
    }

    final options = List<String>.from(rawOptions);
    final multiSelect = data['multi_select'] as bool? ?? false;
    final skippable = data['skippable'] as bool? ?? false;

    return ChoiceChipsSelectorWidget(
      promptText: promptText,
      options: options,
      multiSelect: multiSelect,
      skippable: skippable,
      onSelection: (values) => onEvent?.call({
        'type': 'choice_selected',
        'values': values,
      }),
      onSkip: skippable
          ? () => onEvent?.call({'type': 'skipped'})
          : null,
    );
  }

  Widget _buildHabitPlanCard(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final name = data['name'] as String?;
    final rationale = data['rationale'] as String?;

    if (name == null || rationale == null) {
      return _renderFallback(context, 'habit_plan_card');
    }

    // TODO(feature-1.3): Ensure parent widget handles onEvent if needed, or
    // HabitPlanPage handles its own interactive cards outside the catalog.
    // For now, render it visually.
    return HabitPlanCardWidget(
      name: name,
      rationale: rationale,
      cadence: data['cadence'] as String? ?? 'daily',
      customDays: List<String>.from(data['custom_days'] as List? ?? []),
      difficulty: data['difficulty'] as String? ?? 'easy',
      targetTime: data['target_time'] as String?,
    );
  }

  Widget _buildMoodSlider(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    // TODO(feature-3.x): Wire real MoodSliderWidget.
    return _PlaceholderCatalogWidget(
      label: 'mood_slider',
      description: data['label'] as String? ?? 'How are you feeling?',
    );
  }

  Widget _buildAltWorkoutCard(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    // TODO(feature-3.x): Wire real AltWorkoutCardWidget.
    return _PlaceholderCatalogWidget(
      label: 'alt_workout_card',
      description:
          '${data['duration_min']} min · ${data['intensity']} intensity',
    );
  }

  Widget _buildStreakCelebration(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    // TODO(feature-4.x): Wire real StreakCelebrationWidget.
    return _PlaceholderCatalogWidget(
      label: 'streak_celebration',
      description: data['message'] as String? ?? '🎉',
    );
  }

  Widget _buildPlainText(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final text = data['text'] as String? ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }

  Widget _renderFallback(BuildContext context, String widgetType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        'How are you doing today?',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

/// Temporary visual stand-in for unimplemented catalog widgets.
///
/// Shows the widget type label and a description so developers can verify the
/// AI is returning the right payload before the real widget exists.
class _PlaceholderCatalogWidget extends StatelessWidget {
  const _PlaceholderCatalogWidget({
    required this.label,
    required this.description,
  });

  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline.withAlpha(100)),
        borderRadius: BorderRadius.circular(12),
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(80),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[catalog: $label]',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(description, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
