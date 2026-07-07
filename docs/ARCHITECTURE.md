# Flutter Project Architecture Guide

A reference guide for structuring a Flutter application using **Clean Architecture**, **Bloc** for state management, **go_router** for navigation, and **flutter_secure_storage** for secure local caching.

---

## 1. Guiding Principles

- **Separation of Concerns (SoC):** Every layer has a single responsibility and knows nothing about layers above it.
- **Dependency Rule:** Dependencies point inward. `Presentation → Domain ← Data`. The Domain layer depends on nothing.
- **Testability:** Business logic is isolated from Flutter widgets and third-party packages, so it can be unit tested without a UI.
- **Scalability:** Feature-first folder structure so the app can grow without becoming a monolith.

---

## 2. High-Level Architecture (Clean Architecture)

The app is split into three layers, repeated **per feature**:

```
┌─────────────────────────────────────────────┐
│               Presentation Layer             │
│   Widgets / Pages, Bloc/Cubit, UI State      │
└───────────────────┬───────────────────────────┘
                    │ depends on
┌───────────────────▼───────────────────────────┐
│                 Domain Layer                  │
│  Entities, Use Cases, Repository Interfaces   │
└───────────────────▲───────────────────────────┘
                    │ implements
┌───────────────────┴───────────────────────────┐
│                  Data Layer                   │
│ Models, Repository Impl, Data Sources (API/DB)│
└─────────────────────────────────────────────┘
```

### 2.1 Domain Layer (Core Business Logic)
- **Entities** – Plain Dart objects representing core business objects (no JSON, no annotations).
- **Repository Interfaces (Abstract Contracts)** – Define *what* data operations are possible, not *how*.
- **Use Cases (Interactors)** – One class per business action (e.g., `LoginUser`, `GetUserProfile`). Called directly by the Bloc.

This layer has **zero Flutter/package dependencies** — pure Dart only.

### 2.2 Data Layer
- **Models** – Extend entities, add `fromJson`/`toJson`/`toEntity()` mapping.
- **Data Sources** – `RemoteDataSource` (API via Dio/http) and `LocalDataSource` (cache via flutter_secure_storage / Hive).
- **Repository Implementation** – Implements the domain's repository interface; decides remote vs cache, handles exceptions → converts to `Failure` objects.

### 2.3 Presentation Layer
- **Bloc/Cubit** – Receives UI events, calls use cases, emits states.
- **Pages/Widgets** – Purely reactive; listen to Bloc state and render UI. No business logic here.
- **Widgets** – Reusable UI components, kept dumb (stateless where possible).

---

## 3. State Management — Bloc

### 3.1 Why Bloc
- Clear separation between **events (input)** and **states (output)**.
- Predictable, testable, and works naturally with the Use Case pattern from Clean Architecture.
- Great tooling (`bloc_test`, Bloc DevTools/Logger).

### 3.2 Conventions
- One **Bloc/Cubit per feature or per page**, not one giant global Bloc.
- Use **Cubit** for simple state (no distinct events needed) and **Bloc** for complex flows with multiple triggers.
- States modeled with **sealed classes** or `freezed` unions: `Initial`, `Loading`, `Success(data)`, `Error(message)`.
- Bloc **never** talks to a repository directly — always goes through a **Use Case**.

```dart
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUser loginUser; // use case

  LoginBloc(this.loginUser) : super(LoginInitial()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    final result = await loginUser(event.email, event.password);
    result.fold(
      (failure) => emit(LoginError(failure.message)),
      (user) => emit(LoginSuccess(user)),
    );
  }
}
```

### 3.3 App-Level State
Use a lightweight **AppBloc/AuthBloc** at the top of the widget tree only for cross-cutting state (auth status, theme, locale). Everything else stays feature-scoped.

---

## 4. Navigation — go_router

### 4.1 Why go_router
- Declarative, URL-based routing (works for deep linking and web).
- Built-in support for nested navigation, redirects, and route guards.
- Integrates cleanly with Bloc via `refreshListenable` for auth-based redirection.

### 4.2 Structure
Centralize all routes in a single `app_router.dart`:

```dart
final goRouter = GoRouter(
  initialLocation: '/splash',
  refreshListenable: GoRouterRefreshStream(authBloc.stream),
  redirect: (context, state) {
    final isAuth = authBloc.state is Authenticated;
    final loggingIn = state.matchedLocation == '/login';
    if (!isAuth && !loggingIn) return '/login';
    if (isAuth && loggingIn) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    ShellRoute(
      builder: (context, state, child) => MainScaffold(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomePage()),
        GoRoute(
          path: '/profile/:id',
          builder: (_, state) => ProfilePage(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
```

### 4.3 Best Practices
- Keep route **paths as constants** (`AppRoutes.home`) to avoid typos.
- Use `ShellRoute` for bottom nav bars / persistent scaffolds.
- Pass complex data via `extra` sparingly — prefer IDs + fetching in the destination page.
- Each feature can expose its own `routes` list, merged into the root router (keeps navigation feature-first too).

---

## 5. Secure Caching — flutter_secure_storage

Used for **sensitive** data only: auth tokens, refresh tokens, encryption keys, biometric flags.

```dart
class SecureLocalDataSource {
  final FlutterSecureStorage storage;
  SecureLocalDataSource(this.storage);

  Future<void> saveToken(String token) =>
      storage.write(key: 'access_token', value: token);

  Future<String?> getToken() => storage.read(key: 'access_token');

  Future<void> clear() => storage.deleteAll();
}
```

**Guidelines:**
- Wrap it behind a `LocalDataSource` interface in the Data layer — never call `flutter_secure_storage` directly from Bloc or UI.
- Don't store large or non-sensitive data here (it's slower than regular storage). For general caching (lists, preferences, non-sensitive JSON), pair it with:
  - **Hive** or **Isar** — fast local NoSQL cache for offline-first data.
  - **shared_preferences** — simple non-sensitive key-value flags (theme, onboarding-seen).

---

## 6. Recommended Additional Packages

| Purpose | Package |
|---|---|
| Dependency Injection | `get_it` + `injectable` |
| Networking | `dio` (+ interceptors for auth/logging) |
| Functional error handling | `dartz` or `fpdart` (`Either<Failure, T>`) |
| Immutable models/states | `freezed` + `json_serializable` |
| Value equality | `equatable` (if not using freezed) |
| Environment config | `flutter_dotenv` |
| Local structured cache | `hive` / `isar` |
| Testing | `bloc_test`, `mocktail`, `flutter_test` |
| Logging | `logger` |
| Form validation | `formz` |

---

## 7. Project Structure (Feature-First)

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── di/                     # get_it / injectable setup
│   ├── error/                  # Failure, Exception classes
│   ├── network/                # Dio client, interceptors
│   ├── router/                 # go_router config, AppRoutes
│   ├── storage/                # SecureStorage & LocalStorage wrappers
│   ├── theme/
│   └── utils/
│
├── features/
│   └── auth/
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── auth_remote_data_source.dart
│       │   │   └── auth_local_data_source.dart
│       │   ├── models/
│       │   │   └── user_model.dart
│       │   └── repositories/
│       │       └── auth_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   └── user.dart
│       │   ├── repositories/
│       │   │   └── auth_repository.dart
│       │   └── usecases/
│       │       ├── login_user.dart
│       │       └── logout_user.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── auth_bloc.dart
│           │   ├── auth_event.dart
│           │   └── auth_state.dart
│           ├── pages/
│           │   └── login_page.dart
│           └── widgets/
│               └── login_form.dart
│
│   └── home/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── shared/
    ├── widgets/                # Reusable cross-feature widgets
    └── extensions/
```

---

## 8. Separation of Concerns — Rules of Thumb

1. **Widgets** never call repositories, data sources, or APIs directly.
2. **Bloc** never imports Flutter Material widgets — only Dart + domain layer.
3. **Domain layer** never imports Data or Presentation code, or any Flutter package.
4. **Repository implementations** decide caching strategy (remote-first, cache-first, offline fallback) — this logic is hidden from the Bloc.
5. **Error handling**: Data sources throw exceptions → Repository catches and converts to `Failure` → Bloc emits an error state with a user-friendly message.
6. **Dependency Injection**: All classes receive dependencies via constructor injection, registered once in `core/di`. Nothing is instantiated with `MyClass()` inside a widget or Bloc.

---

## 9. Suggested Data Flow (Login Example)

```
UI (LoginPage)
  → dispatches LoginSubmitted event
    → LoginBloc
      → calls LoginUser (use case)
        → calls AuthRepository (interface)
          → AuthRepositoryImpl
            → AuthRemoteDataSource (API call via Dio)
            → on success: AuthLocalDataSource (save token via flutter_secure_storage)
          → returns Either<Failure, User>
      → Bloc emits LoginSuccess / LoginError
  → UI rebuilds via BlocBuilder/BlocListener
  → go_router redirect logic detects auth change → navigates to /home
```

---

## 10. Testing Strategy

- **Domain**: Unit test use cases with mocked repositories.
- **Data**: Unit test repository implementations with mocked data sources (`mocktail`).
- **Presentation**: Test Bloc logic with `bloc_test` (event → expected state sequence).
- **Widgets**: `flutter_test` + `bloc_test`'s `BlocProvider` overrides for widget tests.
- Keep a `test/` folder mirroring the `lib/features/...` structure.

---

## 11. Summary

| Concern | Solution |
|---|---|
| Architecture | Clean Architecture (Data / Domain / Presentation) |
| State Management | Bloc / Cubit |
| Navigation | go_router (declarative + guards) |
| Secure Caching | flutter_secure_storage (tokens/keys only) |
| General Caching | Hive/Isar + shared_preferences |
| DI | get_it + injectable |
| Networking | Dio |
| Error Handling | Either/Failure pattern (dartz/fpdart) |
| Structure | Feature-first, layered per feature |
