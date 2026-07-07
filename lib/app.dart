import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Root application widget.
///
/// Wires the [GoRouter], light + dark [ThemeData], and (in feature 1.1)
/// the root [MultiBlocProvider] providing [AuthBloc] to the entire tree.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(feature-1.1): Wrap with MultiBlocProvider for AuthBloc.
    return MaterialApp.router(
      title: 'نبضة · Nabda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
