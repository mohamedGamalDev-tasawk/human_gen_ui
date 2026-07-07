// TODO(feature-1.1): Replace with real SplashPage once auth is wired.
import 'package:flutter/material.dart';

/// Temporary splash placeholder.
///
/// Feature 1.1 will replace this with auth-state detection and routing logic.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
