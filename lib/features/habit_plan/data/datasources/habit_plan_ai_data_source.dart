import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/error/failures.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../../domain/entities/habit_plan_proposal.dart';
import '../../domain/usecases/generate_habit_plans.dart';

/// Implements [HabitPlanAiDataSource] by delegating to [GenuiAdapter].
///
/// **Prompt resolution:** Loads `habit_plan_v1` from the asset bundle first;
/// falls back to the inline [_fallbackPrompt] if the asset is missing.
///
/// **Parsing:** The AI is expected to return a bare JSON array of
/// `habit_plan_card` objects. Markdown code fences are stripped before
/// parsing. The list is capped at 3 per the feature spec.
///
/// **Adjust flow:** When [adjustmentText] is provided, a second user message
/// is appended describing the free-text change, and only the adjusted card's
/// context is included so the AI re-generates a single card.
class HabitPlanAiDataSourceImpl implements HabitPlanAiDataSource {
  HabitPlanAiDataSourceImpl({
    required GenuiAdapter adapter,
    required SystemPromptLoader promptLoader,
  })  : _adapter = adapter,
        _promptLoader = promptLoader;

  final GenuiAdapter _adapter;
  final SystemPromptLoader _promptLoader;
  String? _cachedPrompt;
  static const _uuid = Uuid();

  static const String _fallbackPrompt =
      'You are generating an initial habit plan from the user onboarding '
      'profile. Propose 1 to 3 habit_plan_card objects as a bare JSON array, '
      'never more. Every rationale must reference something the user actually '
      'said. Return ONLY a JSON array, no markdown, no extra text.';

  Future<String> _getPrompt() async {
    _cachedPrompt ??=
        await _promptLoader.load('habit_plan_v1') ?? _fallbackPrompt;
    return _cachedPrompt!;
  }

  @override
  Future<Either<AiFailure, List<HabitPlanProposal>>> generatePlans({
    required OnboardingProfile profile,
    String? adjustmentText,
    HabitPlanProposal? proposalToAdjust,
  }) async {
    final systemPrompt = await _getPrompt();

    final profileJson = jsonEncode({
      'primary_goal': profile.primaryGoal,
      'goal_category': profile.goalCategory,
      'current_habits': profile.currentHabits,
      'available_days': profile.availableDays,
      'difficulty_preference': profile.difficultyPreference,
      'skipped_fields': profile.skippedFields,
    });

    // Build the user message.
    final StringBuffer userMessage = StringBuffer(
      'Generate my habit plan. My onboarding profile: $profileJson',
    );

    // For free-text adjustments, append context about the card and the change.
    if (adjustmentText != null && proposalToAdjust != null) {
      userMessage.write(
        '\n\nThe user wants to adjust the habit "${proposalToAdjust.name}". '
        'Their request: "$adjustmentText". '
        'Return a single-element JSON array with the updated card only.',
      );
    }

    final result = await _adapter.sendMessage(
      userMessage: userMessage.toString(),
      systemPrompt: systemPrompt,
    );

    return result.fold(
      (failure) => left(failure),
      (rawText) {
        try {
          final proposals = _parseProposals(rawText);
          if (proposals.isEmpty) {
            return left(
              const AiFailure('AI did not return any habit proposals.'),
            );
          }
          return right(proposals);
        } catch (e) {
          return left(AiFailure('Could not parse habit proposals: $e'));
        }
      },
    );
  }

  /// Parses the raw AI text into a list of [HabitPlanProposal]s.
  ///
  /// Handles three response shapes from the AI:
  /// - Bare JSON array: `[{...}, {...}]`
  /// - Single object wrapped in array key: `{"cards": [{...}]}`
  /// - Single object: `{...}`
  ///
  /// All cases are capped at 3 per the feature spec.
  List<HabitPlanProposal> _parseProposals(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .trim();

    final decoded = jsonDecode(cleaned);

    List<Map<String, dynamic>> cards;
    if (decoded is List) {
      cards = decoded.cast<Map<String, dynamic>>();
    } else if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('cards')) {
        cards = (decoded['cards'] as List).cast<Map<String, dynamic>>();
      } else {
        cards = [decoded];
      }
    } else {
      return [];
    }

    // Enforce the 1–3 card limit from the feature spec.
    if (cards.length > 3) cards = cards.sublist(0, 3);

    return cards.map((card) {
      return HabitPlanProposal(
        tempId: _uuid.v4(),
        name: card['name'] as String? ?? 'New Habit',
        rationale: card['rationale'] as String? ?? '',
        cadence: card['cadence'] as String? ?? 'daily',
        customDays: List<String>.from(card['custom_days'] as List? ?? []),
        difficulty: card['difficulty'] as String? ?? 'easy',
        targetTime: card['target_time'] as String?,
      );
    }).toList();
  }
}
