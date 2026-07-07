import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/email_field.dart';
import '../widgets/password_field.dart';

enum AuthMode { signIn, signUp }

class EmailAuthPage extends StatefulWidget {
  final AuthMode mode;

  const EmailAuthPage({
    super.key,
    required this.mode,
  });

  @override
  State<EmailAuthPage> createState() => _EmailAuthPageState();
}

class _EmailAuthPageState extends State<EmailAuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AuthMode _currentMode;

  @override
  void initState() {
    super.initState();
    _currentMode = widget.mode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _currentMode = _currentMode == AuthMode.signIn ? AuthMode.signUp : AuthMode.signIn;
      _formKey.currentState?.reset();
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (_currentMode == AuthMode.signIn) {
        context.read<AuthBloc>().add(
              AuthSignInWithEmailRequested(email: email, password: password),
            );
      } else {
        context.read<AuthBloc>().add(
              AuthSignUpWithEmailRequested(email: email, password: password),
            );
      }
    }
  }

  void _forgotPassword() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email to reset your password.')),
      );
      return;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    context.read<AuthBloc>().add(AuthSendPasswordResetRequested(email));
  }

  @override
  Widget build(BuildContext context) {
    final isSignIn = _currentMode == AuthMode.signIn;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSignIn ? 'Log in' : 'Create account'),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthPasswordResetSent) {
            context.go('${AppRoutes.login}/reset-confirm');
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final errorMessage = state is AuthError ? state.message : null;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    if (errorMessage != null)
                      AuthErrorBanner(message: errorMessage),
                    EmailField(
                      controller: _emailController,
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Email is required';
                        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!emailRegex.hasMatch(val)) return 'Invalid email format';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _passwordController,
                      label: 'Password',
                      textInputAction: isSignIn ? TextInputAction.done : TextInputAction.next,
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Password is required';
                        if (val.length < 8) return 'Password must be at least 8 characters';
                        return null;
                      },
                    ),
                    if (!isSignIn) ...[
                      const SizedBox(height: 16),
                      PasswordField(
                        controller: _confirmPasswordController,
                        label: 'Confirm Password',
                        textInputAction: TextInputAction.done,
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Please confirm password';
                          if (val != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],
                    if (isSignIn) ...[
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: isLoading ? null : _forgotPassword,
                          child: const Text('Forgot password?'),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 24),
                    ],
                    PrimaryButton(
                      label: isSignIn ? 'Log in' : 'Create account',
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          isSignIn ? "Don't have an account? " : "Already have an account? ",
                          style: context.textTheme.bodyMedium,
                        ),
                        GestureDetector(
                          onTap: isLoading ? null : _toggleMode,
                          child: Text(
                            isSignIn ? 'Sign up' : 'Log in',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
