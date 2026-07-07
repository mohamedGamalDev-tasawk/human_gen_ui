import 'package:fpdart/fpdart.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/error/failures.dart';

abstract interface class OnboardingAiDataSource {
  /// Sends the current [userMessage] with the full conversation [history]
  /// using the onboarding system prompt.
  /// Returns raw AI text or a structured widget payload map.
  Future<Either<AiFailure, String>> sendMessage({
    required String userMessage,
    required List<Content> history,
  });
}

/// Wraps [GenuiAdapter] with the onboarding system prompt.
///
/// The onboarding prompt restricts the model to:
/// - Only two widget types: choice_chips_selector and plain_text
/// - The fixed question sequence from the feature spec
/// - Safety boundary compliance
class OnboardingAiDataSourceImpl implements OnboardingAiDataSource {
  OnboardingAiDataSourceImpl({
    required GenuiAdapter adapter,
    required SystemPromptLoader promptLoader,
  })  : _adapter = adapter,
        _promptLoader = promptLoader;

  final GenuiAdapter _adapter;
  final SystemPromptLoader _promptLoader;
  String? _cachedPrompt;

  Future<String> _getPrompt() async {
    _cachedPrompt ??= await _promptLoader.load('onboarding_v1') ??
        _onboardingSystemFallback;
    return _cachedPrompt!;
  }

  static const String _onboardingSystemFallback =
      'You are running the onboarding flow. Ask one question at a time in this '
      'order: primary goal, current habits (skippable), available days, '
      'difficulty. Only use choice_chips_selector or plain_text widgets.';

  @override
  Future<Either<AiFailure, String>> sendMessage({
    required String userMessage,
    required List<Content> history,
  }) async {
    final prompt = await _getPrompt();
    final effectiveHistory = history.isEmpty
        ? [Content.text(prompt)]
        : history;

    return _adapter.sendMessage(
      userMessage: userMessage,
      history: effectiveHistory,
    );
  }
}
