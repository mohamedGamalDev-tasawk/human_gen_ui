import 'package:flutter/material.dart';
import 'package:nabda/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nabda/features/habit_plan/presentation/widgets/habit_plan_card_widget.dart';

void main() {
  Widget buildTestableWidget(Widget widget) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: widget,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
      ],
    );
  }

  testWidgets('should render habit name and rationale', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const HabitPlanCardWidget(
          name: 'Morning Walk',
          rationale: 'Good for health.',
          cadence: 'daily',
          difficulty: 'easy',
        ),
      ),
    );

    expect(find.text('Morning Walk'), findsOneWidget);
    expect(find.text('Good for health.'), findsOneWidget);
    expect(find.text('Every day'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
  });
}
