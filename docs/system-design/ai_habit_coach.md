# System Design: Adaptive AI Habit Coach (GenUI-Powered)

## 1. Overview

An AI-powered health/habit coaching app where the core differentiator is a **generative, adaptive UI**: instead of fixed forms and static dashboards, the interface is composed live by an AI agent in response to natural conversation (e.g., "I skipped my run, feeling wiped" → a mood slider + a 10-minute alternative workout card).

The system is deliberately split into a **volatile AI-driven surface** and a **stable, deterministic core**, so the app's reliability, data integrity, and monetization don't depend on experimental technology.

**Reference doc:** `docs/ARCHITECTURE.md` (Flutter Clean Architecture + Bloc + go_router conventions apply to all Core layers in this design.)

---

## 2. Design Goals & Constraints

| Goal | Implication |
|---|---|
| Adaptive UI is the core differentiator | GenUI must be prominent in coaching/check-in flows |
| GenUI is alpha-stage / unstable | Isolate it — never let it own critical data or navigation |
| Fast MVP iteration | Favor Gemini API direct calls initially, defer Firebase AI Logic hardening |
| Data must survive AI failures | Firestore is source of truth, independent of AI output |
| Must demo a clear "wow" moment | Architecture must make the adaptive check-in flow reliable enough to demo live |

---

## 3. High-Level Architecture

```
┌───────────────────────────────────────────────────────────────┐
│                          Flutter App                          │
│                                                                 │
│  ┌───────────────────────┐        ┌───────────────────────┐   │
│  │   GenUI Surface        │        │   Core Screens        │   │
│  │  (adaptive, AI-driven) │        │ (static, deterministic)│   │
│  │                        │        │                        │   │
│  │ - Onboarding coach     │        │ - Habit list           │   │
│  │ - Daily check-in       │        │ - History / calendar   │   │
│  │ - Adaptive suggestions │        │ - Settings             │   │
│  │                        │        │ - Paywall / billing    │   │
│  └──────────┬─────────────┘        └───────────┬────────────┘   │
│             │                                   │                │
│             │ Widget Catalog (contract)         │ Bloc/Cubit     │
│             ▼                                   ▼                │
│  ┌──────────────────────┐          ┌─────────────────────────┐ │
│  │  Catalog Renderer     │          │  Domain Layer (Clean    │ │
│  │  (maps AI JSON →      │          │  Architecture: use      │ │
│  │   Flutter widgets)    │          │  cases, entities, repos)│ │
│  └──────────┬────────────┘          └────────────┬─────────────┘ │
│             │                                     │                │
└─────────────┼─────────────────────────────────────┼────────────────┘
              │                                      │
              ▼                                      ▼
    ┌───────────────────┐                 ┌─────────────────────┐
    │   AI Service       │                 │     Firestore        │
    │ Gemini API /        │◄───reads/──────┤ habits, check-ins,   │
    │ Firebase AI Logic   │    writes via   │ streaks, user profile│
    │                     │    use cases    │                      │
    └───────────────────┘                 └─────────────────────┘
```

**Key rule:** The GenUI Surface never talks to Firestore directly. It emits structured intents/events that flow through the same Bloc + Use Case pipeline as Core screens. This keeps the AI layer swappable and the data layer trustworthy.

---

## 4. Component Breakdown

### 4.1 GenUI Surface
- Renders conversational, AI-composed UI for: onboarding goal-setting, daily check-ins, adaptive nudges.
- Consumes a **Widget Catalog** (a fixed, versioned set of Flutter components the AI is allowed to select from).
- Never has direct write access to persistent data — all actions surface as domain events (e.g., `CheckInSubmitted`, `WorkoutSwapRequested`) handled by existing Blocs.
- On malformed/unrecognized AI output → falls back to plain text response or a generic "Got it, logged." confirmation. The app must never crash or blank-screen from a bad AI response.

### 4.2 Core Screens
- Standard Flutter + Bloc + go_router screens: Habit List, History/Calendar, Settings, Paywall.
- Zero AI in the render path — fully deterministic, fully testable.
- Owns all critical user journeys: sign-up, subscription/paywall, data export, account deletion.

### 4.3 Catalog Renderer
- A translation layer: takes structured JSON from the AI service and maps it to real Flutter widgets from the Catalog.
- Validates AI output against a schema **before** rendering (reject/fallback on schema mismatch).
- This is the seam where GenUI's instability is contained — treat all AI output as untrusted input.

### 4.4 AI Service
- **Phase 1 (MVP):** Direct Gemini API calls for speed of iteration.
- **Phase 2 (hardening):** Migrate to Firebase AI Logic to offload API key management, rate limiting, and auth.
- Owns the **system prompt** — this is a first-class artifact (see §7), not a throwaway string.

### 4.5 Firestore
- Source of truth for: user profile, habits, daily check-ins, streaks, subscription status.
- Structured independently of whatever the AI decides to render — the AI describes *UI*, Firestore stores *facts*.

---

## 5. Data Flow — Adaptive Daily Check-In (Core Differentiator)

```
User: "I skipped my run, feeling wiped"
   │
   ▼
GenUI Surface captures free-text input
   │
   ▼
AI Service (system prompt + Catalog schema + user context from Firestore)
   │
   ▼
AI returns structured JSON:
   { widget: "mood_slider", context: "energy_check" }
   { widget: "alt_workout_card", duration_min: 10, intensity: "low" }
   │
   ▼
Catalog Renderer validates JSON against Catalog schema
   ├── valid   → renders MoodSliderWidget + AltWorkoutCardWidget
   └── invalid → fallback: plain text "How are you feeling today?"
   │
   ▼
User interacts (submits mood, accepts/declines alt workout)
   │
   ▼
Domain event (e.g., CheckInSubmitted) → existing Bloc → Use Case
   │
   ▼
Repository → Firestore (habit/check-in record updated)
   │
   ▼
Core Screens (History, Streaks) reflect the update — no AI involved here
```

This flow ensures: **the AI can fail loudly and safely without corrupting or blocking the user's actual data.**

---

## 6. Widget Catalog Design

The Catalog is the contract between the AI and the UI. It must be small, well-documented, and versioned.

### 6.1 Initial Catalog (4–5 widgets for MVP)

| Widget | Purpose | Key Params |
|---|---|---|
| `mood_slider` | Capture energy/mood on a 1–5 scale | `context`, `label` |
| `alt_workout_card` | Suggest a lower-effort workout swap | `duration_min`, `intensity`, `title` |
| `habit_plan_card` | Present a generated multi-step habit plan | `steps[]`, `frequency` |
| `recipe_carousel` | Suggest recipes from available ingredients | `ingredients[]`, `recipes[]` |
| `streak_celebration` | Celebrate a milestone | `streak_count`, `message` |

### 6.2 Catalog Schema Rules
- Every widget has a strict JSON schema (required/optional fields, types, enums for constrained values like `intensity`).
- The AI is given the **exact schema**, not just descriptions — reduces hallucinated fields.
- Widgets are versioned (`v1`, `v2`) so old system prompts and old app builds don't break when the Catalog evolves.
- Each widget maps to a **pure, stateless Flutter widget** with no direct side effects — it emits an event, it doesn't call Firestore itself.

---

## 7. System Prompt as IP

The system prompt is treated as a versioned, reviewed artifact — not an inline string buried in code.

**Contents:**
1. Full Widget Catalog schema (what widgets exist, exact params).
2. Rules for when to use each widget (e.g., "if user reports fatigue or skipping a planned workout, prefer `alt_workout_card` over generic text").
3. User context injection (recent habits, streaks, stated goals from Firestore) — kept minimal to control token cost and avoid leaking excess personal data into every call.
4. Explicit fallback instruction: "If no widget clearly fits, respond with plain conversational text only."
5. Guardrails: no medical/diagnostic claims, no unsafe workout intensity recommendations without disclaimers.

**Recommendation:** Store as `docs/ai/system_prompt_v1.md`, tracked in version control like code, with a changelog — since prompt changes directly affect product behavior and are hard to debug retroactively otherwise.

---

## 8. Firestore Data Model (Draft)

```
users/{userId}
  ├── profile: { name, goals[], createdAt }
  ├── subscription: { status, plan, renewsAt }
  │
  ├── habits/{habitId}
  │     ├── title, frequency, createdAt, active
  │
  ├── checkins/{checkinId}
  │     ├── date, mood, habitId, completed, aiWidgetUsed (for analytics)
  │
  └── streaks/{habitId}
        ├── currentStreak, longestStreak, lastCheckinDate
```

**Note:** `aiWidgetUsed` is worth logging — it lets you later analyze which widgets the AI actually chooses in practice vs. what you designed for, which feeds back into Catalog/prompt iteration.

---

## 9. Reliability & Fallback Strategy

| Failure Mode | Mitigation |
|---|---|
| AI returns malformed JSON | Catalog Renderer schema validation → fallback to plain text |
| AI hallucinates a non-existent widget | Reject unknown widget types → fallback response |
| AI service timeout/down | Show cached last-known state + retry button; Core screens remain fully usable |
| Firestore write fails after AI interaction | Standard repository error handling (per `docs/ARCHITECTURE.md` Either/Failure pattern) — surface a retry, never silently drop |
| GenUI API breaking change (alpha software risk) | Pin GenUI package version; isolate all GenUI calls behind a single adapter class so upgrades touch one file |

---

## 10. Build Phases (Mapped to Architecture)

| Phase | Duration | System Design Focus |
|---|---|---|
| 1. Setup | Few days | Scaffold Flutter project, wire `genui` + `firebase_ai`/`google_generative_ai` + Firestore; one GenUI "hello world" loop |
| 2. Catalog + Onboarding | 1–2 weeks | Define 4–5 widgets + schemas; build goal-input → generated habit plan flow |
| 3. Adaptive Check-In | 1–2 weeks | Full flow in §5; this is where most engineering time goes |
| 4. Reliability Pass | ~1 week | Move all persistence/critical paths to Core; implement fallback matrix in §9; finalize system prompt v1 |
| 5. Polish + Demo | ~1 week | Real-device testing; ensure the live adaptive check-in is demo-stable |

---

## 11. Recommended Tooling Alignment

Consistent with the existing `docs/ARCHITECTURE.md` conventions:

| Concern | Tool |
|---|---|
| State management (Core screens) | Bloc/Cubit |
| Navigation | go_router |
| Domain logic | Clean Architecture (entities, use cases, repositories) |
| Secure data | flutter_secure_storage (auth tokens only) |
| Persistent app data | Firestore |
| AI layer | Gemini API → Firebase AI Logic (phase 2) |
| DI | get_it + injectable |
| Error handling | Either/Failure pattern (dartz/fpdart) |

**New addition for this project:** a `catalog/` module under `core/` or as its own feature, containing:
```
lib/
├── ai/
│   ├── catalog/
│   │   ├── schema/            # JSON schema defs per widget
│   │   └── widgets/           # Flutter widget implementations
│   ├── genui_adapter.dart     # single seam wrapping GenUI/Gemini calls
│   └── prompt/                # versioned system prompt loader
```

This keeps the AI-specific code isolated and consistent with the feature-first, layered structure already established.

---

## 12. Open Questions to Resolve Before Building

- How much Firestore user context gets injected per AI call (cost vs. personalization tradeoff)?
- Do check-in AI calls need to be streamed for perceived responsiveness, or is a single request/response acceptable for MVP?
- What's the fallback UX if the AI service is down for an extended period — degrade to a static check-in form?
- Should Catalog widget versions be tied to app releases, or can the system prompt reference multiple widget versions simultaneously?
