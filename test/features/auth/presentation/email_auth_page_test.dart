import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';
import 'package:nabda/features/auth/presentation/pages/email_auth_page.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
    when(() => mockAuthBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildTestableWidget(AuthMode mode) {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: EmailAuthPage(mode: mode),
      ),
    );
  }

  testWidgets('renders EmailAuthPage in signIn mode', (tester) async {
    await tester.pumpWidget(buildTestableWidget(AuthMode.signIn));

    expect(find.text('Log in'), findsAtLeast(1));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsNothing);
  });

  testWidgets('renders EmailAuthPage in signUp mode', (tester) async {
    await tester.pumpWidget(buildTestableWidget(AuthMode.signUp));

    expect(find.text('Create account'), findsAtLeast(1));
    expect(find.text('Confirm Password'), findsOneWidget);
  });
}
