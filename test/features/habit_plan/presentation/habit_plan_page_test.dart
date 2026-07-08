import 'package:bloc_test/bloc_test.dart';
import 'package:nabda/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';
import 'package:nabda/features/habit_plan/domain/entities/habit_plan_proposal.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_bloc.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_event.dart';
import 'package:nabda/features/habit_plan/presentation/bloc/habit_plan_state.dart';
import 'package:nabda/features/habit_plan/presentation/pages/habit_plan_page.dart';

class MockHabitPlanBloc extends MockBloc<HabitPlanEvent, HabitPlanState> implements HabitPlanBloc {}
class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockHabitPlanBloc mockBloc;
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockBloc = MockHabitPlanBloc();
    mockAuthBloc = MockAuthBloc();
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
  });

  Widget buildTestableWidget(Widget widget) {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<HabitPlanBloc>.value(value: mockBloc),
          BlocProvider<AuthBloc>.value(value: mockAuthBloc),
        ],
        child: widget,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
    );
  }

  testWidgets('should show loader when state is HabitPlanInitial', (tester) async {
    when(() => mockBloc.state).thenReturn(const HabitPlanInitial());

    await tester.pumpWidget(buildTestableWidget(const HabitPlanPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('should show proposals when state is HabitPlanLoaded', (tester) async {
    when(() => mockBloc.state).thenReturn(const HabitPlanLoaded(
      proposals: [
        HabitPlanProposal(
          tempId: 't1',
          name: 'Habit 1',
          rationale: 'Rationale 1',
          cadence: 'daily',
          difficulty: 'easy',
        ),
      ],
    ));

    await tester.pumpWidget(buildTestableWidget(const HabitPlanPage()));

    expect(find.text('Habit 1'), findsOneWidget);
  });
}
