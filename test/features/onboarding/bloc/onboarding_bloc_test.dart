import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_state.dart';

import 'mocks.dart';

void main() {
  late MockGetOnboardingProfile mockGetProfile;
  late MockUpdateOnboardingFields mockUpdateFields;
  late MockCompleteOnboarding mockCompleteOnboarding;
  late MockOnboardingAiDataSource mockAiDataSource;
  late OnboardingBloc bloc;

  const tUid = 'uid-123';
  const tCompletedProfile = OnboardingProfile(
    primaryGoal: 'Run',
    goalCategory: 'fitness',
    availableDays: ['mon'],
    difficultyPreference: 'easy',
    onboardingStatus: 'completed',
  );

  const tInProgressProfile = OnboardingProfile(
    primaryGoal: 'Run',
    goalCategory: 'fitness',
    availableDays: ['mon'],
    difficultyPreference: 'easy',
    onboardingStatus: 'in_progress',
  );

  setUp(() {
    mockGetProfile = MockGetOnboardingProfile();
    mockUpdateFields = MockUpdateOnboardingFields();
    mockCompleteOnboarding = MockCompleteOnboarding();
    mockAiDataSource = MockOnboardingAiDataSource();

    bloc = OnboardingBloc(
      getOnboardingProfile: mockGetProfile,
      updateOnboardingFields: mockUpdateFields,
      completeOnboarding: mockCompleteOnboarding,
      aiDataSource: mockAiDataSource,
    );

    registerFallbackValue(<Content>[]);
  });

  tearDown(() {
    bloc.close();
  });

  group('OnboardingBloc', () {
    blocTest<OnboardingBloc, OnboardingState>(
      'emits [OnboardingLoading, OnboardingInProgress] on start with no existing profile',
      build: () {
        when(() => mockGetProfile(any()))
            .thenAnswer((_) async => right(null));
        when(() => mockAiDataSource.sendMessage(
              userMessage: any(named: 'userMessage'),
              history: any(named: 'history'),
            )).thenAnswer((_) async => right('Hello! What goal would you like?'));
        return bloc;
      },
      act: (bloc) => bloc.add(OnboardingStarted(tUid)),
      expect: () => [
        isA<OnboardingLoading>(),
        isA<OnboardingInProgress>(),
      ],
    );

    blocTest<OnboardingBloc, OnboardingState>(
      'emits [OnboardingLoading, OnboardingCompleted] when existing profile is completed',
      build: () {
        when(() => mockGetProfile(any()))
            .thenAnswer((_) async => right(tCompletedProfile));
        return bloc;
      },
      act: (bloc) => bloc.add(OnboardingStarted(tUid)),
      expect: () => [
        isA<OnboardingLoading>(),
        isA<OnboardingCompleted>(),
      ],
    );

    blocTest<OnboardingBloc, OnboardingState>(
      'emits [OnboardingLoading, OnboardingError] when AI call fails on start',
      build: () {
        when(() => mockGetProfile(any()))
            .thenAnswer((_) async => right(null));
        when(() => mockAiDataSource.sendMessage(
              userMessage: any(named: 'userMessage'),
              history: any(named: 'history'),
            )).thenAnswer((_) async => left(const AiFailure('AI unavailable')));
        return bloc;
      },
      act: (bloc) => bloc.add(OnboardingStarted(tUid)),
      expect: () => [
        isA<OnboardingLoading>(),
        isA<OnboardingError>(),
      ],
    );

    blocTest<OnboardingBloc, OnboardingState>(
      'emits [OnboardingLoading, OnboardingInProgress, OnboardingLoading, OnboardingCompleted] on OnboardingConfirmed',
      build: () {
        when(() => mockGetProfile(any()))
            .thenAnswer((_) async => right(tInProgressProfile));
        when(() => mockAiDataSource.sendMessage(
              userMessage: any(named: 'userMessage'),
              history: any(named: 'history'),
            )).thenAnswer((_) async => right('Hello! What goal would you like?'));
        when(() => mockCompleteOnboarding(any()))
            .thenAnswer((_) async => right(unit));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(OnboardingStarted(tUid));
        await Future.delayed(Duration.zero);
        bloc.add(OnboardingConfirmed());
      },
      expect: () => [
        isA<OnboardingLoading>(),
        isA<OnboardingInProgress>(),
        isA<OnboardingLoading>(),
        isA<OnboardingCompleted>(),
      ],
    );
  });
}
