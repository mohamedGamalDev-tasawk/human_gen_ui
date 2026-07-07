// TODO(feature-1.1): Replace with real LoginPage (email, Google, Apple auth).
import 'package:flutter/material.dart';

/// Temporary login placeholder.
///
/// Feature 1.1 will implement the full login / sign-up flow.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          'Login — coming in feature 1.1',
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}
