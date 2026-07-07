// TODO(feature-1.3): Replace with real HabitPlanPage (GenUI habit_plan_card).
import 'package:flutter/material.dart';

/// Temporary habit plan placeholder.
///
/// Feature 1.3 will implement the AI-generated [habit_plan_card] proposals.
class HabitPlanPage extends StatelessWidget {
  const HabitPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Habit plan — coming in feature 1.3',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}
