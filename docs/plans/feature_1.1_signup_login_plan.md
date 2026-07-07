# Feature 1.1 — Sign Up / Log In — Implementation Plan

> **Model note:** This plan is written for execution by a lower-reasoning model
> (Gemini Flash). Every step includes exact file paths, class signatures, method
> bodies for critical logic, and expected outputs. Follow the order strictly.
> Do not skip steps or re-order layers.
>
> **Governed by:** `docs/guidelines/skills_usage.md`
> **Feature spec:** `docs/features/feature_1.1_signup_login.md`
> **Architecture rules:** `docs/ARCHITECTURE.md`

---

## Skills to Apply

| Step | Skill | Purpose |
|---|---|---|
| Presentation — all pages | `flutter-ui-ux` | Design details, animations, Nabda theme tokens |
| Presentation — pages | `flutter-build-responsive-layout` | Phone + tablet auth forms |
| After every Dart file | `dart-run-static-analysis` | Run `flutter analyze`; fix all issues before next step |
| Domain — all use cases | `dart-add-unit-test` | Unit test per use case |
| Bloc tests | `dart-generate-test-mocks` | Mock AuthRepository with mocktail |
| Presentation — WelcomePage, EmailAuthPage | `flutter-add-widget-test` | Widget tests for key states |
| Bloc states, Failure switch | `dart-use-pattern-matching` | Exhaustive switch on sealed classes |
| Router update | `flutter-setup-declarative-routing` | Auth guard + GoRouterRefreshStream |
| Localization setup | `flutter-setup-localization` | Initialize l10n; add first strings (ar + en) |

---

## Pre-requisites (Human Steps — Not Automated)

> [!IMPORTANT]
> These steps require human action before the model starts. Complete them first.

1. **Firebase project:** Run `flutterfire configure` in the project root. Select
   your Firebase project. This generates `lib/firebase_options.dart`,
   `android/google-services.json`, `ios/Runner/GoogleService-Info.plist`.

2. **iOS Apple Sign-In capability:** In Xcode → Runner target → Signing &
   Capabilities → `+` → **Sign In with Apple**.

3. **Google Sign-In SHA-1 (Android):** Add your debug SHA-1 to Firebase Console
   → Project Settings → Android app.

4. **Firestore security rules:** In Firebase Console → Firestore → Rules, set:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```

---

## Phase 0 — Add Missing Package

Add `sign_in_with_apple` to `pubspec.yaml` under dependencies, then run
`flutter pub get`.

```yaml
sign_in_with_apple: ^6.1.3
```

After `pub get` succeeds, continue.

---

## Phase 1 — Domain Layer

### 1.1 Entity — `lib/features/auth/domain/entities/user.dart`

```dart
import 'package:equatable/equatable.dart';

/// Core domain entity representing an authenticated user.
/// No Firebase imports — pure Dart only.
class AuthUser extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;

  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.emailVerified,
  });

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, emailVerified];
}
```

### 1.2 Repository Interface — `lib/features/auth/domain/repositories/auth_repository.dart`

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  /// Stream of auth state changes. Emits null when signed out.
  Stream<AuthUser?> get authStateChanges;

  Future<Either<AuthFailure, AuthUser>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthUser>> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthUser>> signInWithGoogle();

  Future<Either<AuthFailure, AuthUser>> signInWithApple();

  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email);

  Future<Either<AuthFailure, Unit>> signOut();
}
```

### 1.3 Use Cases — one file per use case in `lib/features/auth/domain/usecases/`

**`get_auth_state_changes.dart`**
```dart
import '../repositories/auth_repository.dart';
import '../entities/user.dart';

class GetAuthStateChanges {
  final AuthRepository _repository;
  const GetAuthStateChanges(this._repository);

  Stream<AuthUser?> call() => _repository.authStateChanges;
}
```

**`sign_in_with_email.dart`**
```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmail {
  final AuthRepository _repository;
  const SignInWithEmail(this._repository);

  Future<Either<AuthFailure, AuthUser>> call({
    required String email,
    required String password,
  }) => _repository.signInWithEmail(email: email, password: password);
}
```

**`sign_up_with_email.dart`** — same shape as `SignInWithEmail`, calls `_repository.signUpWithEmail`.

**`sign_in_with_google.dart`**
```dart
class SignInWithGoogle {
  final AuthRepository _repository;
  const SignInWithGoogle(this._repository);
  Future<Either<AuthFailure, AuthUser>> call() => _repository.signInWithGoogle();
}
```

**`sign_in_with_apple.dart`** — same shape, calls `_repository.signInWithApple()`.

**`send_password_reset_email.dart`**
```dart
class SendPasswordResetEmail {
  final AuthRepository _repository;
  const SendPasswordResetEmail(this._repository);
  Future<Either<AuthFailure, Unit>> call(String email) =>
      _repository.sendPasswordResetEmail(email);
}
```

**`sign_out.dart`**
```dart
class SignOut {
  final AuthRepository _repository;
  const SignOut(this._repository);
  Future<Either<AuthFailure, Unit>> call() => _repository.signOut();
}
```

---

## Phase 2 — Data Layer

### 2.1 Model — `lib/features/auth/data/models/auth_user_model.dart`

```dart
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../domain/entities/user.dart';

/// Firebase-aware model extending [AuthUser].
/// Knows how to convert from a Firebase [User] object.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.uid,
    super.email,
    super.displayName,
    super.photoUrl,
    required super.emailVerified,
  });

  factory AuthUserModel.fromFirebase(fb.User user) => AuthUserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        emailVerified: user.emailVerified,
      );
}
```

### 2.2 Remote Data Source — `lib/features/auth/data/datasources/auth_remote_data_source.dart`

**Interface:**
```dart
abstract interface class AuthRemoteDataSource {
  Stream<AuthUserModel?> get authStateChanges;
  Future<AuthUserModel> signInWithEmail({required String email, required String password});
  Future<AuthUserModel> signUpWithEmail({required String email, required String password});
  Future<AuthUserModel> signInWithGoogle();
  Future<AuthUserModel> signInWithApple();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}
```

**Implementation: `AuthRemoteDataSourceImpl`**

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../core/error/exceptions.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirebaseFirestore firestore,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  /// Creates the users/{uid} document on first successful sign-in
  Future<void> _createProfileIfNeeded(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();
    if (!snap.exists) {
      await docRef.set({
        'email': user.email,
        'created_at': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const AuthException('Google sign-in was cancelled.');
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final result = await _auth.signInWithCredential(credential);
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<AuthUserModel> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      final result = await _auth.signInWithCredential(oauthCredential);
      await _createProfileIfNeeded(result.user!);
      return AuthUserModel.fromFirebase(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  /// Maps Firebase error codes to human-readable Arabic/English strings.
  /// NEVER surface raw Firebase error codes to the UI.
  String _mapFirebaseCode(String code) => switch (code) {
        'user-not-found' => 'No account found for this email.',
        'wrong-password' => 'Incorrect password. Please try again.',
        'email-already-in-use' => 'An account already exists with this email.',
        'weak-password' => 'Password must be at least 8 characters.',
        'invalid-email' => 'Please enter a valid email address.',
        'network-request-failed' => 'No internet connection. Please try again.',
        'too-many-requests' => 'Too many attempts. Please wait a moment.',
        'user-disabled' => 'This account has been disabled.',
        'account-exists-with-different-credential' =>
          'This email is linked to a different sign-in method.',
        'operation-not-allowed' => 'This sign-in method is not enabled.',
        _ => 'Something went wrong. Please try again.',
      };
}
```

### 2.3 Repository Implementation — `lib/features/auth/data/repositories/auth_repository_impl.dart`

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);
  final AuthRemoteDataSource _remoteDataSource;

  @override
  Stream<AuthUser?> get authStateChanges => _remoteDataSource.authStateChanges;

  @override
  Future<Either<AuthFailure, AuthUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remoteDataSource.signInWithEmail(
        email: email, password: password,
      );
      return right(user);
    } on AuthException catch (e) {
      return left(AuthFailure(e.message));
    } catch (_) {
      return left(const AuthFailure('An unexpected error occurred.'));
    }
  }

  // Repeat the same try/catch pattern for:
  // signUpWithEmail, signInWithGoogle, signInWithApple
  // (same structure — call data source, return right(user) or left(AuthFailure))

  @override
  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email) async {
    try {
      await _remoteDataSource.sendPasswordResetEmail(email);
      return right(unit);
    } on AuthException catch (e) {
      return left(AuthFailure(e.message));
    } catch (_) {
      return left(const AuthFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return right(unit);
    } catch (_) {
      return left(const AuthFailure('Could not sign out. Please try again.'));
    }
  }
}
```

---

## Phase 3 — Core Updates

### 3.1 Update `lib/main.dart`

Replace the Firebase TODO with actual initialization:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';  // generated by flutterfire configure

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await configureDependencies();
  runApp(const App());
}
```

### 3.2 Register Dependencies — `lib/core/di/injection.dart` additions

Add a **module file** at `lib/features/auth/data/di/auth_module.dart`:

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

import '../datasources/auth_remote_data_source.dart';

@module
abstract class AuthModule {
  @lazySingleton
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;

  @lazySingleton
  GoogleSignIn get googleSignIn => GoogleSignIn();

  @lazySingleton
  AuthRemoteDataSource get authRemoteDataSource => AuthRemoteDataSourceImpl(
        firebaseAuth: FirebaseAuth.instance,
        googleSignIn: GoogleSignIn(),
        firestore: FirebaseFirestore.instance,
      );
}
```

Annotate `AuthRepositoryImpl` with `@LazySingleton(as: AuthRepository)`.

Annotate all use case classes with `@lazySingleton`.

After adding annotations, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3.3 Update Router — `lib/core/router/app_routes.dart`

Add two new routes:

```dart
static const String emailAuth = '/login/email';       // email+password form
static const String resetConfirm = '/login/reset-confirm'; // password reset confirmation
```

### 3.4 Update Router — `lib/core/router/app_router.dart`

Full rewrite of the `GoRouter` declaration. Key changes:

1. Accept `AuthBloc` (or its stream) as a parameter — use a top-level getter.
2. Add `refreshListenable` using `GoRouterRefreshStream`.
3. Add `redirect` callback.
4. Add new sub-routes under `/login`.

```dart
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../core/utils/go_router_refresh_stream.dart';

GoRouter createRouter(AuthBloc authBloc) => GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: true,
  refreshListenable: GoRouterRefreshStream(authBloc.stream),
  redirect: (context, state) {
    final isAuthenticated = authBloc.state is AuthAuthenticated;
    final onAuthRoute = state.matchedLocation.startsWith('/login') ||
        state.matchedLocation == AppRoutes.splash;

    if (!isAuthenticated && !onAuthRoute) return AppRoutes.login;
    if (isAuthenticated && onAuthRoute) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, __) => const WelcomePage(),
      routes: [
        GoRoute(path: 'email', builder: (_, s) {
          final mode = s.uri.queryParameters['mode'] ?? 'signIn';
          return EmailAuthPage(mode: AuthMode.values.byName(mode));
        }),
        GoRoute(
          path: 'reset-confirm',
          builder: (_, __) => const PasswordResetConfirmPage(),
        ),
      ],
    ),
    GoRoute(path: AppRoutes.onboarding, builder: (_, __) => const OnboardingPage()),
    GoRoute(path: AppRoutes.habitPlan, builder: (_, __) => const HabitPlanPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainScaffold(navigationShell: shell),
      branches: [/* same as before */],
    ),
  ],
);
```

Update `lib/app.dart` to construct the router via `createRouter(getIt<AuthBloc>())` and wrap with `BlocProvider<AuthBloc>`.

---

## Phase 4 — Presentation: Bloc

### 4.1 Events — `lib/features/auth/presentation/bloc/auth_event.dart`

```dart
sealed class AuthEvent {}

final class AuthStarted extends AuthEvent {}
final class AuthSignInWithEmailRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignInWithEmailRequested({required this.email, required this.password});
}
final class AuthSignUpWithEmailRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignUpWithEmailRequested({required this.email, required this.password});
}
final class AuthSignInWithGoogleRequested extends AuthEvent {}
final class AuthSignInWithAppleRequested extends AuthEvent {}
final class AuthSendPasswordResetRequested extends AuthEvent {
  final String email;
  AuthSendPasswordResetRequested(this.email);
}
final class AuthSignOutRequested extends AuthEvent {}
```

### 4.2 States — `lib/features/auth/presentation/bloc/auth_state.dart`

```dart
sealed class AuthState {}

final class AuthInitial extends AuthState {}
final class AuthLoading extends AuthState {}
final class AuthAuthenticated extends AuthState {
  final AuthUser user;
  AuthAuthenticated(this.user);
}
final class AuthUnauthenticated extends AuthState {}
final class AuthPasswordResetSent extends AuthState {}
final class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
```

### 4.3 Bloc — `lib/features/auth/presentation/bloc/auth_bloc.dart`

```dart
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required GetAuthStateChanges getAuthStateChanges,
    required SignInWithEmail signInWithEmail,
    required SignUpWithEmail signUpWithEmail,
    required SignInWithGoogle signInWithGoogle,
    required SignInWithApple signInWithApple,
    required SendPasswordResetEmail sendPasswordResetEmail,
    required SignOut signOut,
  }) : /* assign all use cases */ super(AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInWithEmailRequested>(_onSignInEmail);
    on<AuthSignUpWithEmailRequested>(_onSignUpEmail);
    on<AuthSignInWithGoogleRequested>(_onSignInGoogle);
    on<AuthSignInWithAppleRequested>(_onSignInApple);
    on<AuthSendPasswordResetRequested>(_onPasswordReset);
    on<AuthSignOutRequested>(_onSignOut);
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await emit.forEach(
      _getAuthStateChanges(),
      onData: (user) =>
          user != null ? AuthAuthenticated(user) : AuthUnauthenticated(),
    );
  }

  Future<void> _onSignInEmail(
    AuthSignInWithEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _signInWithEmail(
      email: event.email,
      password: event.password,
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  // Repeat the same Loading → call use case → fold pattern for:
  // _onSignUpEmail, _onSignInGoogle, _onSignInApple

  Future<void> _onPasswordReset(
    AuthSendPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _sendPasswordResetEmail(event.email);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(AuthPasswordResetSent()),
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _signOut();
    emit(AuthUnauthenticated());
  }
}
```

After writing the Bloc, run `dart run build_runner build --delete-conflicting-outputs`.

---

## Phase 5 — Presentation: Pages & Widgets

> **Apply `flutter-ui-ux` skill before writing any of these files.**
> **Apply `flutter-build-responsive-layout` skill for forms.**

### Pages to create

All pages live in `lib/features/auth/presentation/pages/`.

| File | Replaces | Purpose |
|---|---|---|
| `splash_page.dart` | Current stub | Listen to AuthBloc; show logo + spinner; redirected by router |
| `welcome_page.dart` | `login_page.dart` (rename) | 3 sign-in buttons + app branding |
| `email_auth_page.dart` | New | Sign in / Sign up form; toggled by `AuthMode` enum |
| `password_reset_confirm_page.dart` | New | Confirmation after reset email is sent |

### `splash_page.dart` — replace stub

```dart
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Dispatches AuthStarted on first build.
    // Router redirect handles navigation — this page just shows the brand.
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Navigation handled by go_router redirect — no context.go() here.
      },
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App logo / wordmark using Nabda branding
              Text('نبضة', style: context.textTheme.displayMedium),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `welcome_page.dart` — core design

Apply `flutter-ui-ux` skill. Key requirements:
- Full-screen gradient background: `AppColors.primaryDark` → `AppColors.primary`
- App wordmark at top (`نبضة · Nabda` in Cairo Display Large, white)
- Tagline: `نبضتك اليومية · Your daily pulse`
- Three action buttons stacked at bottom (separated by 12 px gaps):
  - `[Continue with Google]` — outlined button with Google logo SVG
  - `[Continue with Apple]` — only shown on iOS (`Platform.isIOS`)
  - `[Sign up with email]` + `[Already have an account? Log in]` text button
- On success of any auth method: `AuthAuthenticated` state → router redirects.
  **If `!user.emailVerified`**, show a non-blocking `SnackBar` (e.g. "Please verify your email address").
- On `AuthError` state: show `SnackBar` with message. 
  **If the error is `account-exists-with-different-credential`**, add a UI prompt to log in with the original provider.
- Bottom safe area padding respected

### `email_auth_page.dart`

```dart
enum AuthMode { signIn, signUp }
```

- `AppBar` title changes: `'Log in'` vs `'Create account'`
- Email field + Password field (obscured + toggle visibility icon)
- Sign Up mode: confirm password field (validated client-side before dispatching)
- Submit dispatches `AuthSignInWithEmailRequested` or `AuthSignUpWithEmailRequested`
- `[Forgot password?]` text button — only shown in `signIn` mode
  → dispatches `AuthSendPasswordResetRequested(email)` → on `AuthPasswordResetSent`
  → `context.go(AppRoutes.resetConfirm)`
- Loading state: `PrimaryButton(isLoading: true)` disables interaction
- Error state: `AuthErrorBanner` widget shown above the button

### Widgets to create in `lib/features/auth/presentation/widgets/`

| Widget | Purpose |
|---|---|
| `social_sign_in_button.dart` | Reusable outlined button with icon + label; used for Google and Apple |
| `auth_error_banner.dart` | Red-tinted error container with message text; shown on `AuthError` state |
| `email_field.dart` | Styled text field with email keyboard + validation |
| `password_field.dart` | Styled text field with obscure toggle + validation |

---

## Phase 6 — Tests

### 6.1 Use Case Tests — `test/features/auth/usecases/`

> Apply `dart-add-unit-test` + `dart-generate-test-mocks` skills.

Create `test/features/auth/usecases/mock_auth_repository.dart`:
```dart
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}
```

**`sign_in_with_email_test.dart`** (representative — same pattern for all):
```dart
void main() {
  late MockAuthRepository mockRepo;
  late SignInWithEmail useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SignInWithEmail(mockRepo);
  });

  test('returns AuthUser on success', () async {
    when(() => mockRepo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => right(tAuthUser));

    final result = await useCase(email: 'test@test.com', password: '12345678');

    expect(result.isRight(), true);
    verify(() => mockRepo.signInWithEmail(email: 'test@test.com', password: '12345678')).called(1);
  });

  test('returns AuthFailure on repository failure', () async {
    when(() => mockRepo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => left(const AuthFailure('Incorrect password.')));

    final result = await useCase(email: 'test@test.com', password: 'wrong');

    expect(result.isLeft(), true);
  });
}
```

Write a test file for each of the 6 use cases.

### 6.2 Bloc Tests — `test/features/auth/bloc/auth_bloc_test.dart`

> Apply `dart-generate-test-mocks` + `dart-use-pattern-matching` skills.

```dart
void main() {
  late MockGetAuthStateChanges mockGetAuthStateChanges;
  late MockSignInWithEmail mockSignInWithEmail;
  // ... all use case mocks

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthAuthenticated] on successful email sign-in',
    build: () {
      when(() => mockSignInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => right(tAuthUser));
      return AuthBloc(/* inject all mocks */);
    },
    act: (bloc) => bloc.add(AuthSignInWithEmailRequested(
      email: 'test@test.com', password: '12345678',
    )),
    expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthError] on sign-in failure',
    build: () {
      when(() => mockSignInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => left(const AuthFailure('Incorrect password.')));
      return AuthBloc(/* inject all mocks */);
    },
    act: (bloc) => bloc.add(AuthSignInWithEmailRequested(
      email: 'test@test.com', password: 'wrong',
    )),
    expect: () => [isA<AuthLoading>(), isA<AuthError>()],
  );
}
```

### 6.3 Widget Tests — `test/features/auth/presentation/`

> Apply `flutter-add-widget-test` skill.

**`welcome_page_test.dart`:**
- Renders Google sign-in button ✓
- Apple button visible on iOS, hidden on Android ✓
- On `AuthError` state → SnackBar shown with error message ✓
- Tapping Google button dispatches `AuthSignInWithGoogleRequested` ✓

**`email_auth_page_test.dart`:**
- Shows email + password fields ✓
- Shows confirm password field only in signUp mode ✓
- Shows Forgot password only in signIn mode ✓
- Submit with empty fields does not dispatch event (validation) ✓
- Loading state disables the submit button ✓

---

## Phase 7 — Localization Setup

> Apply `flutter-setup-localization` skill.

1. Add to `pubspec.yaml`:
   ```yaml
   flutter_localizations:
     sdk: flutter
   intl: ^0.20.1
   flutter:
     generate: true
   ```

2. Create `l10n.yaml` at project root:
   ```yaml
   arb-dir: lib/l10n
   template-arb-file: app_en.arb
   output-localization-file: app_localizations.dart
   ```

3. Create `lib/l10n/app_en.arb`:
   ```json
   {
     "@@locale": "en",
     "appName": "Nabda",
     "welcomeTitle": "Your daily pulse",
     "continueWithGoogle": "Continue with Google",
     "continueWithApple": "Continue with Apple",
     "signUpWithEmail": "Sign up with email",
     "logIn": "Log in",
     "emailLabel": "Email",
     "passwordLabel": "Password",
     "forgotPassword": "Forgot password?",
     "createAccount": "Create account",
     "resetPasswordSuccess": "Check your email for a reset link."
   }
   ```

4. Create `lib/l10n/app_ar.arb`:
   ```json
   {
     "@@locale": "ar",
     "appName": "نبضة",
     "welcomeTitle": "نبضتك اليومية",
     "continueWithGoogle": "المتابعة مع جوجل",
     "continueWithApple": "المتابعة مع أبل",
     "signUpWithEmail": "التسجيل بالبريد الإلكتروني",
     "logIn": "تسجيل الدخول",
     "emailLabel": "البريد الإلكتروني",
     "passwordLabel": "كلمة المرور",
     "forgotPassword": "نسيت كلمة المرور؟",
     "createAccount": "إنشاء حساب",
     "resetPasswordSuccess": "تحقق من بريدك الإلكتروني لرابط إعادة التعيين."
   }
   ```

5. Update `lib/app.dart` to add `localizationsDelegates` and `supportedLocales`.

6. Run `flutter gen-l10n` to generate the localization files.

---

## Phase 8 — Final Analysis

Run:
```bash
flutter analyze --no-fatal-infos
flutter test
```

Both must pass with zero errors before the feature is considered complete.

---

## File Checklist

```
lib/
├── firebase_options.dart                              [GENERATED by flutterfire]
├── main.dart                                          [MODIFY — Firebase.initializeApp]
├── app.dart                                           [MODIFY — BlocProvider + locale]
├── l10n/
│   ├── app_en.arb                                     [NEW]
│   └── app_ar.arb                                     [NEW]
├── core/
│   ├── router/
│   │   ├── app_routes.dart                            [MODIFY — add emailAuth, resetConfirm]
│   │   └── app_router.dart                            [MODIFY — auth guard + refresh stream]
│   └── di/
│       └── injection.config.dart                      [REGENERATED by build_runner]
└── features/
    └── auth/
        ├── domain/
        │   ├── entities/user.dart                     [NEW]
        │   ├── repositories/auth_repository.dart      [NEW]
        │   └── usecases/
        │       ├── get_auth_state_changes.dart        [NEW]
        │       ├── sign_in_with_email.dart            [NEW]
        │       ├── sign_up_with_email.dart            [NEW]
        │       ├── sign_in_with_google.dart           [NEW]
        │       ├── sign_in_with_apple.dart            [NEW]
        │       ├── send_password_reset_email.dart     [NEW]
        │       └── sign_out.dart                      [NEW]
        ├── data/
        │   ├── datasources/auth_remote_data_source.dart [NEW]
        │   ├── models/auth_user_model.dart            [NEW]
        │   ├── repositories/auth_repository_impl.dart [NEW]
        │   └── di/auth_module.dart                    [NEW]
        └── presentation/
            ├── bloc/
            │   ├── auth_bloc.dart                     [NEW]
            │   ├── auth_event.dart                    [NEW]
            │   └── auth_state.dart                    [NEW]
            ├── pages/
            │   ├── splash_page.dart                   [MODIFY — replace stub]
            │   ├── login_page.dart                    [MODIFY → rename to welcome_page.dart]
            │   ├── welcome_page.dart                  [NEW]
            │   ├── email_auth_page.dart               [NEW]
            │   └── password_reset_confirm_page.dart   [NEW]
            └── widgets/
                ├── social_sign_in_button.dart         [NEW]
                ├── auth_error_banner.dart             [NEW]
                ├── email_field.dart                   [NEW]
                └── password_field.dart               [NEW]

test/
└── features/
    └── auth/
        ├── usecases/
        │   ├── mock_auth_repository.dart             [NEW]
        │   ├── sign_in_with_email_test.dart          [NEW]
        │   ├── sign_up_with_email_test.dart          [NEW]
        │   ├── sign_in_with_google_test.dart         [NEW]
        │   ├── sign_in_with_apple_test.dart          [NEW]
        │   ├── send_password_reset_test.dart         [NEW]
        │   └── sign_out_test.dart                    [NEW]
        ├── bloc/
        │   └── auth_bloc_test.dart                   [NEW]
        └── presentation/
            ├── welcome_page_test.dart                [NEW]
            └── email_auth_page_test.dart             [NEW]
```

---

## Build Commands Summary

```bash
# Phase 0
flutter pub add sign_in_with_apple
flutter pub get

# Phase 3.2 — after adding @injectable annotations
dart run build_runner build --delete-conflicting-outputs

# Phase 7 — after creating .arb files
flutter gen-l10n

# Phase 8 — final verification
flutter analyze --no-fatal-infos
flutter test
```
