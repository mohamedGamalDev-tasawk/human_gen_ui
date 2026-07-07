import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/social_sign_in_button.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final showApple = !kIsWeb && Platform.isIOS;

    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            // Non-blocking email verification check
            if (!state.user.emailVerified) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please verify your email address to secure your account.'),
                  duration: Duration(seconds: 5),
                ),
              );
            }
          } else if (state is AuthError) {
            final isLinkedError = state.message.contains('linked to a different sign-in method');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: context.theme.colorScheme.error,
                action: isLinkedError
                    ? SnackBarAction(
                        label: 'Use Password',
                        textColor: Colors.white,
                        onPressed: () {
                          context.go('${AppRoutes.login}/email?mode=signIn');
                        },
                      )
                    : null,
              ),
            );
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryDark,
                AppColors.primary,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Spacer(),
                  // Brand Header
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'نبضة',
                        style: context.textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'نبضتك اليومية · Your daily pulse',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Action Stack
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SocialSignInButton(
                        label: 'Continue with Google',
                        icon: Image.asset(
                          'assets/icons/google.png',
                          width: 24,
                          height: 24,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.login,
                            color: Colors.red,
                          ),
                        ),
                        onPressed: () {
                          context.read<AuthBloc>().add(AuthSignInWithGoogleRequested());
                        },
                      ),
                      if (showApple) ...[
                        const SizedBox(height: 12),
                        SocialSignInButton(
                          label: 'Continue with Apple',
                          icon: const Icon(Icons.apple, size: 24, color: Colors.white),
                          onPressed: () {
                            context.read<AuthBloc>().add(AuthSignInWithAppleRequested());
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          context.go('${AppRoutes.login}/email?mode=signUp');
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),
                          side: const BorderSide(color: Colors.white30, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Sign up with email',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              context.go('${AppRoutes.login}/email?mode=signIn');
                            },
                            child: Text(
                              'Log in',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
