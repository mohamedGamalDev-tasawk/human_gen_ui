# Feature 1.3 — Initial Habit Plan Generation — Implementation Plan

> **Model note:** This plan is written for execution by a lower-reasoning model
> (Gemini Flash). Every step includes exact file paths, class signatures, method
> bodies for critical logic, and expected outputs. Follow the order strictly.
> Do not skip steps or re-order layers.
>
> **Governed by:** `docs/guidelines/skills_usage.md`
> **Feature spec:** `docs/features/feature_1.3_initial_habit_plan_generation.md`
> **Architecture rules:** `docs/ARCHITECTURE.md`
> **Depends on:** Feature 1.1 (auth) + Feature 1.2 (onboarding profile)

---

## Skills to Apply

| Step | Skill | Purpose |
|---|---|---|
| Presentation — HabitPlanPage, HabitPlanCardWidget | `flutter-ui-ux` | Premium card design, Nabda theme tokens, micro-animations |
| Presentation — HabitPlanPage | `flutter-build-responsive-layout` | Adapts card layout for phone + tablet |
| After every Dart file | `dart-run-static-analysis` | Run `flutter analyze`; fix all issues before next step |
| Domain — all use cases | `dart-add-unit-test` | Unit test per use case |
| Bloc tests | `dart-generate-test-mocks` | Mock repositories with mocktail |
| Bloc states, card status | `dart-use-pattern-matching` | Exhaustive switch on sealed classes |
| Localization additions | `flutter-setup-localization` | Add habit plan strings to existing .arb files |

---

## Pre-requisites (Human Steps -- Verify Before Starting)

> [!IMPORTANT]
> Features 1.1 and 1.2 must be merged and compiling before this feature begins.
> The router should redirect authenticated users with `onboarding_status == completed`
> to the `/habit-plan` route (this is updated in Phase 3 of this plan).

1. **Firestore security rules:** The existing wildcard rule from 1.1 already covers
   `users/{uid}/habits/{habitId}` -- no additional rule changes needed.
2. **OnboardingBloc in `getIt`:** Feature 1.2 registers `OnboardingBloc` and
   `OnboardingRepository`. This feature reads `OnboardingProfile` data.
3. **`uuid` package installed:** Feature 1.2 added this. Verify it is in `pubspec.yaml`.

---

## Phase 0 -- No New Packages Required

All required packages are already in `pubspec.yaml`:
- `cloud_firestore` -- Firestore write for new habits
- `google_generative_ai` -- AI plan generation via `GenuiAdapter`
- `flutter_bloc`, `bloc`, `get_it`, `injectable` -- state + DI
- `fpdart` -- `Either<Failure, T>` error handling
- `equatable` -- entity equality
- `uuid` -- habit document IDs
- `mocktail`, `bloc_test` -- tests

No `flutter pub add` needed. Proceed directly to Phase 1.

---

## Phase 1 -- Domain Layer

### 1.1 Entity -- `lib/features/habit_plan/domain/entities/habit.dart`

```dart
import 'package:equatable/equatable.dart';

/// Core domain entity representing a single habit.
/// Pure Dart -- no Firebase imports.
class Habit extends Equatable {
  final String id;
  final String name;
  final String cadence;       // 'daily' | 'weekdays' | 'weekly' | 'custom'
  final List<String> customDays; // e.g. ['tue', 'thu']
  final String? targetTime;
  final String difficulty;    // 'easy' | 'medium' | 'hard'
  final String rationale;
  final String source;        // 'onboarding' | 'coach_adjustment' | 'manual'
  final bool active;
  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.name,
    required this.cadence,
    this.customDays = const [],
    this.targetTime,
    required this.difficulty,
    required this.rationale,
    required this.source,
    required this.active,
    required this.createdAt,
  });

  /// Returns a copy with the given fields replaced.
  Habit copyWith({
    String? id,
    String? name,
    String? cadence,
    List<String>? customDays,
    String? targetTime,
    String? difficulty,
    String? rationale,
    String? source,
    bool? active,
    DateTime? createdAt,
  }) =>
      Habit(
        id: id ?? this.id,
        name: name ?? this.name,
        cadence: cadence ?? this.cadence,
        customDays: customDays ?? this.customDays,
        targetTime: targetTime ?? this.targetTime,
        difficulty: difficulty ?? this.difficulty,
        rationale: rationale ?? this.rationale,
        source: source ?? this.source,
        active: active ?? this.active,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  List<Object?> get props => [
        id, name, cadence, customDays, targetTime,
        difficulty, rationale, source, active, createdAt,
      ];
}
```

### 1.2 Entity -- `lib/features/habit_plan/domain/entities/habit_plan_proposal.dart`

Represents a single AI-proposed card before the user acts on it.

```dart
import 'package:equatable/equatable.dart';

/// Status of one proposed habit_plan_card.
enum ProposalStatus { pending, accepted, skipped, adjusting }

/// One AI-proposed habit plan before the user accepts, adjusts, or skips it.
class HabitPlanProposal extends Equatable {
  final String tempId;        // Client-side UUID (not yet a Firestore doc ID).
  final String name;
  final String rationale;
  final String cadence;
  final List<String> customDays;
  final String difficulty;
  final String? targetTime;
  final ProposalStatus status;

  const HabitPlanProposal({
    required this.tempId,
    required this.name,
    required this.rationale,
    required this.cadence,
    this.customDays = const [],
    required this.difficulty,
    this.targetTime,
    this.status = ProposalStatus.pending,
  });

  HabitPlanProposal copyWith({
    String? tempId,
    String? name,
    String? rationale,
    String? cadence,
    List<String>? customDays,
    String? difficulty,
    String? targetTime,
    ProposalStatus? status,
  }) =>
      HabitPlanProposal(
        tempId: tempId ?? this.tempId,
        name: name ?? this.name,
        rationale: rationale ?? this.rationale,
        cadence: cadence ?? this.cadence,
        customDays: customDays ?? this.customDays,
        difficulty: difficulty ?? this.difficulty,
        targetTime: targetTime ?? this.targetTime,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => [
        tempId, name, rationale, cadence, customDays,
        difficulty, targetTime, status,
      ];
}
```

### 1.3 Repository Interface -- `lib/features/habit_plan/domain/repositories/habit_repository.dart`

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit.dart';

abstract interface class HabitRepository {
  /// Creates a new habit document in Firestore.
  /// Returns the created [Habit] with its Firestore-assigned ID.
  Future<Either<FirestoreFailure, Habit>> createHabit({
    required String uid,
    required Habit habit,
  });

  /// Checks if a habit with [name] already exists for this user.
  /// Used to prevent duplicates when re-running onboarding.
  Future<Either<FirestoreFailure, Habit?>> findHabitByName({
    required String uid,
    required String name,
  });

  /// Reads all active habits for [uid].
  Future<Either<FirestoreFailure, List<Habit>>> getActiveHabits(String uid);
}
```

### 1.4 Use Cases -- one file per use case in `lib/features/habit_plan/domain/usecases/`

**`generate_habit_plans.dart`**

This use case calls the AI data source to generate proposals. It does NOT
write to Firestore -- that happens only on Accept.

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../entities/habit_plan_proposal.dart';

/// Contract for the AI data source that generates plan proposals.
/// Declared here so the use case depends on an abstraction, not a concrete class.
abstract interface class HabitPlanAiDataSource {
  Future<Either<AiFailure, List<HabitPlanProposal>>> generatePlans({
    required OnboardingProfile profile,
    String? adjustmentText,
    HabitPlanProposal? proposalToAdjust,
  });
}

class GenerateHabitPlans {
  final HabitPlanAiDataSource _aiDataSource;
  const GenerateHabitPlans(this._aiDataSource);

  Future<Either<AiFailure, List<HabitPlanProposal>>> call({
    required OnboardingProfile profile,
    String? adjustmentText,
    HabitPlanProposal? proposalToAdjust,
  }) =>
      _aiDataSource.generatePlans(
        profile: profile,
        adjustmentText: adjustmentText,
        proposalToAdjust: proposalToAdjust,
      );
}
```

**`accept_habit_plan.dart`**

Writes a single proposal to Firestore as an active habit.

```dart
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit.dart';
import '../entities/habit_plan_proposal.dart';
import '../repositories/habit_repository.dart';

class AcceptHabitPlan {
  final HabitRepository _repository;
  const AcceptHabitPlan(this._repository);

  static const _uuid = Uuid();

  /// Converts a [proposal] into a [Habit] and writes it to Firestore.
  /// If a habit with the same name already exists, returns it instead
  /// of creating a duplicate (handles re-onboarding edge case).
  Future<Either<Failure, Habit>> call({
    required String uid,
    required HabitPlanProposal proposal,
  }) async {
    // Check for existing habit with same name (re-onboarding guard).
    final existing = await _repository.findHabitByName(
      uid: uid,
      name: proposal.name,
    );

    return existing.fold(
      (failure) => left(failure),
      (existingHabit) async {
        if (existingHabit != null) {
          // Already exists -- return it without creating a duplicate.
          return right(existingHabit);
        }

        final habit = Habit(
          id: _uuid.v4(),
          name: proposal.name,
          cadence: proposal.cadence,
          customDays: proposal.customDays,
          targetTime: proposal.targetTime,
          difficulty: proposal.difficulty,
          rationale: proposal.rationale,
          source: 'onboarding',
          active: true,
          createdAt: DateTime.now(),
        );

        return _repository.createHabit(uid: uid, habit: habit);
      },
    );
  }
}
```

**`get_active_habits.dart`**

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/habit.dart';
import '../repositories/habit_repository.dart';

class GetActiveHabits {
  final HabitRepository _repository;
  const GetActiveHabits(this._repository);

  Future<Either<FirestoreFailure, List<Habit>>> call(String uid) =>
      _repository.getActiveHabits(uid);
}
```

---

## Phase 2 -- Data Layer

### 2.1 Model -- `lib/features/habit_plan/data/models/habit_model.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/habit.dart';

/// Firestore-aware model extending [Habit].
class HabitModel extends Habit {
  const HabitModel({
    required super.id,
    required super.name,
    required super.cadence,
    super.customDays,
    super.targetTime,
    required super.difficulty,
    required super.rationale,
    required super.source,
    required super.active,
    required super.createdAt,
  });

  factory HabitModel.fromFirestore(Map<String, dynamic> data, String docId) {
    return HabitModel(
      id: docId,
      name: data['name'] as String? ?? '',
      cadence: data['cadence'] as String? ?? 'daily',
      customDays: List<String>.from(data['custom_days'] as List? ?? []),
      targetTime: data['target_time'] as String?,
      difficulty: data['difficulty'] as String? ?? 'easy',
      rationale: data['rationale'] as String? ?? '',
      source: data['source'] as String? ?? 'onboarding',
      active: data['active'] as bool? ?? true,
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'cadence': cadence,
        'custom_days': customDays,
        'target_time': targetTime,
        'difficulty': difficulty,
        'rationale': rationale,
        'source': source,
        'active': active,
        'created_at': Timestamp.fromDate(createdAt),
      };

  factory HabitModel.fromEntity(Habit entity) => HabitModel(
        id: entity.id,
        name: entity.name,
        cadence: entity.cadence,
        customDays: entity.customDays,
        targetTime: entity.targetTime,
        difficulty: entity.difficulty,
        rationale: entity.rationale,
        source: entity.source,
        active: entity.active,
        createdAt: entity.createdAt,
      );
}
```

### 2.2 Remote Data Source -- `lib/features/habit_plan/data/datasources/habit_remote_data_source.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/habit_model.dart';

abstract interface class HabitRemoteDataSource {
  Future<HabitModel> createHabit({
    required String uid,
    required HabitModel habit,
  });

  Future<HabitModel?> findHabitByName({
    required String uid,
    required String name,
  });

  Future<List<HabitModel>> getActiveHabits(String uid);
}

class HabitRemoteDataSourceImpl implements HabitRemoteDataSource {
  HabitRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  /// Firestore path: users/{uid}/habits/{habitId}
  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection('users').doc(uid).collection('habits');

  @override
  Future<HabitModel> createHabit({
    required String uid,
    required HabitModel habit,
  }) async {
    try {
      final docRef = _collection(uid).doc(habit.id);
      await docRef.set(habit.toFirestore());
      return habit;
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not create habit.');
    }
  }

  @override
  Future<HabitModel?> findHabitByName({
    required String uid,
    required String name,
  }) async {
    try {
      final query = await _collection(uid)
          .where('name', isEqualTo: name)
          .where('active', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;
      final doc = query.docs.first;
      return HabitModel.fromFirestore(doc.data(), doc.id);
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not search habits.');
    }
  }

  @override
  Future<List<HabitModel>> getActiveHabits(String uid) async {
    try {
      final query = await _collection(uid)
          .where('active', isEqualTo: true)
          .orderBy('created_at', descending: false)
          .get();

      return query.docs
          .map((doc) => HabitModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } on FirebaseException catch (e) {
      throw FirestoreException(e.message ?? 'Could not load habits.');
    }
  }
}
```

### 2.3 AI Data Source -- `lib/features/habit_plan/data/datasources/habit_plan_ai_data_source.dart`

This wraps `GenuiAdapter` to generate habit plan proposals from an onboarding profile.

```dart
import 'dart:convert';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';
import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/error/failures.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../../domain/entities/habit_plan_proposal.dart';
import '../../domain/usecases/generate_habit_plans.dart';

class HabitPlanAiDataSourceImpl implements HabitPlanAiDataSource {
  HabitPlanAiDataSourceImpl({
    required GenuiAdapter adapter,
    required SystemPromptLoader promptLoader,
  })  : _adapter = adapter,
        _promptLoader = promptLoader;

  final GenuiAdapter _adapter;
  final SystemPromptLoader _promptLoader;
  String? _cachedPrompt;
  static const _uuid = Uuid();

  Future<String> _getPrompt() async {
    _cachedPrompt ??= await _promptLoader.load('habit_plan_v1') ??
        _habitPlanFallbackPrompt;
    return _cachedPrompt!;
  }

  static const String _habitPlanFallbackPrompt =
      'You are generating an initial habit plan from the user onboarding '
      'profile. Propose 1 to 3 habit_plan_card widgets, never more. '
      'Every rationale must reference something the user actually said.';

  @override
  Future<Either<AiFailure, List<HabitPlanProposal>>> generatePlans({
    required OnboardingProfile profile,
  }) async {
    final systemPrompt = await _getPrompt();

    // Build the user message with the serialized onboarding profile.
    final profileJson = jsonEncode({
      'primary_goal': profile.primaryGoal,
      'goal_category': profile.goalCategory,
      'current_habits': profile.currentHabits,
      'available_days': profile.availableDays,
      'difficulty_preference': profile.difficultyPreference,
      'skipped_fields': profile.skippedFields,
    });

    final userMessage = 'Generate my habit plan. '
        'My onboarding profile: $profileJson';

    final result = await _adapter.sendMessage(
      userMessage: userMessage,
      history: [],
      systemPrompt: systemPrompt,
    );

    return result.fold(
      (failure) => left(failure),
      (rawText) {
        try {
          final proposals = _parseProposals(rawText);
          if (proposals.isEmpty) {
            return left(
              const AiFailure('AI did not return any habit proposals.'),
            );
          }
          return right(proposals);
        } catch (e) {
          return left(AiFailure('Could not parse habit proposals: $e'));
        }
      },
    );
  }

  /// Parses the raw AI response text into a list of [HabitPlanProposal].
  ///
  /// The AI may return:
  /// - A JSON array of habit_plan_card objects
  /// - A single habit_plan_card JSON object
  /// - JSON wrapped in markdown code fences
  ///
  /// All cases are handled gracefully.
  List<HabitPlanProposal> _parseProposals(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .trim();

    final decoded = jsonDecode(cleaned);

    List<Map<String, dynamic>> cards;
    if (decoded is List) {
      cards = decoded.cast<Map<String, dynamic>>();
    } else if (decoded is Map<String, dynamic>) {
      // Single card returned -- wrap in a list.
      if (decoded.containsKey('cards')) {
        // AI wrapped in { "cards": [...] }
        cards = (decoded['cards'] as List).cast<Map<String, dynamic>>();
      } else {
        cards = [decoded];
      }
    } else {
      return [];
    }

    // Cap at 3 maximum per spec.
    if (cards.length > 3) cards = cards.sublist(0, 3);

    return cards.map((card) {
      return HabitPlanProposal(
        tempId: _uuid.v4(),
        name: card['name'] as String? ?? 'New Habit',
        rationale: card['rationale'] as String? ?? '',
        cadence: card['cadence'] as String? ?? 'daily',
        customDays: List<String>.from(card['custom_days'] as List? ?? []),
        difficulty: card['difficulty'] as String? ?? 'easy',
        targetTime: card['target_time'] as String?,
      );
    }).toList();
  }
}
```

### 2.4 Repository Implementation -- `lib/features/habit_plan/data/repositories/habit_repository_impl.dart`

```dart
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_remote_data_source.dart';
import '../models/habit_model.dart';

class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this._remoteDataSource);
  final HabitRemoteDataSource _remoteDataSource;

  @override
  Future<Either<FirestoreFailure, Habit>> createHabit({
    required String uid,
    required Habit habit,
  }) async {
    try {
      final model = await _remoteDataSource.createHabit(
        uid: uid,
        habit: HabitModel.fromEntity(habit),
      );
      return right(model);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not create habit.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, Habit?>> findHabitByName({
    required String uid,
    required String name,
  }) async {
    try {
      final model = await _remoteDataSource.findHabitByName(
        uid: uid,
        name: name,
      );
      return right(model);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not search habits.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, List<Habit>>> getActiveHabits(
    String uid,
  ) async {
    try {
      final models = await _remoteDataSource.getActiveHabits(uid);
      return right(models);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not load habits.'));
    }
  }
}
```

---

## Phase 3 -- Core Updates

### 3.1 Register Dependencies -- `lib/features/habit_plan/data/di/habit_plan_module.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import '../../../../ai/genui_adapter.dart';
import '../../../../ai/prompt/system_prompt_loader.dart';
import '../../../../core/di/injection.dart';
import '../datasources/habit_remote_data_source.dart';
import '../datasources/habit_plan_ai_data_source.dart';
import '../../domain/usecases/generate_habit_plans.dart';

@module
abstract class HabitPlanModule {
  @lazySingleton
  HabitRemoteDataSource get habitRemoteDataSource =>
      HabitRemoteDataSourceImpl(
        firestore: getIt<FirebaseFirestore>(),
      );

  @lazySingleton
  HabitPlanAiDataSource get habitPlanAiDataSource =>
      HabitPlanAiDataSourceImpl(
        adapter: getIt<GenuiAdapter>(),
        promptLoader: SystemPromptLoader(),
      );
}
```

Annotate the following classes with their `@injectable` annotations:
- `HabitRepositoryImpl` -> `@LazySingleton(as: HabitRepository)`
- `GenerateHabitPlans` -> `@lazySingleton`
- `AcceptHabitPlan` -> `@lazySingleton`
- `GetActiveHabits` -> `@lazySingleton`

After adding all annotations, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3.2 Update Router Redirect -- `lib/core/router/app_router.dart`

The redirect must now handle four states (extending the 1.2 redirect):
1. **Unauthenticated** -> `/login`
2. **Authenticated + onboarding NOT completed** -> `/onboarding`
3. **Authenticated + onboarding completed + no active habits** -> `/habit-plan`
4. **Authenticated + onboarding completed + has active habits** -> `/home`

Update the redirect callback:

```dart
redirect: (context, state) {
  final isAuthenticated = authBloc.state is AuthAuthenticated;
  final onboardingCompleted =
      onboardingBloc.state is OnboardingCompleted;
  final habitPlanCompleted =
      habitPlanBloc.state is HabitPlanNavigateToHome;
  final onAuthRoute = state.matchedLocation.startsWith('/login') ||
      state.matchedLocation == AppRoutes.splash;
  final onOnboardingRoute =
      state.matchedLocation == AppRoutes.onboarding;
  final onHabitPlanRoute =
      state.matchedLocation == AppRoutes.habitPlan;

  // Not authenticated -> force login.
  if (!isAuthenticated && !onAuthRoute) return AppRoutes.login;

  // Authenticated but onboarding not done -> force onboarding.
  if (isAuthenticated && onAuthRoute && !onboardingCompleted) {
    return AppRoutes.onboarding;
  }

  // Onboarding done but no habits accepted yet -> force habit plan.
  if (isAuthenticated && onboardingCompleted && !habitPlanCompleted) {
    if (!onHabitPlanRoute && !onOnboardingRoute) {
      return AppRoutes.habitPlan;
    }
    if (onAuthRoute) return AppRoutes.habitPlan;
  }

  // Everything done -> home.
  if (isAuthenticated && habitPlanCompleted && (onAuthRoute || onOnboardingRoute || onHabitPlanRoute)) {
    return AppRoutes.home;
  }

  return null;
},
```

Also update `createRouter` signature to accept `HabitPlanBloc`:

```dart
GoRouter createRouter({
  required AuthBloc authBloc,
  required OnboardingBloc onboardingBloc,
  required HabitPlanBloc habitPlanBloc,
}) => ...
```

Update the `refreshListenable` to merge three streams:

```dart
refreshListenable: GoRouterRefreshStream(
  mergeStreams([
    authBloc.stream,
    onboardingBloc.stream,
    habitPlanBloc.stream,
  ]),
),
```

### 3.3 Update `lib/app.dart`

Add `HabitPlanBloc` provider:

```dart
MultiBlocProvider(
  providers: [
    BlocProvider<AuthBloc>(
      create: (_) => getIt<AuthBloc>()..add(AuthStarted()),
    ),
    BlocProvider<OnboardingBloc>(
      create: (_) => getIt<OnboardingBloc>(),
    ),
    BlocProvider<HabitPlanBloc>(
      create: (_) => getIt<HabitPlanBloc>(),
    ),
  ],
  child: MaterialApp.router(
    routerConfig: createRouter(
      authBloc: getIt<AuthBloc>(),
      onboardingBloc: getIt<OnboardingBloc>(),
      habitPlanBloc: getIt<HabitPlanBloc>(),
    ),
    // ... existing localization, theme config
  ),
);
```

---

## Phase 4 -- Presentation: Bloc

### 4.1 Events -- `lib/features/habit_plan/presentation/bloc/habit_plan_event.dart`

```dart
import '../../domain/entities/habit_plan_proposal.dart';

sealed class HabitPlanEvent {}

/// Dispatched when onboarding completes. Triggers AI plan generation.
final class HabitPlanGenerationStarted extends HabitPlanEvent {
  final String uid;
  HabitPlanGenerationStarted(this.uid);
}

/// Dispatched when the user taps Accept on a card.
final class HabitPlanAccepted extends HabitPlanEvent {
  final String proposalTempId;
  HabitPlanAccepted(this.proposalTempId);
}

/// Dispatched when the user edits card fields inline (client-side, no AI call).
final class HabitPlanAdjusted extends HabitPlanEvent {
  final String proposalTempId;
  final String? cadence;
  final List<String>? customDays;
  final String? difficulty;
  final String? targetTime;

  HabitPlanAdjusted({
    required this.proposalTempId,
    this.cadence,
    this.customDays,
    this.difficulty,
    this.targetTime,
  });
}

/// Dispatched when the user sends free-text edit that requires AI re-generation.
final class HabitPlanFreeTextAdjustRequested extends HabitPlanEvent {
  final String proposalTempId;
  final String freeText;

  HabitPlanFreeTextAdjustRequested({
    required this.proposalTempId,
    required this.freeText,
  });
}

/// Dispatched when the user taps Skip on a card.
final class HabitPlanSkipped extends HabitPlanEvent {
  final String proposalTempId;
  HabitPlanSkipped(this.proposalTempId);
}

/// Dispatched when the user taps "Continue to your plan" after accepting >= 1 habit.
final class HabitPlanContinueToHome extends HabitPlanEvent {}
```

### 4.2 States -- `lib/features/habit_plan/presentation/bloc/habit_plan_state.dart`

```dart
import 'package:equatable/equatable.dart';
import '../../domain/entities/habit.dart';
import '../../domain/entities/habit_plan_proposal.dart';

sealed class HabitPlanState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Initial state before generation starts.
final class HabitPlanInitial extends HabitPlanState {}

/// AI is generating habit plan proposals.
final class HabitPlanGenerating extends HabitPlanState {}

/// Proposals are loaded. The user can accept, adjust, or skip each one.
final class HabitPlanLoaded extends HabitPlanState {
  final List<HabitPlanProposal> proposals;
  final List<Habit> acceptedHabits;

  const HabitPlanLoaded({
    required this.proposals,
    this.acceptedHabits = const [],
  });

  /// True when at least one habit has been accepted.
  bool get hasAcceptedHabits => acceptedHabits.isNotEmpty;

  /// True when all proposals have been resolved (accepted or skipped).
  bool get allResolved => proposals.every(
        (p) => p.status != ProposalStatus.pending,
      );

  HabitPlanLoaded copyWith({
    List<HabitPlanProposal>? proposals,
    List<Habit>? acceptedHabits,
  }) =>
      HabitPlanLoaded(
        proposals: proposals ?? this.proposals,
        acceptedHabits: acceptedHabits ?? this.acceptedHabits,
      );

  @override
  List<Object?> get props => [proposals, acceptedHabits];
}

/// AI generation failed.
final class HabitPlanError extends HabitPlanState {
  final String message;
  const HabitPlanError(this.message);

  @override
  List<Object?> get props => [message];
}

/// User has accepted >= 1 habit and tapped continue.
/// Router detects this and navigates to Home.
final class HabitPlanNavigateToHome extends HabitPlanState {}
```

### 4.3 Bloc -- `lib/features/habit_plan/presentation/bloc/habit_plan_bloc.dart`

```dart
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/habit_plan_proposal.dart';
import '../../domain/usecases/accept_habit_plan.dart';
import '../../domain/usecases/generate_habit_plans.dart';
import '../../../onboarding/domain/entities/onboarding_profile.dart';
import '../../../onboarding/domain/usecases/get_onboarding_profile.dart';
import 'habit_plan_event.dart';
import 'habit_plan_state.dart';

@injectable
class HabitPlanBloc extends Bloc<HabitPlanEvent, HabitPlanState> {
  HabitPlanBloc({
    required GenerateHabitPlans generateHabitPlans,
    required AcceptHabitPlan acceptHabitPlan,
    required GetOnboardingProfile getOnboardingProfile,
  })  : _generateHabitPlans = generateHabitPlans,
        _acceptHabitPlan = acceptHabitPlan,
        _getOnboardingProfile = getOnboardingProfile,
        super(HabitPlanInitial()) {
    on<HabitPlanGenerationStarted>(_onGenerationStarted);
    on<HabitPlanAccepted>(_onAccepted);
    on<HabitPlanAdjusted>(_onAdjusted);
    on<HabitPlanFreeTextAdjustRequested>(_onFreeTextAdjust);
    on<HabitPlanSkipped>(_onSkipped);
    on<HabitPlanContinueToHome>(_onContinueToHome);
  }

  final GenerateHabitPlans _generateHabitPlans;
  final AcceptHabitPlan _acceptHabitPlan;
  final GetOnboardingProfile _getOnboardingProfile;

  late String _uid;

  // -------------------------------------------------------------------------
  // Handlers
  // -------------------------------------------------------------------------

  Future<void> _onGenerationStarted(
    HabitPlanGenerationStarted event,
    Emitter<HabitPlanState> emit,
  ) async {
    _uid = event.uid;
    emit(HabitPlanGenerating());

    // 1. Load onboarding profile.
    final profileResult = await _getOnboardingProfile(_uid);
    final profile = profileResult.fold(
      (_) => OnboardingProfile.defaults,
      (p) => p ?? OnboardingProfile.defaults,
    );

    // 2. Generate plans from AI.
    final plansResult = await _generateHabitPlans(profile: profile);

    plansResult.fold(
      (failure) => emit(HabitPlanError(failure.message)),
      (proposals) => emit(HabitPlanLoaded(proposals: proposals)),
    );
  }

  Future<void> _onAccepted(
    HabitPlanAccepted event,
    Emitter<HabitPlanState> emit,
  ) async {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    // Find the proposal by tempId.
    final proposalIndex = current.proposals
        .indexWhere((p) => p.tempId == event.proposalTempId);
    if (proposalIndex == -1) return;

    final proposal = current.proposals[proposalIndex];

    // Write to Firestore.
    final result = await _acceptHabitPlan(uid: _uid, proposal: proposal);

    result.fold(
      (failure) {
        // Keep loaded state. UI shows error SnackBar.
      },
      (habit) {
        // Spec: "check for an existing active habit... if found, treat as an Adjust rather than a new Accept."
        // If the use case returned an existing habit, its createdAt will be in the past.
        final isDuplicate = habit.createdAt.isBefore(DateTime.now().subtract(const Duration(seconds: 5)));

        final updatedProposals = List<HabitPlanProposal>.from(current.proposals);
        updatedProposals[proposalIndex] = proposal.copyWith(
          status: isDuplicate ? ProposalStatus.adjusting : ProposalStatus.accepted,
        );

        emit(current.copyWith(
          proposals: updatedProposals,
          acceptedHabits: isDuplicate ? current.acceptedHabits : [...current.acceptedHabits, habit],
        ));
      },
    );
  }

  void _onAdjusted(
    HabitPlanAdjusted event,
    Emitter<HabitPlanState> emit,
  ) {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final proposalIndex = current.proposals
        .indexWhere((p) => p.tempId == event.proposalTempId);
    if (proposalIndex == -1) return;

    final proposal = current.proposals[proposalIndex];
    final updated = proposal.copyWith(
      cadence: event.cadence,
      customDays: event.customDays,
      difficulty: event.difficulty,
      targetTime: event.targetTime,
    );

    final updatedProposals = List<HabitPlanProposal>.from(current.proposals);
    updatedProposals[proposalIndex] = updated;

    emit(current.copyWith(proposals: updatedProposals));
  }

  Future<void> _onFreeTextAdjust(
    HabitPlanFreeTextAdjustRequested event,
    Emitter<HabitPlanState> emit,
  ) async {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    // Re-invoke AI for this specific card.
    // Build a mini-profile from the current proposal context + user edit.
    final profileResult = await _getOnboardingProfile(_uid);
    final profile = profileResult.fold(
      (_) => OnboardingProfile.defaults,
      (p) => p ?? OnboardingProfile.defaults,
    );

    // Ask AI to regenerate just this one card, passing the user's free text.
    final proposalIndex = current.proposals
        .indexWhere((p) => p.tempId == event.proposalTempId);
    if (proposalIndex == -1) return;

    final result = await _generateHabitPlans(
      profile: profile,
      adjustmentText: event.freeText,
      proposalToAdjust: current.proposals[proposalIndex],
    );

    result.fold(
      (failure) {
        // Keep existing state, UI can show error SnackBar.
      },
      (newProposals) {
        if (newProposals.isEmpty) return;

        // Replace the adjusted proposal with the first new proposal.
        final proposalIndex = current.proposals
            .indexWhere((p) => p.tempId == event.proposalTempId);
        if (proposalIndex == -1) return;

        final updatedProposals =
            List<HabitPlanProposal>.from(current.proposals);
        updatedProposals[proposalIndex] = newProposals.first.copyWith(
          tempId: event.proposalTempId, // Keep the same tempId for UI stability.
        );

        emit(current.copyWith(proposals: updatedProposals));
      },
    );
  }

  void _onSkipped(
    HabitPlanSkipped event,
    Emitter<HabitPlanState> emit,
  ) {
    final current = state;
    if (current is! HabitPlanLoaded) return;

    final proposalIndex = current.proposals
        .indexWhere((p) => p.tempId == event.proposalTempId);
    if (proposalIndex == -1) return;

    final updatedProposals = List<HabitPlanProposal>.from(current.proposals);
    updatedProposals[proposalIndex] =
        current.proposals[proposalIndex].copyWith(status: ProposalStatus.skipped);

    emit(current.copyWith(proposals: updatedProposals));
  }

  void _onContinueToHome(
    HabitPlanContinueToHome event,
    Emitter<HabitPlanState> emit,
  ) {
    emit(HabitPlanNavigateToHome());
  }
}
```

After writing the Bloc, run:
```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Phase 5 -- Presentation: Page and Widgets

> **Apply `flutter-ui-ux` skill before writing any of these files.**
> **Apply `flutter-build-responsive-layout` skill for card layout.**

### Pages and widgets to create

| File | Location | Purpose |
|---|---|---|
| `habit_plan_page.dart` | `lib/features/habit_plan/presentation/pages/` | Replace stub -- shows proposals |
| `habit_plan_card_widget.dart` | `lib/features/habit_plan/presentation/widgets/` | Individual card with Accept/Adjust/Skip |
| `habit_plan_edit_sheet.dart` | `lib/features/habit_plan/presentation/widgets/` | Bottom sheet for inline edits |

### 5.1 Update CatalogRenderer -- `lib/ai/catalog/catalog_renderer.dart`

Replace the placeholder in `_buildHabitPlanCard`. Find this block:

```dart
// TODO(feature-1.3): Wire real HabitPlanCardWidget from catalog/widgets/.
return _PlaceholderCatalogWidget(
  label: 'habit_plan_card',
  description: '$name -- $rationale',
);
```

Replace it with:

```dart
final cadence = data['cadence'] as String? ?? 'daily';
final customDays = List<String>.from(data['custom_days'] as List? ?? []);
final difficulty = data['difficulty'] as String? ?? 'easy';
final targetTime = data['target_time'] as String?;

return HabitPlanCardWidget(
  name: name,
  rationale: rationale,
  cadence: cadence,
  customDays: customDays,
  difficulty: difficulty,
  targetTime: targetTime,
  onAccept: () => onEvent?.call({
    'type': 'habit_accepted',
    'name': name,
  }),
  onAdjust: () => onEvent?.call({
    'type': 'habit_adjust',
    'name': name,
  }),
  onSkip: () => onEvent?.call({
    'type': 'habit_skipped',
    'name': name,
  }),
);
```

Add the import at the top of `catalog_renderer.dart`:
```dart
import '../../features/habit_plan/presentation/widgets/habit_plan_card_widget.dart';
```

### 5.2 `HabitPlanCardWidget` -- `lib/features/habit_plan/presentation/widgets/habit_plan_card_widget.dart`

> **Apply `flutter-ui-ux` skill.** Key design requirements:
> - Card with rounded corners (16px), slight elevation, gradient accent strip at left
> - Habit name in titleMedium bold
> - Rationale text in bodySmall, secondary color -- this is the personal touch
> - Info row: cadence icon + text, difficulty chip colored by level (green/amber/red)
> - Optional target time shown if present
> - Three action buttons at bottom: Accept (filled primary), Adjust (outlined), Skip (text)
> - Accepted state: green checkmark overlay, buttons disabled, brief confetti micro-animation
> - Skipped state: card fades out with opacity animation

```dart
import 'package:flutter/material.dart';

/// Displays one AI-proposed habit plan with Accept / Adjust / Skip actions.
class HabitPlanCardWidget extends StatelessWidget {
  final String name;
  final String rationale;
  final String cadence;
  final List<String> customDays;
  final String difficulty;
  final String? targetTime;
  final bool isAccepted;
  final bool isSkipped;
  final VoidCallback? onAccept;
  final VoidCallback? onAdjust;
  final VoidCallback? onSkip;

  const HabitPlanCardWidget({
    super.key,
    required this.name,
    required this.rationale,
    required this.cadence,
    this.customDays = const [],
    required this.difficulty,
    this.targetTime,
    this.isAccepted = false,
    this.isSkipped = false,
    this.onAccept,
    this.onAdjust,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedOpacity(
      opacity: isSkipped ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 400),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Habit name + accepted badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isAccepted)
                    Icon(
                      Icons.check_circle,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Rationale (the personal touch -- references user's words)
              Text(
                rationale,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),

              // Info row: cadence + difficulty
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.calendar_today_rounded,
                    label: _cadenceLabel,
                    theme: theme,
                  ),
                  _DifficultyChip(difficulty: difficulty, theme: theme),
                  if (targetTime != null)
                    _InfoChip(
                      icon: Icons.access_time_rounded,
                      label: targetTime!,
                      theme: theme,
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Action buttons
              if (!isAccepted && !isSkipped)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: onAccept,
                        child: const Text('Accept'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: onAdjust,
                      child: const Text('Adjust'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onSkip,
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              if (isAccepted)
                Text(
                  'Added to your plan!',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String get _cadenceLabel => switch (cadence) {
        'daily' => 'Every day',
        'weekdays' => 'Weekdays',
        'weekly' => 'Once a week',
        'custom' => customDays.join(', '),
        _ => cadence,
      };
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final ThemeData theme;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  final String difficulty;
  final ThemeData theme;

  const _DifficultyChip({required this.difficulty, required this.theme});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (difficulty) {
      'easy' => (Colors.green, 'Easy'),
      'medium' => (Colors.amber.shade700, 'Medium'),
      'hard' => (Colors.red, 'Hard'),
      _ => (Colors.grey, difficulty),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
```

### 5.3 `HabitPlanEditSheet` -- `lib/features/habit_plan/presentation/widgets/habit_plan_edit_sheet.dart`

Bottom sheet for inline field edits (Adjust action).

```dart
import 'package:flutter/material.dart';
import '../../domain/entities/habit_plan_proposal.dart';

/// Bottom sheet for editing a habit plan proposal inline.
/// Returns the edited values via [onSave] callback.
class HabitPlanEditSheet extends StatefulWidget {
  final HabitPlanProposal proposal;
  final void Function({
    String? cadence,
    List<String>? customDays,
    String? difficulty,
    String? targetTime,
  }) onSave;
  final void Function(String freeText) onFreeTextSubmit;

  const HabitPlanEditSheet({
    super.key,
    required this.proposal,
    required this.onSave,
    required this.onFreeTextSubmit,
  });

  @override
  State<HabitPlanEditSheet> createState() => _HabitPlanEditSheetState();
}

class _HabitPlanEditSheetState extends State<HabitPlanEditSheet> {
  late String _cadence;
  late String _difficulty;
  late String? _targetTime;
  final _freeTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cadence = widget.proposal.cadence;
    _difficulty = widget.proposal.difficulty;
    _targetTime = widget.proposal.targetTime;
  }

  @override
  void dispose() {
    _freeTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Adjust: ${widget.proposal.name}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Cadence dropdown
          DropdownButtonFormField<String>(
            value: _cadence,
            decoration: const InputDecoration(labelText: 'Cadence'),
            items: const [
              DropdownMenuItem(value: 'daily', child: Text('Every day')),
              DropdownMenuItem(value: 'weekdays', child: Text('Weekdays')),
              DropdownMenuItem(value: 'weekly', child: Text('Once a week')),
              DropdownMenuItem(value: 'custom', child: Text('Custom')),
            ],
            onChanged: (v) => setState(() => _cadence = v ?? _cadence),
          ),
          const SizedBox(height: 12),

          // Difficulty dropdown
          DropdownButtonFormField<String>(
            value: _difficulty,
            decoration: const InputDecoration(labelText: 'Difficulty'),
            items: const [
              DropdownMenuItem(value: 'easy', child: Text('Easy')),
              DropdownMenuItem(value: 'medium', child: Text('Medium')),
              DropdownMenuItem(value: 'hard', child: Text('Hard')),
            ],
            onChanged: (v) => setState(() => _difficulty = v ?? _difficulty),
          ),
          const SizedBox(height: 16),

          // Free text input for complex edits
          TextField(
            controller: _freeTextController,
            decoration: InputDecoration(
              labelText: 'Or describe what you want to change...',
              hintText: 'e.g. make it every other day instead',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded),
                onPressed: () {
                  final text = _freeTextController.text.trim();
                  if (text.isNotEmpty) {
                    widget.onFreeTextSubmit(text);
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Save button for field edits
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSave(
                  cadence: _cadence,
                  difficulty: _difficulty,
                  targetTime: _targetTime,
                );
                Navigator.of(context).pop();
              },
              child: const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}
```

### 5.4 `HabitPlanPage` -- `lib/features/habit_plan/presentation/pages/habit_plan_page.dart`

Replace the existing stub entirely.

> **Apply `flutter-ui-ux` skill.** Key design requirements:
> - Top section: coach avatar + message "Here are some habits based on what you shared"
> - Cards in a scrollable list with staggered entry animation
> - Bottom bar: "Continue to your plan" button (visible only when >= 1 accepted)
> - If all cards skipped: show follow-up prompt "What would work better?"
> - Loading state: skeleton card placeholders with shimmer animation
> - Error state: `ErrorRetryView` shared widget with retry button

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/error_retry_view.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/habit_plan_proposal.dart';
import '../bloc/habit_plan_bloc.dart';
import '../bloc/habit_plan_event.dart';
import '../bloc/habit_plan_state.dart';
import '../widgets/habit_plan_card_widget.dart';
import '../widgets/habit_plan_edit_sheet.dart';

class HabitPlanPage extends StatefulWidget {
  const HabitPlanPage({super.key});

  @override
  State<HabitPlanPage> createState() => _HabitPlanPageState();
}

class _HabitPlanPageState extends State<HabitPlanPage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<HabitPlanBloc>()
          .add(HabitPlanGenerationStarted(authState.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitPlanBloc, HabitPlanState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              'Your Plan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: switch (state) {
            HabitPlanInitial() => const SizedBox.shrink(),
            HabitPlanGenerating() => _buildLoading(context),
            HabitPlanLoaded() => _buildLoaded(context, state),
            HabitPlanError(:final message) => ErrorRetryView(
                message: message,
                onRetry: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context
                        .read<HabitPlanBloc>()
                        .add(HabitPlanGenerationStarted(authState.user.uid));
                  }
                },
              ),
            HabitPlanNavigateToHome() => const SizedBox.shrink(),
          },
        );
      },
    );
  }

  Widget _buildLoading(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Creating your habit plan...'),
        ],
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, HabitPlanLoaded state) {
    final pendingProposals = state.proposals
        .where((p) => p.status != ProposalStatus.skipped)
        .toList();

    // All skipped -- show follow-up prompt.
    final allSkipped = state.proposals.every(
      (p) => p.status == ProposalStatus.skipped,
    );

    return Column(
      children: [
        // Coach message
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Text(
            allSkipped
                ? 'No worries! What kind of habit would work better for you?'
                : 'Based on what you shared, here are some habits to get you started:',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ),

        // Proposal cards
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: pendingProposals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final proposal = pendingProposals[index];
              return HabitPlanCardWidget(
                name: proposal.name,
                rationale: proposal.rationale,
                cadence: proposal.cadence,
                customDays: proposal.customDays,
                difficulty: proposal.difficulty,
                targetTime: proposal.targetTime,
                isAccepted: proposal.status == ProposalStatus.accepted,
                isSkipped: proposal.status == ProposalStatus.skipped,
                onAccept: () => context
                    .read<HabitPlanBloc>()
                    .add(HabitPlanAccepted(proposal.tempId)),
                onAdjust: () => _showEditSheet(context, proposal),
                onSkip: () => context
                    .read<HabitPlanBloc>()
                    .add(HabitPlanSkipped(proposal.tempId)),
              );
            },
          ),
        ),

        // Continue button
        if (state.hasAcceptedHabits)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context
                      .read<HabitPlanBloc>()
                      .add(HabitPlanContinueToHome()),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Continue to your plan'),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showEditSheet(BuildContext context, HabitPlanProposal proposal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => HabitPlanEditSheet(
        proposal: proposal,
        onSave: ({cadence, customDays, difficulty, targetTime}) {
          context.read<HabitPlanBloc>().add(HabitPlanAdjusted(
                proposalTempId: proposal.tempId,
                cadence: cadence,
                customDays: customDays,
                difficulty: difficulty,
                targetTime: targetTime,
              ));
        },
        onFreeTextSubmit: (freeText) {
          context.read<HabitPlanBloc>().add(HabitPlanFreeTextAdjustRequested(
                proposalTempId: proposal.tempId,
                freeText: freeText,
              ));
        },
      ),
    );
  }
}
```

---

## Phase 6 -- System Prompt Update

### 6.1 Add Habit Plan System Prompt -- `assets/prompts/system_prompt_habit_plan_v1.md`

Create a **new** prompt file. Do NOT modify `system_prompt_v1.md` or
`system_prompt_onboarding_v1.md`.

```markdown
# System Prompt -- Habit Plan Generation v1
# Tracked in version control. Treat changes as code changes.
# Used by: feature 1.3 (initial habit plan generation only).

## Instructions

You are generating an initial habit plan from the user's completed onboarding
profile. The profile JSON is provided in the user message.

### Rules
1. Propose 1 to 3 habit_plan_card widgets. NEVER more than 3.
2. Return a JSON array of habit_plan_card objects.
3. Map the profile fields into each card:
   - goal_category + difficulty_preference -> difficulty field
   - available_days -> cadence or custom_days field
4. Every rationale MUST reference something the user actually said or chose
   during onboarding. Never use generic template sentences like "Building
   healthy habits is important". Instead say things like "Since you mentioned
   wanting to run in the mornings..." or "You said you have Mon, Wed, Fri
   available, so..."
5. If the profile has skipped fields, choose a sensible default and do NOT
   call attention to the skip in the rationale.
6. If the goal is vague (e.g. "get healthier"), propose a concrete low-effort
   starter habit rather than asking clarifying questions.
7. If difficulty = "hard" but available_days has very few days, moderate the
   proposal and briefly explain in the rationale.
8. Cadence values must be exactly one of: "daily", "weekdays", "weekly", "custom".
9. If cadence is "custom", the custom_days array must contain the exact day
   abbreviations: "mon", "tue", "wed", "thu", "fri", "sat", "sun".
10. Difficulty values must be exactly one of: "easy", "medium", "hard".

### Response Format
Return ONLY a JSON array. No markdown, no extra text outside the JSON.

```json
[
  {
    "widget": "habit_plan_card",
    "name": "string",
    "rationale": "string",
    "cadence": "daily | weekdays | weekly | custom",
    "custom_days": ["mon", "wed"],
    "difficulty": "easy | medium | hard",
    "target_time": "string or null"
  }
]
```
```

### 6.2 Register Prompt Asset

The `assets/prompts/` directory is already registered as an asset folder in
`pubspec.yaml`. The new file is automatically included. No change needed.

---

## Phase 7 -- Localization Additions

Append the following keys to the existing `.arb` files. Do NOT overwrite the
files -- only add the new keys.

**`lib/l10n/app_en.arb` additions:**
```json
  "habitPlanTitle": "Your Plan",
  "habitPlanGenerating": "Creating your habit plan...",
  "habitPlanCoachMessage": "Based on what you shared, here are some habits to get you started:",
  "habitPlanAllSkipped": "No worries! What kind of habit would work better for you?",
  "habitPlanAccept": "Accept",
  "habitPlanAdjust": "Adjust",
  "habitPlanSkip": "Skip",
  "habitPlanAccepted": "Added to your plan!",
  "habitPlanContinue": "Continue to your plan",
  "habitPlanEditTitle": "Adjust",
  "habitPlanEditCadence": "Cadence",
  "habitPlanEditDifficulty": "Difficulty",
  "habitPlanEditFreeText": "Or describe what you want to change...",
  "habitPlanEditSave": "Save Changes",
  "habitPlanCadenceDaily": "Every day",
  "habitPlanCadenceWeekdays": "Weekdays",
  "habitPlanCadenceWeekly": "Once a week",
  "habitPlanCadenceCustom": "Custom",
  "habitPlanDifficultyEasy": "Easy",
  "habitPlanDifficultyMedium": "Medium",
  "habitPlanDifficultyHard": "Hard"
```

**`lib/l10n/app_ar.arb` additions:**
```json
  "habitPlanTitle": "خطتك",
  "habitPlanGenerating": "جاري إنشاء خطة العادات...",
  "habitPlanCoachMessage": "بناء على ما شاركته، إليك بعض العادات لتبدأ بها:",
  "habitPlanAllSkipped": "لا بأس! ما نوع العادة التي ستناسبك أكثر؟",
  "habitPlanAccept": "قبول",
  "habitPlanAdjust": "تعديل",
  "habitPlanSkip": "تخطي",
  "habitPlanAccepted": "تمت الإضافة إلى خطتك!",
  "habitPlanContinue": "متابعة إلى خطتك",
  "habitPlanEditTitle": "تعديل",
  "habitPlanEditCadence": "التكرار",
  "habitPlanEditDifficulty": "الصعوبة",
  "habitPlanEditFreeText": "أو اوصف ما تريد تغييره...",
  "habitPlanEditSave": "حفظ التغييرات",
  "habitPlanCadenceDaily": "كل يوم",
  "habitPlanCadenceWeekdays": "أيام العمل",
  "habitPlanCadenceWeekly": "مرة في الأسبوع",
  "habitPlanCadenceCustom": "مخصص",
  "habitPlanDifficultyEasy": "سهل",
  "habitPlanDifficultyMedium": "متوسط",
  "habitPlanDifficultyHard": "صعب"
```

After adding strings, run:
```bash
flutter gen-l10n
```

---

## Phase 8 -- Tests

### 8.1 Use Case Tests -- `test/features/habit_plan/usecases/`

> Apply `dart-add-unit-test` + `dart-generate-test-mocks` skills.

Create `test/features/habit_plan/usecases/mock_habit_repository.dart`:
```dart
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/habit_plan/domain/repositories/habit_repository.dart';

class MockHabitRepository extends Mock implements HabitRepository {}
```

Create `test/features/habit_plan/usecases/mock_habit_plan_ai.dart`:
```dart
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/habit_plan/domain/usecases/generate_habit_plans.dart';

class MockHabitPlanAiDataSource extends Mock implements HabitPlanAiDataSource {}
```

**`accept_habit_plan_test.dart`** (representative):
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/habit_plan/domain/entities/habit.dart';
import 'package:nabda/features/habit_plan/domain/entities/habit_plan_proposal.dart';
import 'package:nabda/features/habit_plan/domain/usecases/accept_habit_plan.dart';
import 'mock_habit_repository.dart';

void main() {
  late MockHabitRepository mockRepo;
  late AcceptHabitPlan useCase;

  const tUid = 'test-uid-123';
  const tProposal = HabitPlanProposal(
    tempId: 'temp-1',
    name: 'Morning Run',
    rationale: 'Since you said mornings work best...',
    cadence: 'weekdays',
    difficulty: 'medium',
  );

  setUp(() {
    mockRepo = MockHabitRepository();
    useCase = AcceptHabitPlan(mockRepo);
    registerFallbackValue(Habit(
      id: '',
      name: '',
      cadence: '',
      difficulty: '',
      rationale: '',
      source: '',
      active: true,
      createdAt: DateTime.now(),
    ));
  });

  test('creates a new habit when no duplicate exists', () async {
    when(() => mockRepo.findHabitByName(uid: tUid, name: tProposal.name))
        .thenAnswer((_) async => right(null));
    when(() => mockRepo.createHabit(uid: tUid, habit: any(named: 'habit')))
        .thenAnswer((_) async => right(Habit(
              id: 'generated-id',
              name: tProposal.name,
              cadence: tProposal.cadence,
              difficulty: tProposal.difficulty,
              rationale: tProposal.rationale,
              source: 'onboarding',
              active: true,
              createdAt: DateTime.now(),
            )));

    final result = await useCase(uid: tUid, proposal: tProposal);

    expect(result.isRight(), true);
    verify(() => mockRepo.createHabit(uid: tUid, habit: any(named: 'habit')))
        .called(1);
  });

  test('returns existing habit when duplicate name found', () async {
    final existingHabit = Habit(
      id: 'existing-id',
      name: tProposal.name,
      cadence: 'daily',
      difficulty: 'easy',
      rationale: 'old rationale',
      source: 'onboarding',
      active: true,
      createdAt: DateTime.now(),
    );

    when(() => mockRepo.findHabitByName(uid: tUid, name: tProposal.name))
        .thenAnswer((_) async => right(existingHabit));

    final result = await useCase(uid: tUid, proposal: tProposal);

    expect(result.isRight(), true);
    verifyNever(
        () => mockRepo.createHabit(uid: tUid, habit: any(named: 'habit')));
  });

  test('returns FirestoreFailure on error', () async {
    when(() => mockRepo.findHabitByName(uid: tUid, name: tProposal.name))
        .thenAnswer(
            (_) async => left(const FirestoreFailure('Search failed.')));

    final result = await useCase(uid: tUid, proposal: tProposal);

    expect(result.isLeft(), true);
  });
}
```

Write a test file for each of the 3 use cases:
- `generate_habit_plans_test.dart`
- `accept_habit_plan_test.dart`
- `get_active_habits_test.dart`

### 8.2 Bloc Tests -- `test/features/habit_plan/bloc/habit_plan_bloc_test.dart`

> Apply `dart-generate-test-mocks` + `dart-use-pattern-matching` skills.

Create `test/features/habit_plan/bloc/mocks.dart`:
```dart
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/habit_plan/domain/usecases/generate_habit_plans.dart';
import 'package:nabda/features/habit_plan/domain/usecases/accept_habit_plan.dart';
import 'package:nabda/features/onboarding/domain/usecases/get_onboarding_profile.dart';

class MockGenerateHabitPlans extends Mock implements GenerateHabitPlans {}
class MockAcceptHabitPlan extends Mock implements AcceptHabitPlan {}
class MockGetOnboardingProfile extends Mock implements GetOnboardingProfile {}
```

Key test cases to implement:

```dart
blocTest<HabitPlanBloc, HabitPlanState>(
  'emits [HabitPlanGenerating, HabitPlanLoaded] on successful generation',
  // Mock getOnboardingProfile -> right(tProfile)
  // Mock generateHabitPlans -> right([tProposal1, tProposal2])
  expect: () => [isA<HabitPlanGenerating>(), isA<HabitPlanLoaded>()],
);

blocTest<HabitPlanBloc, HabitPlanState>(
  'emits [HabitPlanGenerating, HabitPlanError] when AI fails',
  // Mock generateHabitPlans -> left(AiFailure('AI unavailable'))
  expect: () => [isA<HabitPlanGenerating>(), isA<HabitPlanError>()],
);

blocTest<HabitPlanBloc, HabitPlanState>(
  'updates proposal status to accepted and adds habit on HabitPlanAccepted',
  seed: () => tLoadedState,
  // Mock acceptHabitPlan -> right(tHabit)
  expect: () => [
    isA<HabitPlanLoaded>()
        .having((s) => s.acceptedHabits.length, 'acceptedHabits', 1),
  ],
);

blocTest<HabitPlanBloc, HabitPlanState>(
  'updates proposal fields on HabitPlanAdjusted (no AI call)',
  seed: () => tLoadedState,
  // No mock needed -- pure client-side
  verify: (_) {
    verifyNever(() => mockGenerateHabitPlans(profile: any(named: 'profile')));
  },
);

blocTest<HabitPlanBloc, HabitPlanState>(
  'updates proposal status to skipped on HabitPlanSkipped',
  seed: () => tLoadedState,
  expect: () => [
    isA<HabitPlanLoaded>().having(
      (s) => s.proposals.first.status,
      'status',
      ProposalStatus.skipped,
    ),
  ],
);

blocTest<HabitPlanBloc, HabitPlanState>(
  'emits HabitPlanNavigateToHome on HabitPlanContinueToHome',
  seed: () => tLoadedStateWithAccepted,
  expect: () => [isA<HabitPlanNavigateToHome>()],
);
```

### 8.3 Widget Tests -- `test/features/habit_plan/presentation/`

> Apply `flutter-add-widget-test` skill.

**`habit_plan_card_widget_test.dart`:**
- Renders habit name and rationale text
- Shows cadence and difficulty chips
- Accept button dispatches tap callback
- Adjust button dispatches tap callback
- Skip button dispatches tap callback
- Accepted state shows checkmark, hides action buttons
- Skipped state applies opacity animation

**`habit_plan_page_test.dart`:**
- `HabitPlanGenerating` state -> loading indicator shown
- `HabitPlanLoaded` state with proposals -> cards rendered
- `HabitPlanError` state -> `ErrorRetryView` shown with retry button
- Tapping Accept on a card -> `HabitPlanAccepted` dispatched
- Continue button visible only when `hasAcceptedHabits` is true

---

## Phase 9 -- Final Analysis

Run:
```bash
flutter analyze --no-fatal-infos
flutter test
```

Both must pass with zero errors before the feature is considered complete.

---

## File Checklist

```
assets/
  prompts/
    system_prompt_habit_plan_v1.md              [NEW]

lib/
  ai/
    catalog/
      catalog_renderer.dart                     [MODIFY -- wire HabitPlanCardWidget]
  core/
    router/
      app_router.dart                           [MODIFY -- habit plan redirect logic]
  app.dart                                      [MODIFY -- add HabitPlanBloc provider]
  l10n/
    app_en.arb                                  [MODIFY -- add habit plan strings]
    app_ar.arb                                  [MODIFY -- add habit plan strings]
  features/
    habit_plan/
      domain/
        entities/
          habit.dart                            [NEW]
          habit_plan_proposal.dart              [NEW]
        repositories/
          habit_repository.dart                 [NEW]
        usecases/
          generate_habit_plans.dart             [NEW]
          accept_habit_plan.dart                [NEW]
          get_active_habits.dart                [NEW]
      data/
        datasources/
          habit_remote_data_source.dart         [NEW]
          habit_plan_ai_data_source.dart        [NEW]
        models/
          habit_model.dart                      [NEW]
        repositories/
          habit_repository_impl.dart            [NEW]
        di/
          habit_plan_module.dart                [NEW]
      presentation/
        bloc/
          habit_plan_bloc.dart                  [NEW]
          habit_plan_event.dart                 [NEW]
          habit_plan_state.dart                 [NEW]
        pages/
          habit_plan_page.dart                  [MODIFY -- replace stub]
        widgets/
          habit_plan_card_widget.dart            [NEW]
          habit_plan_edit_sheet.dart             [NEW]

test/
  features/
    habit_plan/
      usecases/
        mock_habit_repository.dart              [NEW]
        mock_habit_plan_ai.dart                 [NEW]
        generate_habit_plans_test.dart          [NEW]
        accept_habit_plan_test.dart             [NEW]
        get_active_habits_test.dart             [NEW]
      bloc/
        mocks.dart                              [NEW]
        habit_plan_bloc_test.dart               [NEW]
      presentation/
        habit_plan_card_widget_test.dart         [NEW]
        habit_plan_page_test.dart                [NEW]
```

---

## Build Commands Summary

```bash
# Phase 3.1 -- after adding @injectable annotations
dart run build_runner build --delete-conflicting-outputs

# Phase 7 -- after adding .arb string keys
flutter gen-l10n

# Phase 9 -- final verification
flutter analyze --no-fatal-infos
flutter test
```

---

## Edge Cases -- Implementation Notes

| Edge Case | Where to Handle |
|---|---|
| Vague free-text goal ("get healthier") | AI handles it (system prompt instructs to propose a concrete starter habit) |
| Difficulty conflicts with availability | AI handles it (system prompt instructs to moderate and explain in rationale) |
| User skips all cards | `HabitPlanLoaded.allResolved` + no accepted -> UI shows follow-up prompt |
| Onboarding was entirely skipped | `OnboardingProfile.defaults` used (goalCategory: consistency, difficulty: easy) -> AI generates one low-effort habit |
| Re-onboarding (same account) | `AcceptHabitPlan.call()` checks `findHabitByName` before creating -> returns existing habit |
| AI returns > 3 cards | `_parseProposals` caps at 3 with `sublist(0, 3)` |
| AI returns invalid JSON | `generatePlans` returns `AiFailure` -> Bloc emits `HabitPlanError` |
| Firestore write fails on Accept | `_onAccepted` keeps `HabitPlanLoaded` state -> UI can show SnackBar error |
| Free-text adjust | `HabitPlanFreeTextAdjustRequested` triggers full AI re-generation for that one card |
| Client-side adjust (dropdown) | `HabitPlanAdjusted` updates proposal fields directly, no AI call |
