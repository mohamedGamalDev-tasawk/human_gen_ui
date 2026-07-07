# Feature 3.2 — Manual one-tap "done" logging

Type: `Core` · Priority: `P0` · Backend: Firebase (Firestore only, no AI in this feature)

## Overview
The fast path for users who don't want to chat every day — a single tap on the habit list (feature 2.1) logs today's completion and updates the streak. This has to be fully deterministic and race-safe: it's the highest-frequency write in the whole app, so a sloppy implementation here shows up immediately as wrong streak counts, which is one of the fastest ways to lose user trust in a habit app.

## User stories
- As a user, I want to tap "done" on a habit without opening chat.
- As a user, I want to undo an accidental tap the same day.
- As a user, I want to see my streak update immediately, not after a delay.
- As a user, if I already logged today via chat, I don't want the tap control to let me double-count it.

## Acceptance criteria
1. Tapping "done" on a habit row creates today's check-in for that habit, if one doesn't already exist.
2. Tapping "done" again the same day **undoes** it — this is the only supported edit path for today's entry from this control; past days aren't editable here.
3. The check-in write and the streak update happen in a single atomic transaction — never two separate writes that could partially fail or race against a double-tap.
4. This feature has zero AI involvement — no GenUI, no model call, pure deterministic Firestore logic.
5. If today's check-in already exists from a different source (e.g. mentioned in chat via feature 3.5, or logged via the mood slider in feature 3.3), the tap control reflects that completed state rather than allowing a duplicate — one check-in per habit per day, full stop, regardless of source.
6. UI updates optimistically on tap (checkmark + streak count change immediately), with rollback if the transaction fails.
7. Logging done on a day outside the habit's scheduled cadence (e.g. cadence is Mon/Wed/Fri, user taps on Tuesday) is allowed and recorded as a bonus completion — streak math (feature 4.1) decides how that affects the count, this feature only needs to record it correctly.
8. Rapid double-tapping never produces duplicate check-ins or a double-incremented streak.

## UI flow
```
Habit list row → tap circle icon
  → optimistic UI: checkmark fills in, streak number updates instantly
  → Firestore transaction:
       read: does today's check-in doc exist? read current streak doc
       if not exists → create check-in (completed: true) + increment streak
       if exists (completed: true) → delete check-in + decrement streak (undo)
  → on success: optimistic state confirmed
  → on failure: revert UI to prior state, show a small inline error
```

## Data model
`users/{uid}/checkins/{habitId}_{YYYY-MM-DD}` — **deterministic document ID is the core mechanism** that guarantees idempotency: there can only ever be one check-in per habit per calendar date, which makes double-tap and multi-source duplication structurally impossible rather than something handled by extra guard logic.
```json
{
  "habit_id": "habitId",
  "date": "YYYY-MM-DD",
  "completed": true,
  "source": "manual_tap | chat | coach_widget",
  "energy_level": "integer | null",
  "note": "string | null",
  "created_at": "timestamp",
  "updated_at": "timestamp"
}
```
`users/{uid}/streaks/{habitId}` (already introduced earlier, referenced by feature 2.1's list display):
```json
{
  "current_count": "integer",
  "longest_count": "integer",
  "last_completed_date": "YYYY-MM-DD | null"
}
```

## Technical implementation
- Use a Firestore `runTransaction`: inside it, read the check-in doc at the deterministic ID and the streak doc, decide create-vs-undo based on whether the check-in exists, then write both documents in the same transaction. This is what makes rapid double-taps safe — the second tap's transaction reads the first tap's committed state before deciding what to do, rather than both operating on stale data.
- "Today" must be computed from the **habit's stored time zone** (captured at creation in feature 2.3), not server UTC or an assumed device zone — otherwise a user near midnight can see incorrect completed/not-completed state.
- Optimistic UI: update local state immediately on tap, run the transaction in the background, roll back the specific row's visual state on failure (don't force a full-screen reload).
- Streak increment/decrement math itself (how cadence and bonus days factor in) is owned by feature 4.1 — this feature calls into that same shared logic rather than duplicating it, since both are really one atomic operation split across two spec docs for clarity.

## Edge cases
- Double-tap in rapid succession → second transaction reads the first's already-committed state and correctly toggles back off, rather than creating a duplicate or double-decrementing.
- Undo after a streak-celebration widget (feature 4.2) already fired in chat for a milestone just reached → the chat message isn't retracted; this is an acceptable, documented MVP limitation, not a bug to chase down.
- User completes a habit via chat (source: `chat`) then opens the habit list — the tap control must read as already-done for today, not show an empty circle inviting a duplicate tap.

## Out of scope (this feature)
- Streak calculation rules for cadence/bonus days (feature 4.1 owns the math; this feature owns the write path)
- Editing or backfilling past days (not in MVP — only "today" is editable from this control)

## Dependencies
- Requires feature 2.1 (habit list) for the tap target's home.
- Tightly coupled to feature 4.1 (streak tracking) — recommend implementing these two together rather than sequentially, since they share the same transaction.
- `source` field distinguishes this path from feature 3.5 (free-text check-in parsing) and feature 3.3 (mood slider) writing to the same `checkins` collection.
