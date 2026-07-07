# Feature 3.4 — Obstacle → smaller-alternative suggestion

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
The `quick_swap_card` widget — arguably the single feature that makes this app worth building instead of a generic tracker. Triggered when the user reports low energy or an obstacle for a specific habit, it offers a smaller, easier alternative instead of a guilt trip or a blank form. Accepting the alternative still counts as a real completion; declining is a genuine, pressure-free option. Get the tone of the `reason` field right here — it's the moment the "coach" framing either earns trust or feels fake.

## User stories
- As a user, when I say I'm struggling or report low energy, I want an easier alternative offered instead of feeling guilty.
- As a user, I want doing the alternative to still count toward my streak, since I did *something*.
- As a user, I want to decline without being pushed further in the same conversation.

## Acceptance criteria
1. Triggered when either: (a) the mood/energy slider (feature 3.3) submits a low value (≤2 on the 5-point scale) tied to a specific habit, or (b) free-text check-in parsing (feature 3.5) detects the user reporting an obstacle or skip for a specific habit.
2. Card fields: `original_habit`, `alternative_action` (a genuinely smaller/easier version), `duration_minutes`, `reason` — one short, non-judgmental sentence referencing what the user actually said.
3. `habit_id` is included in the widget data so Accept/Decline writes to the correct check-in document.
4. **Accept** → writes today's check-in for that habit as `completed: true`, `source: "coach_widget"`, `note` set to the alternative action taken — this counts toward the streak like any other completion.
5. **Decline** → no check-in is written; today remains not-completed for that habit. The agent does not push further in the same turn — declining is respected, not negotiated with.
6. Only one `quick_swap_card` is generated per obstacle report — never stacked with another widget in the same turn.
7. If the user's message goes beyond an ordinary obstacle (injury, a health concern, or anything touching the safety boundary), this widget is **not** rendered that turn — defer entirely to the safety-boundary response (features 5.1/5.2) instead.
8. Before generating this card, the agent checks whether today's check-in for that habit already exists (via context) — if it's already completed, no swap is offered.
9. Card renders read-only in history after Accept/Decline, per the convention from feature 3.1.

## UI flow
```
User: "I'm wiped, don't think I can run today"
Agent: checks today's check-in for this habit → not yet completed
     → generates quick_swap_card
          original_habit: "Evening run"
          alternative_action: "5-minute walk around the block"
          duration_minutes: 5
          reason: "Since you're wiped, something small still keeps the streak alive."
User: Accept → check-in written (completed, source: coach_widget, note set)
      Decline → nothing written, conversation moves on naturally
```

## Catalog schema (extends the original spec)
```json
{
  "type": "object",
  "properties": {
    "original_habit": { "type": "string" },
    "alternative_action": { "type": "string" },
    "duration_minutes": { "type": "integer" },
    "reason": { "type": "string" },
    "habit_id": { "type": "string" }
  },
  "required": ["original_habit", "alternative_action", "duration_minutes", "reason", "habit_id"]
}
```

## Technical implementation
- System-prompt addition:
```
When the user reports low energy (slider value 2 or below) or describes an
obstacle for a specific habit, and that habit isn't already completed today,
offer quick_swap_card with a genuinely smaller alternative — not a token
gesture, but something realistically doable given what they described.
Keep the reason field to one sentence, warm and non-judgmental. Never offer
this widget if the message touches the safety boundary — defer to that
response instead. Never generate more than one quick_swap_card per turn.
```
- Accept writes to the same `checkins/{habitId}_{date}` document defined in feature 3.2 — this is not a new collection, just a specific `source` value and populated `note` field on the existing schema.
- Decline requires no write at all — the absence of a check-in document for today already correctly represents "not completed," which feature 4.1's streak logic already accounts for.

## Edge cases
- User accepts the swap, then later also manually taps "done" (feature 3.2) for the same habit the same day → the check-in already exists as completed; the tap simply reflects the already-done state, no duplicate or double-count.
- User accepts swaps for the same habit several days running → worth the agent proactively suggesting a permanent difficulty adjustment via feature 2.2 in a later turn (e.g. after 3 consecutive swaps) — this is a natural handoff to flag in the system prompt as a future refinement, not a hard MVP requirement for this feature.
- User declines repeatedly → no special handling needed; the day is simply recorded as not completed, same as any other missed day.

## Out of scope (this feature)
- Proactively suggesting a permanent habit adjustment after repeated swaps (future refinement, hooks into feature 2.2)
- Editing a note after the fact (no UI for this in MVP)

## Dependencies
- Triggered by outputs of feature 3.3 (low energy value) and feature 3.5 (free-text obstacle detection).
- Writes into the `checkins` schema owned by feature 3.2.
- Renders inside the persistent chat surface from feature 3.1.
- Must defer to the safety boundary (features 5.1/5.2) rather than firing alongside it.
