// TODO(feature-1.2): Replace with real OnboardingPage (GenUI chat flow).
import 'package:flutter/material.dart';

/// Temporary onboarding placeholder.
///
/// Feature 1.2 will implement the conversational onboarding flow with
/// Gemini-driven [choice_chips_selector] widgets.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Onboarding — coming in feature 1.2',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}
