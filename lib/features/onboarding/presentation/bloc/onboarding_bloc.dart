import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/onboarding_message.dart';
import '../../domain/entities/onboarding_profile.dart';
import '../../domain/usecases/complete_onboarding.dart';
import '../../domain/usecases/get_onboarding_profile.dart';
import '../../domain/usecases/update_onboarding_fields.dart';
import '../../data/datasources/onboarding_ai_data_source.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    required GetOnboardingProfile getOnboardingProfile,
    required UpdateOnboardingFields updateOnboardingFields,
    required CompleteOnboarding completeOnboarding,
    required OnboardingAiDataSource aiDataSource,
  })  : _getOnboardingProfile = getOnboardingProfile,
        _updateOnboardingFields = updateOnboardingFields,
        _completeOnboarding = completeOnboarding,
        _aiDataSource = aiDataSource,
        super(OnboardingInitial()) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingUserMessageSent>(_onUserMessage);
    on<OnboardingChipSelected>(_onChipSelected);
    on<OnboardingQuestionSkipped>(_onSkipped);
    on<OnboardingConfirmed>(_onConfirmed);
    on<OnboardingCorrected>(_onCorrected);
  }

  final GetOnboardingProfile _getOnboardingProfile;
  final UpdateOnboardingFields _updateOnboardingFields;
  final CompleteOnboarding _completeOnboarding;
  final OnboardingAiDataSource _aiDataSource;
  final _uuid = const Uuid();

  late String _uid;

  // -------------------------------------------------------------------------
  // Handlers
  // -------------------------------------------------------------------------

  Future<void> _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    _uid = event.uid;
    emit(OnboardingLoading());

    // 1. Check for existing in-progress profile (resume support).
    final profileResult = await _getOnboardingProfile(_uid);
    final existingProfile = profileResult.fold((_) => null, (p) => p);

    // 2. If already completed, emit completed immediately (router redirects).
    if (existingProfile?.onboardingStatus == 'completed') {
      emit(OnboardingCompleted(existingProfile!));
      return;
    }

    final profile = existingProfile ?? OnboardingProfile.defaults;

    // 3. Construct history to resume from.
    final history = <Content>[];
    String startMessage = 'start onboarding';

    if (existingProfile != null && existingProfile.onboardingStatus == 'in_progress') {
      final fields = <String, dynamic>{
        if (existingProfile.primaryGoal.isNotEmpty) 'primary_goal': existingProfile.primaryGoal,
        if (existingProfile.currentHabits != null) 'current_habits': existingProfile.currentHabits,
        if (existingProfile.availableDays.isNotEmpty) 'available_days': existingProfile.availableDays,
        if (existingProfile.difficultyPreference != 'easy') 'difficulty_preference': existingProfile.difficultyPreference,
      };
      
      if (fields.isNotEmpty) {
        startMessage = 'resume onboarding. I previously told you: $fields. '
            'Please ask the next question in the sequence.';
      }
    }

    final aiResult = await _aiDataSource.sendMessage(
      userMessage: startMessage,
      history: history,
    );

    aiResult.fold(
      (failure) => emit(OnboardingError(
        message: failure.message,
        messages: [],
      )),
      (agentText) {
        final agentMsg = _parseAgentResponse(agentText);
        final history = [
          Content.model([TextPart(agentText)]),
        ];
        emit(OnboardingInProgress(
          messages: [agentMsg],
          profile: profile,
          history: history,
        ));
      },
    );
  }

  Future<void> _onUserMessage(
    OnboardingUserMessageSent event,
    Emitter<OnboardingState> emit,
  ) async {
    final current = state;
    if (current is! OnboardingInProgress) return;

    final userMsg = _createUserMessage(event.message);
    final updatedMessages = [...current.messages, userMsg];
    emit(current.copyWith(messages: updatedMessages));

    await _sendToAiAndEmit(
      userText: event.message,
      current: current.copyWith(messages: updatedMessages),
      emit: emit,
    );
  }

  Future<void> _onChipSelected(
    OnboardingChipSelected event,
    Emitter<OnboardingState> emit,
  ) async {
    final current = state;
    if (current is! OnboardingInProgress) return;

    final userText = event.values.join(', ');
    final userMsg = _createUserMessage(userText);
    final updatedMessages = [...current.messages, userMsg];
    emit(current.copyWith(messages: updatedMessages));

    await _sendToAiAndEmit(
      userText: userText,
      current: current.copyWith(messages: updatedMessages),
      emit: emit,
    );
  }

  Future<void> _onSkipped(
    OnboardingQuestionSkipped event,
    Emitter<OnboardingState> emit,
  ) async {
    final current = state;
    if (current is! OnboardingInProgress) return;

    const skipText = 'skip';
    final userMsg = _createUserMessage(skipText);
    final updatedMessages = [...current.messages, userMsg];
    emit(current.copyWith(messages: updatedMessages));

    await _sendToAiAndEmit(
      userText: skipText,
      current: current.copyWith(messages: updatedMessages),
      emit: emit,
    );
  }

  Future<void> _onConfirmed(
    OnboardingConfirmed event,
    Emitter<OnboardingState> emit,
  ) async {
    final current = state;
    if (current is! OnboardingInProgress) return;

    emit(OnboardingLoading());
    final result = await _completeOnboarding(_uid);
    result.fold(
      (failure) => emit(OnboardingError(
        message: failure.message,
        messages: current.messages,
      )),
      (_) => emit(OnboardingCompleted(current.profile)),
    );
  }

  Future<void> _onCorrected(
    OnboardingCorrected event,
    Emitter<OnboardingState> emit,
  ) async {
    final current = state;
    if (current is! OnboardingInProgress) return;

    final userMsg = _createUserMessage(event.correction);
    final updatedMessages = [...current.messages, userMsg];
    emit(current.copyWith(messages: updatedMessages));

    await _sendToAiAndEmit(
      userText: event.correction,
      current: current.copyWith(messages: updatedMessages),
      emit: emit,
    );
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// Sends [userText] to the AI, updates the Firestore profile incrementally,
  /// and emits the new [OnboardingInProgress] state with the agent reply.
  Future<void> _sendToAiAndEmit({
    required String userText,
    required OnboardingInProgress current,
    required Emitter<OnboardingState> emit,
  }) async {
    final updatedHistory = [
      ...current.history,
      Content.text(userText),
    ];

    final aiResult = await _aiDataSource.sendMessage(
      userMessage: userText,
      history: current.history,
    );

    await aiResult.fold(
      (failure) async {
        emit(OnboardingError(
          message: failure.message,
          messages: current.messages,
        ));
      },
      (agentText) async {
        final agentMsg = _parseAgentResponse(agentText);
        final newHistory = [
          ...updatedHistory,
          Content.model([TextPart(agentText)]),
        ];

        // Incrementally update Firestore with any parseable profile fields.
        final fields = _extractProfileFields(agentText, userText);
        if (fields.isNotEmpty) {
          await _updateOnboardingFields(uid: _uid, fields: fields);
        }

        emit(current.copyWith(
          messages: [...current.messages, agentMsg],
          history: newHistory,
        ));
      },
    );
  }

  /// Parses the raw AI text response into an [OnboardingMessage].
  /// If the text is valid JSON with a `widget` key -> widgetPayload message.
  /// Otherwise -> plain text message.
  OnboardingMessage _parseAgentResponse(String raw) {
    try {
      final cleaned = raw
          .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
          .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
          .trim();
      final decoded = jsonDecode(cleaned) as Map<String, dynamic>;
      if (decoded.containsKey('widget')) {
        return OnboardingMessage(
          id: _uuid.v4(),
          role: MessageRole.agent,
          widgetPayload: decoded,
          timestamp: DateTime.now(),
        );
      }
    } catch (_) {
      // Not JSON — fall through to plain text.
    }
    return OnboardingMessage(
      id: _uuid.v4(),
      role: MessageRole.agent,
      text: raw,
      timestamp: DateTime.now(),
    );
  }

  /// Builds a user [OnboardingMessage].
  OnboardingMessage _createUserMessage(String text) => OnboardingMessage(
        id: _uuid.v4(),
        role: MessageRole.user,
        text: text,
        timestamp: DateTime.now(),
      );

  /// Attempts to extract structured profile fields from the AI response text
  /// and the user input. Returns a partial Firestore fields map.
  ///
  /// This is a best-effort extraction. The AI maintains the authoritative
  /// conversation state; Firestore is just a resume checkpoint.
  Map<String, dynamic> _extractProfileFields(
    String agentText,
    String userInput,
  ) {
    final fields = <String, dynamic>{};
    final lower = agentText.toLowerCase();

    if (lower.contains('available days')) {
      final days = userInput
          .split(',')
          .map((s) => s.trim().toLowerCase())
          .toList();
      fields['available_days'] = days;
    } else if (lower.contains('difficulty') || lower.contains('intensity')) {
      fields['difficulty_preference'] = userInput.trim().toLowerCase();
    } else if (lower.contains('already tried') || lower.contains('currently')) {
      fields['current_habits'] = userInput == 'skip' ? null : userInput;
      if (userInput == 'skip') {
        fields['skipped_fields'] = ['current_habits'];
      }
    }

    if (fields.isNotEmpty) {
      fields['onboarding_status'] = 'in_progress';
    }

    return fields;
  }
}
