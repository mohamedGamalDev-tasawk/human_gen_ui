// TODO(feature-2.1): Replace with real HabitListPage (Firestore stream + Bloc).
import 'package:flutter/material.dart';

/// Temporary habit list placeholder.
///
/// Feature 2.1 will implement the full habit list with streaks, edit, and
/// soft-delete functionality.
class HabitListPage extends StatelessWidget {
  const HabitListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Habit list — coming in feature 2.1',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}
