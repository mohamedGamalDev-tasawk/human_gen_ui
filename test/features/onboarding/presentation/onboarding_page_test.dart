import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_message.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:nabda/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:nabda/features/onboarding/presentation/widgets/typing_indicator_bubble.dart';
import 'package:nabda/features/onboarding/presentation/widgets/onboarding_chat_bubble.dart';
import 'package:nabda/l10n/app_localizations.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}
class MockOnboardingBloc extends MockBloc<OnboardingEvent, OnboardingState> implements OnboardingBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockOnboardingBloc mockOnboardingBloc;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockOnboardingBloc = MockOnboardingBloc();

    // Default stub states
    when(() => mockAuthBloc.state).thenReturn(
      AuthAuthenticated(const AuthUser(uid: 'uid-123', email: 'test@example.com', emailVerified: true)),
    );
  });

  Widget buildTestableWidget() {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      locale: const Locale('en'),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: mockAuthBloc),
          BlocProvider<OnboardingBloc>.value(value: mockOnboardingBloc),
        ],
        child: const OnboardingPage(),
      ),
    );
  }

  testWidgets('renders TypingIndicatorBubble when OnboardingLoading', (tester) async {
    when(() => mockOnboardingBloc.state).thenReturn(OnboardingLoading());

    await tester.pumpWidget(buildTestableWidget());

    expect(find.byType(TypingIndicatorBubble), findsOneWidget);
  });

  testWidgets('renders messages when OnboardingInProgress', (tester) async {
    final messages = [
      OnboardingMessage(
        id: '1',
        role: MessageRole.agent,
        text: 'Hello!',
        timestamp: DateTime.now(),
      ),
      OnboardingMessage(
        id: '2',
        role: MessageRole.user,
        text: 'Hi!',
        timestamp: DateTime.now(),
      ),
    ];

    when(() => mockOnboardingBloc.state).thenReturn(
      OnboardingInProgress(
        messages: messages,
        profile: OnboardingProfile.defaults,
        history: const [],
      ),
    );

    await tester.pumpWidget(buildTestableWidget());

    expect(find.byType(OnboardingChatBubble), findsNWidgets(2));
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('Hi!'), findsOneWidget);
  });
}
