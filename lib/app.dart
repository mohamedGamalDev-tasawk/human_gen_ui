import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/habit_plan/presentation/bloc/habit_plan_bloc.dart';
import 'features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'l10n/app_localizations.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router;
  late final AuthBloc _authBloc;
  late final OnboardingBloc _onboardingBloc;
  late final HabitPlanBloc _habitPlanBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _onboardingBloc = getIt<OnboardingBloc>();
    _habitPlanBloc = getIt<HabitPlanBloc>();

    _router = createRouter(
      authBloc: _authBloc,
      onboardingBloc: _onboardingBloc,
      habitPlanBloc: _habitPlanBloc,
    );
  }

  @override
  void dispose() {
    _authBloc.close();
    _onboardingBloc.close();
    _habitPlanBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<OnboardingBloc>.value(value: _onboardingBloc),
        BlocProvider<HabitPlanBloc>.value(value: _habitPlanBloc),
      ],
      child: MaterialApp.router(
        title: 'نبضة · Nabda',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
        ],
        locale: const Locale('ar'), // Default to Arabic for Egyptian market as per design
      ),
    );
  }
}
