# Skill Usage Guidelines

> **Purpose:** This document is read by the AI agent at the start of every feature
> implementation plan. It maps all 22 installed project skills to the exact
> implementation step where each must or should be invoked, preventing skills from
> being silently skipped.
>
> **How to use:** Every feature implementation plan must include a **"Skills to Apply"**
> section that references this file and lists the relevant skills per step.

---

## Quick Reference — All 22 Skills

| Skill | Group | Invoke When |
|---|---|---|
| `dart-run-static-analysis` | A — Always | After writing any Dart file |
| `dart-use-pattern-matching` | A — Always | On any `switch` over sealed classes |
| `dart-add-unit-test` | A — Always | For every domain use case |
| `dart-generate-test-mocks` | A — Always | For every Bloc test that mocks a repo |
| `flutter-add-widget-test` | A — Always | For every page and key widget |
| `flutter-ui-ux` | B — Feature step | Presentation layer design detail |
| `flutter-build-responsive-layout` | B — Feature step | Any screen on phone + tablet |
| `flutter-implement-json-serialization` | B — Feature step | Data layer model fromJson/toJson |
| `flutter-setup-declarative-routing` | B — Feature step | Adding/modifying any route |
| `flutter-setup-localization` | B — Feature step | When Arabic/English string extraction begins |
| `flutter-apply-architecture-best-practices` | B — Feature step | Architecture layer review |
| `dart-fix-runtime-errors` | C — Reactive | Runtime crash / visible stack trace |
| `dart-resolve-package-conflicts` | C — Reactive | `flutter pub get` fails |
| `flutter-fix-layout-issues` | C — Reactive | Overflow or unbounded constraint errors |
| `flutter-add-widget-preview` | C — Reactive | Verifying a new widget visually |
| `flutter-add-integration-test` | C — Reactive | Automating a full user flow |
| `dart-migrate-to-checks-package` | C — Reactive | Migrating `expect()`/`matcher` assertions |
| `dart-collect-coverage` | C — Reactive | Generating an LCOV coverage report |
| `dart-build-cli-app` | D — N/A | Not applicable — Flutter app, not CLI |
| `dart-setup-ffi-assets` | D — N/A | Not applicable — no C/C++ native code |
| `dart-use-ffigen` | D — N/A | Not applicable — no FFI bindings |
| `flutter-use-http-package` | D — N/A | Not applicable — uses Firestore + Dio |

---

## Group A — Always Apply (Every Feature)

These skills are **mandatory on every feature**, invoked at fixed steps in the
standard implementation sequence:
`Domain → Data → Presentation → Tests → Analysis`.

---

### `dart-run-static-analysis`
**When:** After writing or modifying any Dart file — no exceptions.

**Rule:** A feature is not considered complete until `flutter analyze` returns
`No issues found.` Run it as the very last step before closing the plan.

**In the plan, write:**
```
- [ ] dart-run-static-analysis — run `flutter analyze` after each layer; fix all issues before proceeding.
```

---

### `dart-use-pattern-matching`
**When:** Writing `switch` statements over sealed classes — especially Bloc
states (`AuthState`, `HabitsState`, etc.) and `Failure` subtypes in repository
implementations.

**Rule:** Prefer exhaustive `switch` expressions over `if-else` chains on
sealed types. The skill enforces this and catches non-exhaustive switches.

**In the plan, write:**
```
- [ ] dart-use-pattern-matching — use exhaustive switch expressions on all sealed
      Failure and State types in Blocs and repository impls.
```

---

### `dart-add-unit-test`
**When:** After implementing every domain use case.

**Rule:** Every use case class gets a corresponding test file in
`test/features/<feature>/usecases/`. Tests mock the repository interface using
`mocktail` and assert the `Either<Failure, T>` result.

**Naming convention:** `<UseCase>` → `test/features/<feature>/usecases/<use_case>_test.dart`

**In the plan, write:**
```
- [ ] dart-add-unit-test — unit test for each use case in test/features/<feature>/usecases/.
```

---

### `dart-generate-test-mocks`
**When:** Writing any Bloc test that depends on a repository or data source.

**Rule:** Use `mocktail` (already in `pubspec.yaml`) to create fakes/mocks of
repository interfaces. Never instantiate a real repository in a Bloc test.

**In the plan, write:**
```
- [ ] dart-generate-test-mocks — create mocktail mocks for <RepositoryName> used
      in <FeatureBloc> tests.
```

---

### `flutter-add-widget-test`
**When:** After implementing any page or non-trivial widget in the Presentation layer.

**Rule:** Every **Page** class gets a widget test. Test file lives at:
`test/features/<feature>/presentation/<page_name>_test.dart`.
Tests use `BlocProvider` overrides with a mocked Bloc to isolate the UI.

**In the plan, write:**
```
- [ ] flutter-add-widget-test — widget test for <PageName> verifying loading,
      success, and error states; and key tap interactions.
```

---

## Group B — Feature-Step-Specific

These skills are invoked at a **particular layer** of the Clean Architecture
implementation. Not every feature triggers all of them — check each condition.

---

### `flutter-ui-ux`
**When:** Planning the Presentation layer of **any feature that creates or
modifies a page or widget**.

**Rule:** Read this skill before writing any page. It drives:
- Component breakdown (which private widget classes to create)
- Animation decisions (entrance, transition, micro-interactions)
- Spacing, typography hierarchy, and `AppThemeExtension` token usage
- Accessibility (semantic labels, focus order)

This is the primary design authority. All UI must follow the Nabda design
language: Cairo font, Egyptian Turquoise primary, Pharaonic Gold for
achievement moments, warm-sand backgrounds.

**In the plan, write:**
```
- [ ] flutter-ui-ux — apply skill when designing <PageName>; document component
      breakdown, animations, and which AppThemeExtension tokens are used.
```

---

### `flutter-build-responsive-layout`
**When:** Any page that must work on both **phone and tablet** form factors.

**Applies to in this project:** Habit list (2.1), onboarding chat (1.2),
habit plan cards (1.3). Auth screens are phone-first but should still be
readable on tablet.

**In the plan, write:**
```
- [ ] flutter-build-responsive-layout — use LayoutBuilder / MediaQuery breakpoints
      on <PageName> (compact < 600 dp → phone layout, expanded ≥ 600 dp → tablet layout).
```

---

### `flutter-implement-json-serialization`
**When:** Implementing any **Data layer model** that maps to/from Firestore
documents or AI JSON responses.

**Rule:** Every model class implements `fromJson(Map<String, dynamic>)` and
`toJson()`. Field names use `snake_case` matching Firestore / AI schemas.
Use `json_serializable` + `build_runner` for non-trivial models.

**In the plan, write:**
```
- [ ] flutter-implement-json-serialization — implement fromJson/toJson on
      <ModelName>; run build_runner if using json_serializable.
```

---

### `flutter-setup-declarative-routing`
**When:** A feature **adds a new route** or **changes the auth redirect logic**
in `app_router.dart`.

**Applies to:**
- Feature 1.1 — adds auth guard + `GoRouterRefreshStream`
- Feature 1.2 — `/onboarding` route becomes active
- Feature 1.3 — `/habit-plan` route becomes active
- Feature 2.1 — `/home` and `/home/habits/:id/edit` become active

**In the plan, write:**
```
- [ ] flutter-setup-declarative-routing — update AppRoutes and app_router.dart
      with new route(s); update redirect logic if auth state changes.
```

---

### `flutter-setup-localization`
**When:** The feature introduces **any user-visible string** that will need
Arabic translation for the Egyptian market.

**Status:** This skill should be set up **once** (recommended during Feature 1.1
or 1.2) and then used as strings are added. Until formally set up, strings are
kept as constants in a `lib/core/constants/app_strings.dart` file so they can
be migrated in one pass later.

**In the plan, write (when setting up):**
```
- [ ] flutter-setup-localization — initialize flutter_localizations + intl;
      create l10n.yaml; add Arabic (ar) and English (en) as supported locales.
```

**In subsequent plans:**
```
- [ ] Add all new user-visible strings to lib/l10n/app_en.arb and app_ar.arb.
```

---

### `flutter-apply-architecture-best-practices`
**When:** A feature's implementation is uncertain about layer boundaries — e.g.,
whether logic belongs in the Bloc or a use case, or whether a data source
is accessing things it shouldn't.

**Rule:** This is a **review skill**, not a build skill. If in doubt about a
layering decision during planning, explicitly note it and apply this skill
before writing code.

**In the plan, write:**
```
- [ ] flutter-apply-architecture-best-practices — review <decision> to confirm
      it respects the Domain → Data → Presentation dependency rule.
```

---

## Group C — Reactive / On-Demand

Invoke these only when a **specific problem arises** during implementation.
They do not appear in the standard plan template — add them to the task list
when the trigger condition is met.

| Skill | Trigger condition |
|---|---|
| `dart-fix-runtime-errors` | A runtime crash appears; stack trace is visible in the console or DevTools |
| `dart-resolve-package-conflicts` | `flutter pub get` exits with a version conflict error |
| `flutter-fix-layout-issues` | A `RenderFlex overflowed` or `unbounded height` error appears |
| `flutter-add-widget-preview` | A new custom widget needs visual confirmation before wiring into a page |
| `flutter-add-integration-test` | A full user flow (e.g., sign-in → onboarding → habit list) needs automation |
| `dart-migrate-to-checks-package` | Existing tests use `expect()`/`matcher` and need to be updated to `package:checks` |
| `dart-collect-coverage` | A coverage report is requested before a milestone or code review |

---

## Group D — Not Applicable to This Project

These skills are installed but will not be invoked in any Nabda feature plan.
They are listed here so the agent does not mistakenly try to use them.

| Skill | Reason |
|---|---|
| `dart-build-cli-app` | Nabda is a Flutter mobile + web app; no CLI tooling is in scope |
| `dart-setup-ffi-assets` | No C/C++ native code or native library bundling is required |
| `dart-use-ffigen` | No FFI bindings are needed; all platform integration goes through Flutter plugins |
| `flutter-use-http-package` | Networking uses Firestore (cloud_firestore) and the Gemini SDK directly; `package:http` is not used |

---

## Standard "Skills to Apply" Section Template

Every feature implementation plan must include this section. Copy and fill it in:

```markdown
## Skills to Apply

> Governed by [docs/guidelines/skills_usage.md](../guidelines/skills_usage.md).

### Group A — Always Apply
| Step | Skill | Notes |
|---|---|---|
| All Dart files | `dart-run-static-analysis` | Run `flutter analyze` after each layer |
| Bloc states, Failure types | `dart-use-pattern-matching` | Exhaustive switch expressions |
| Domain — use cases | `dart-add-unit-test` | test/features/<feature>/usecases/ |
| Presentation — Bloc tests | `dart-generate-test-mocks` | Mock <RepositoryName> with mocktail |
| Presentation — pages | `flutter-add-widget-test` | Test loading, success, error, taps |

### Group B — Feature-Specific
| Step | Skill | Notes |
|---|---|---|
| Presentation design | `flutter-ui-ux` | Component breakdown, animations, tokens |
| Presentation layout | `flutter-build-responsive-layout` | If tablet support required |
| Data — models | `flutter-implement-json-serialization` | fromJson/toJson per model |
| Routing | `flutter-setup-declarative-routing` | If new routes or auth guard changes |
| Strings | `flutter-setup-localization` | Add to app_en.arb + app_ar.arb |

### Group C — Reactive (add if triggered)
_None anticipated — add from Group C if a runtime error, conflict, or overflow occurs._
```

---

## Feature ↔ Skill Mapping (All Planned Features)

| Feature | Extra Group B skills triggered |
|---|---|
| 1.1 Sign up / Log in | `flutter-setup-declarative-routing` (auth guard), `flutter-setup-localization` (setup) |
| 1.2 Conversational Onboarding | `flutter-ui-ux` (chat UI, chip animations) |
| 1.3 Habit Plan Generation | `flutter-ui-ux` (habit_plan_card), `flutter-build-responsive-layout` (card layout) |
| 2.1 Habit List | `flutter-build-responsive-layout` (list + edit screen) |
| 3.x Daily Check-In | `flutter-ui-ux` (mood slider, check-in flow) |
| 4.x Streaks | `flutter-ui-ux` (streak badge glow using `AppColors.streakGlow`) |
