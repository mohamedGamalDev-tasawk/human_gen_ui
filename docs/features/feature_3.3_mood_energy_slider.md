# Feature 3.3 — Mood / energy check-in slider

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
The `mood_energy_slider` widget (introduced in the original catalog spec) rendered live inside the persistent coach chat (feature 3.1). Used when the agent wants a fast numeric read rather than parsing it out of free text — at the start of a daily check-in, or when the user mentions a feeling without a number ("feeling wiped today"). The submitted value can attach either to a specific habit's check-in or to a general daily mood record, depending on conversational context — getting that routing right is the main implementation detail here.

## User stories
- As a user, I want a quick way to report energy/mood without typing a sentence.
- As a user, I want the coach to notice when I mention how I feel and follow up appropriately.
- As a user, I don't want to be asked the same general mood question twice in one day.

## Acceptance criteria
1. Rendered by the agent — never user-initiated from a menu — at the start of a daily check-in, or when the user expresses a feeling without a numeric scale.
2. Default 5-point scale; `min_label`/`max_label` adapt to context (e.g. "Drained" / "Energized" for a general check-in, "Too tired" / "Ready to go" when tied to a specific habit).
3. **If tied to a specific habit** (the agent generated it while discussing that habit), the value writes to that habit's existing check-in document: `checkins/{habitId}_{date}.energy_level` (the field already reserved for this in feature 3.2's schema).
4. **If general** (not tied to any one habit — e.g. an opening "how are you today" at the start of a session), the value writes to a separate `users/{uid}/daily_checkins/{date}` document instead.
5. The agent does not ask the general daily mood question more than once per calendar day — it checks for an existing `daily_checkins/{date}` document first and skips or references the existing value instead of re-asking.
6. Only one slider is rendered per turn.
7. After submission, the widget renders read-only in history, per the convention established in feature 3.1.
8. Submitting a value is a client-side `DataModel` update, not a reason on its own to trigger a new model call — the agent's next conversational reaction (which may reference the value, e.g. triggering feature 3.4) happens as its own subsequent turn.

## UI flow
```
Agent opens a check-in ("How's your energy today?")
  → mood_energy_slider rendered, scale 1-5
  → user drags to a value, releases
  → value submitted to DataModel
       → habit_id present → write to checkins/{habitId}_{date}.energy_level
       → habit_id absent  → write to daily_checkins/{date}
  → slider becomes read-only, shows the chosen value
  → agent's next turn may react to a low value (→ feature 3.4) or acknowledge a high one
```

## Catalog schema (extends the original spec)
```json
{
  "type": "object",
  "properties": {
    "prompt_text": { "type": "string" },
    "min_label": { "type": "string" },
    "max_label": { "type": "string" },
    "scale": { "type": "integer", "enum": [5] },
    "habit_id": { "type": "string", "description": "set when this check-in is about a specific habit; absent for a general daily mood check" }
  },
  "required": ["prompt_text", "min_label", "max_label", "scale"]
}
```

## Technical implementation
- Builder logic branches purely on the presence of `habit_id` in `widget_data` — no ambiguity or inference needed client-side, since the agent decides and sets this field at generation time.
- Before the agent generates a *general* mood slider, its context needs to include whether `daily_checkins/{today}` already exists, so the system prompt can instruct it to skip re-asking. Pass a simple boolean flag (`daily_mood_logged_today`) into the model's context alongside the active habits list already established in feature 3.1.
- System-prompt addition:
```
When opening a check-in, use mood_energy_slider. If the check-in concerns a
specific habit currently under discussion, set habit_id to that habit's id.
If it's a general "how are you today" check and daily_mood_logged_today is
already true, skip the slider and don't ask again — reference the existing
value if relevant instead.
```

## Edge cases
- User answers with free text instead of dragging the slider ("pretty tired honestly") → the agent should parse that into an equivalent value conversationally rather than insisting on the widget interaction — same "free text always allowed" principle used in onboarding (feature 1.2).
- Habit gets deleted (feature 2.1) between the slider being generated and submitted → same re-validation pattern as feature 2.2: if `habit_id` no longer resolves to a live habit, fall back to writing the value into `daily_checkins/{date}` instead of failing silently.

## Out of scope (this feature)
- The reactive suggestion shown after a low value is submitted (feature 3.4 owns that decision and widget)
- Historical mood trend visualization (feature 4.4, weekly reflection)

## Dependencies
- Renders inside the persistent chat surface from feature 3.1.
- Extends the `checkins` schema from feature 3.2 and introduces the new `daily_checkins` collection.
- Its output is the primary input feature 3.4 reacts to.
