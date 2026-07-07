# Feature 2.1 — View / edit / delete habits list

Type: `Core` · Priority: `P0` · Backend: Firebase (Firestore only, no AI in this feature)

## Overview
The reliability anchor of the app: a plain Flutter screen reading directly from Firestore, with zero GenUI involvement. This is deliberate — whatever happens with the AI conversation elsewhere, the user always has a dependable list of their habits that renders the same way every time.

## User stories
- As a user, I want to see all my active habits at a glance, with my current streak on each.
- As a user, I want to edit a habit's cadence, time, or difficulty without starting a conversation.
- As a user, I want to delete a habit I no longer want to track.
- As a user, I want a quick way to mark today's habit done from this screen, not just from chat.

## Acceptance criteria
1. Home screen queries `users/{uid}/habits` where `active == true` and `deleted != true`, ordered by `created_at`.
2. Each row shows: habit name, cadence summary (e.g. "Mon / Wed / Fri"), current streak count (from `users/{uid}/streaks/{habitId}`, feature 4.1), and a "mark done today" tap target (wires into feature 3.2).
3. Tapping a row opens an edit screen with cadence, target time, and difficulty as editable fields; Save writes directly to Firestore — no AI call, no round trip through the coach.
4. Delete requires a confirmation dialog ("Delete habit? You can't undo this from the app.").
5. Delete is a **soft delete**: sets `deleted: true` and `deleted_at`, and hides the habit from every view immediately. The document itself is purged by a scheduled Cloud Function after a 30-day grace period (covers accidental deletes and lines up with the data-retention behavior needed for feature 1.4).
6. Delete is distinct from Pause/Archive (feature 2.4, P1): delete hides a habit entirely and is meant to be permanent from the user's point of view; pause keeps it visible in a separate "Paused" section and stops cadence tracking without hiding history.
7. Empty state only appears if a user somehow has zero active habits (shouldn't happen post-onboarding since 1.3 guarantees at least one) — shows a prompt to talk to the coach about starting one.
8. Firestore read failure shows a retry state, not a blank screen.

## UI states
- **Loading** — skeleton rows while the initial Firestore snapshot resolves.
- **Populated** — list of habit rows as above.
- **Empty** — "You don't have any habits yet — want to talk to your coach about starting one?" with a CTA into the chat.
- **Error** — "Couldn't load your habits" + retry button.

## Data model additions
Extends the `habits/{habitId}` shape from feature 1.3:
```json
{
  "...": "existing fields from 1.3",
  "deleted": false,
  "deleted_at": "timestamp | null"
}
```

## Technical implementation
- `StreamBuilder` (or your state-management equivalent — Riverpod/Bloc) on a Firestore query: `users/{uid}/habits` where `active == true`, filtered client-side or via a compound query for `deleted != true`.
- Streak counts are read from a second `StreamBuilder` on `users/{uid}/streaks/{habitId}`, one per visible habit — keep these as lightweight listeners, not repeated one-off reads, so the streak updates live if a check-in happens while this screen is open.
- Edit screen writes are plain `.update()` calls on the habit document — synchronous from the user's point of view, no loading spinner beyond normal network latency.
- Firestore security rules (established in feature 1.1) already restrict all of this to `users/{their own uid}` — no additional rule changes needed here.

## Edge cases
- Same habit edited from two devices near-simultaneously → last-write-wins is acceptable for MVP; no conflict resolution needed yet.
- User deletes a habit while an open coach conversation references it → the next agent turn should treat that habit as gone (the `DataModel`/context passed to the model should reflect current Firestore state, not a stale copy).
- User has many habits (10+) → paginate or lazy-load if this becomes a real scenario post-launch; not a P0 concern for MVP habit counts.

## Out of scope (this feature)
- Reminder/notification settings per habit (feature 2.3)
- Pause/archive as a reversible state (feature 2.4)
- The actual "mark done" logging logic (feature 3.2) — this screen only exposes the tap target

## Dependencies
- Requires feature 1.3 (habits must exist to list).
- Displays data from feature 4.1 (streak tracking) — streak doc should be initialized at 0 when a habit is created in 1.3.
- Wires into feature 3.2 (manual done-logging) and feature 2.3 (cadence/reminder settings) from this same screen.
