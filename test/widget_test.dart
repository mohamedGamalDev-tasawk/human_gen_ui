import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/app.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:nabda/features/onboarding/presentation/bloc/onboarding_state.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}
class MockOnboardingBloc extends MockBloc<OnboardingEvent, OnboardingState> implements OnboardingBloc {}

void main() {
  setUpAll(() {
    final getIt = GetIt.instance;
    final mockAuthBloc = MockAuthBloc();
    final mockOnboardingBloc = MockOnboardingBloc();
    
    // Mock the state stream and current state
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
    
    when(() => mockOnboardingBloc.state).thenReturn(OnboardingInitial());
    when(() => mockOnboardingBloc.stream).thenAnswer((_) => const Stream.empty());
    
    getIt.registerSingleton<AuthBloc>(mockAuthBloc);
    getIt.registerSingleton<OnboardingBloc>(mockOnboardingBloc);
  });

  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
