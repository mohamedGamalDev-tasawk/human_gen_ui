# Feature 2.2 — Propose / adjust a habit mid-conversation

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
The general-purpose version of the `habit_plan_card` flow from feature 1.3 — usable any time after onboarding, from ongoing chat, either to add a brand-new habit or to change an existing one in natural language ("this is too easy, make it harder" / "can we bump running to every day?"). Simple field edits (cadence, time, difficulty with no reasoning behind them) stay in feature 2.1's plain edit screen and never need to touch the model at all — this feature exists specifically for changes expressed as intent rather than as form fields.

## User stories
- As a user, I want to say "add a new habit for stretching" and have the coach propose one, without opening a separate form.
- As a user, I want to say "this is too easy" about an existing habit and have the coach adjust it intelligently, not just ask me to fill in new numbers myself.
- As a user, I want the coach to ask which habit I mean if I'm ambiguous, rather than guessing wrong.
- As a user, I don't want a stray comment in chat to accidentally delete something.

## Acceptance criteria
1. Available any time after onboarding is complete; triggered by natural-language intent, no special menu needed.
2. The agent has the user's current active habit list (name, id, cadence, difficulty) available as context on every turn, so it can reference existing habits by name and target the right one.
3. **New habit request** → generates a `habit_plan_card` with no `existing_habit_id` set → Accept creates a new document, same as feature 1.3.
4. **Adjustment request** → generates a `habit_plan_card` with `existing_habit_id` set to the matching habit → Accept **updates** that document (cadence/difficulty/target_time/rationale) rather than creating a duplicate.
5. If the request is ambiguous (e.g. the user has three habits and says "make it harder" without saying which), the agent asks a one-line clarifying question before generating any card — it never guesses.
6. At most one `habit_plan_card` is generated per turn in this ongoing context (unlike onboarding's 1–3 batch) — mid-conversation changes should feel like one considered suggestion, not a surprise batch.
7. Accept / Adjust / Skip behave identically to feature 1.3.
8. **Deleting a habit is explicitly out of scope for this conversational path.** If the user says something like "delete my running habit" in chat, the agent declines to act and points them to the habit list (feature 2.1) to do it there — this is deliberate friction to prevent an AI misreading from causing accidental data loss.

## UI flow
```
Ongoing coach chat (any time post-onboarding)
  User: "Can we make my stretching habit daily instead of 3x a week?"
  Agent: identifies existing_habit_id from context
       → generates habit_plan_card (existing_habit_id set, updated cadence)
  User: Accept → Firestore update on that habit doc
        Adjust → inline edit, same as 1.3
        Skip   → no change, card dismissed

  User: "I want to start meditating too"
  Agent: generates habit_plan_card (no existing_habit_id — new habit)
  User: Accept → new Firestore document created
```

## Catalog schema update
Extends the `habit_plan_card` schema from feature 1.3 with one additional optional field:
```json
{
  "existing_habit_id": { "type": "string", "description": "set only when adjusting an existing habit; absent means propose a new one" }
}
```

## Technical implementation
- Pass the user's current active habits (id, name, cadence, difficulty) into the model's context on every turn of the ongoing conversation — not just at session start — since Firestore state can change from feature 2.1's edit screen in parallel.
- System-prompt addition for the ongoing coaching mode (extends the base coaching prompt from the earlier spec):
```
When proposing or adjusting a habit mid-conversation:
- If the user is describing a change to a habit they already have, set
  existing_habit_id to that habit's id and generate updated field values —
  never create a duplicate habit for an adjustment.
- If the user's request is ambiguous about which existing habit they mean,
  ask a one-line clarifying question before generating a card.
- Generate at most one habit_plan_card per turn in ongoing conversation.
- Never propose deleting a habit through this widget. If the user asks to
  delete or remove a habit, tell them to do it from their habit list instead.
```
- On Accept: if `existing_habit_id` is present, perform a Firestore `.update()` on that document; if absent, perform the same create logic as feature 1.3. This branch lives in app code, not the model, for the same data-integrity reason established in 1.3.
- Before applying an update, re-check that `existing_habit_id` still points to a live, non-deleted habit (see edge cases) — Firestore state can change between when the card was generated and when the user taps Accept.

## Edge cases
- User references a habit that was deleted (via feature 2.1) in the time between the card being generated and Accept being tapped → re-validate on Accept; if it's gone, show "That habit isn't in your list anymore" instead of silently failing or recreating it.
- User's phrasing matches two habit names loosely (e.g. "running" and "morning routine") → treat as ambiguous per rule 5, ask which one.
- User asks to delete via chat → decline per rule 8, redirect to feature 2.1.

## Out of scope (this feature)
- Deleting habits (feature 2.1 only)
- Pausing/archiving (feature 2.4)
- Simple field-only edits with no reasoning behind them (feature 2.1's edit screen — no AI needed there)

## Dependencies
- Extends the `habit_plan_card` widget introduced in feature 1.3.
- Reads/writes the same `habits` collection as features 1.3 and 2.1.
- Requires the ongoing coaching system prompt (base version from the earlier project spec) as its foundation.
