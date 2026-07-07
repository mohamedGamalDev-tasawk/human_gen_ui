# Feature 1.3 — Initial habit plan generation

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
Turns the onboarding profile (feature 1.2) into 1–3 concrete `habit_plan_card` proposals the user can accept, adjust, or skip. This is the first moment the user sees the coach actually "do" something with what they said, so the rationale text on each card matters — it should visibly reference what the user typed, not read like a generic template.

## User stories
- As a new user, I want my stated goal turned into a concrete, doable habit, not a vague suggestion.
- As a new user, I want to see why this specific habit was suggested.
- As a new user, I want to adjust the cadence or difficulty before accepting.
- As a new user, I want to accept more than one small habit at once without feeling overwhelmed by a long list.

## Acceptance criteria
1. Triggered automatically once `onboarding_status` is set to `completed` (end of feature 1.2).
2. Agent proposes 1–3 `habit_plan_card` widgets — never more than 3 in the first pass.
3. Each card's `rationale` field references the user's actual stated goal or constraint (e.g. "Since you said mornings work best and you're starting easy...").
4. Card fields map directly from the onboarding profile: `goal_category` + `difficulty_preference` → `difficulty`; `available_days` → `cadence`/`custom_days`.
5. Each card has independent Accept / Adjust / Skip actions.
6. **Accept** → creates a new document in `users/{uid}/habits/{habitId}` with `active: true`.
7. **Adjust** → opens the same card as an editable form (cadence, difficulty, target time). Simple field edits are handled client-side by the `SurfaceController` and don't require a new model round-trip; only a free-text change request ("make it every day instead") re-invokes the agent.
8. **Skip** → discards that card without creating a habit. If the user skips every card, the agent asks one quick follow-up ("what would work better?") instead of leaving them with nothing.
9. If onboarding was entirely skipped, still generate one low-effort default habit (`goal_category: consistency`, `difficulty: easy`).
10. Once at least one habit is accepted, navigate to Home showing the new habit(s).

## UI flow
```
onboarding_status = completed
  → Agent generates 1-3 habit_plan_card widgets in one Surface
  → For each card, independently:
       Accept  → write to Firestore → card shows a brief confirmed state
       Adjust  → inline editable form → Save → card updates, no AI call needed
                                       → free-text edit → agent regenerates that one card
       Skip    → card removed from the surface
  → If 0 accepted after all cards resolved → agent asks a follow-up question
  → If ≥1 accepted → "Continue to your plan" → Home
```

## Data model
`users/{uid}/habits/{habitId}`:
```json
{
  "id": "habitId",
  "name": "string",
  "cadence": "daily | weekdays | weekly | custom",
  "custom_days": ["tue", "thu"],
  "target_time": "string | null",
  "difficulty": "easy | medium | hard",
  "rationale": "string",
  "source": "onboarding | coach_adjustment | manual",
  "active": true,
  "created_at": "timestamp"
}
```

## Technical implementation
- System-prompt addition for this phase:
```
You are generating an initial habit plan from the user's onboarding profile:
{onboarding_profile_json}. Propose 1 to 3 habit_plan_card widgets, never more.
Map goal_category and difficulty_preference into each card's difficulty field,
and available_days into cadence or custom_days. Every rationale must reference
something the user actually said or chose — never a generic template sentence.
If the profile has skipped fields, choose a sensible default and don't
call attention to it in the rationale.
```
- **Write path matters here:** when a card is Accepted, the app code (not the model) performs the Firestore write. The `SurfaceController` surfaces an "accept" event on its `DataModel`; a listener in your app layer turns that into a typed Firestore write. Never let the model call a tool that writes directly to the database — keep that boundary strictly client-side for data integrity.
- Adjust should stay in `genui`'s client-side state (`DataModel`) for simple field changes; only fall back to a full model round-trip when the user's edit is free text the UI can't directly parse.

## Edge cases
- Vague free-text goal ("get healthier") → propose a general starter habit rather than looping with clarifying questions; the rationale can be broader/gentler in that case.
- Stated difficulty conflicts with stated availability (e.g. "hard" + only one available day) → agent should moderate the proposal and say so briefly in the rationale, rather than proposing something unrealistic.
- User re-runs onboarding somehow (e.g. reinstall + same account) → check for an existing active habit with the same name before creating a duplicate; if found, treat as an Adjust rather than a new Accept.

## Out of scope (this feature)
- Ongoing habit editing after the first plan is accepted (feature 2.2)
- Daily check-in logic (feature 3.x)

## Dependencies
- Requires feature 1.2 (onboarding profile) as input.
- Feeds feature 2.1 (habit list view) and reuses the Adjust pattern in feature 2.2.
