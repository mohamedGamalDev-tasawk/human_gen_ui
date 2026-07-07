import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';
import 'package:nabda/features/auth/presentation/pages/welcome_page.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUpAll(() {
    registerFallbackValue(AuthStarted());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(AuthUnauthenticated());
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildTestableWidget() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: const WelcomePage(),
      ),
    );
  }

  testWidgets('renders WelcomePage with branding and buttons', (tester) async {
    await tester.pumpWidget(buildTestableWidget());

    expect(find.text('نبضة'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Sign up with email'), findsOneWidget);
  });

  testWidgets('taps Continue with Google and dispatches event', (tester) async {
    await tester.pumpWidget(buildTestableWidget());

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    verify(() => mockAuthBloc.add(any(that: isA<AuthSignInWithGoogleRequested>()))).called(1);
  });
}
