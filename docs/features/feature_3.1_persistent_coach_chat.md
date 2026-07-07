# Feature 3.1 — Persistent coach chat interface

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
The shell every other GenUI feature plugs into. This is the always-available "Coach" screen: a persistent conversation that survives app restarts and device switches, renders both plain text and Catalog widgets (`habit_plan_card`, and later `mood_energy_slider`, `quick_swap_card`, `streak_celebration`, `weekly_reflection_chart`), and keeps a scrollable, paginated history. Features 2.2 and 3.2–3.5 all render *inside* this surface rather than being separate screens — get this one right and the rest slot in cleanly.

## User stories
- As a user, I want a persistent chat with my coach I can return to anytime, with history intact.
- As a user, I want to scroll back and see cards I responded to before, even though they're no longer tappable.
- As a user, I want the chat to load quickly and not lose my place when I reopen the app.
- As a user, I want to just start typing about my day — no menu, no mode-switching.

## Acceptance criteria
1. A persistent "Coach" tab/screen, accessible from main navigation at all times post-onboarding.
2. Conversation history — both plain messages and widget turns — persists across app restarts and across devices on the same account.
3. Widget cards that already have an outcome (accepted / skipped / updated) render in history as **read-only** — buttons are hidden or disabled, so a user can never re-trigger a stale action by scrolling back and tapping an old card.
4. Sending a message shows a typing/loading indicator while awaiting the model's response.
5. The user's current active-habit list (from Firestore) is refreshed and passed as context at the start of every new turn, not cached from session start — required for feature 2.2 to correctly target `existing_habit_id`.
6. If the AI service call fails (network error, malformed response), show an inline retry affordance in the chat rather than a blank screen or crash — this is the client-facing half of the fallback requirement in feature 5.3.
7. Conversation is strictly scoped to `users/{uid}` — never shared or readable across accounts.
8. History supports pagination — older messages load on scroll-to-top rather than the entire conversation loading at once.

## UI flow
```
Open Coach tab
  → hydrate last ~30 messages from Firestore, render top-to-bottom
  → user scrolls up → load next 30 (pagination)
  → user types / responds to a widget action
       → append user turn locally + to Firestore
       → show typing indicator
       → ContentGenerator call (with refreshed habit context)
       → append agent turn (text or widget) locally + to Firestore
       → on failure → inline "Something went wrong — retry" row
```

## Data model
`users/{uid}/conversation/{messageId}`:
```json
{
  "id": "messageId",
  "role": "user | agent",
  "type": "text | widget",
  "text": "string | null",
  "widget_type": "habit_plan_card | mood_energy_slider | ... | null",
  "widget_data": "object | null",
  "widget_outcome": "accepted | skipped | updated | pending | null",
  "created_at": "timestamp"
}
```
Every turn — plain text or a rendered Catalog widget — is stored as one message document, so the full screen state can be reconstructed from Firestore alone at any time.

## Technical implementation
- Build a persistence adapter that bridges `genui`'s `Conversation`/`DataModel` state to this Firestore subcollection: on app open, hydrate the `Conversation` from the most recent stored messages before accepting new input; on every new turn, write to Firestore in parallel with updating the live `genui` state.
- **Read-only historical widgets:** when reconstructing an older message with `type: widget`, pass a `readOnly` flag (or check `widget_outcome != pending`) into that Catalog widget's builder so it renders without interactive controls — this needs to be a convention every Catalog widget builder respects, not just this feature's concern.
- **Context refresh:** before each `ContentGenerator` call, re-fetch the current active habits (feature 2.1's collection) and include them in the request context — don't rely on whatever was passed at conversation start.
- **Pagination:** query `conversation` ordered by `created_at` descending, `limit(30)`, with a "load more" trigger on scroll reaching the top.
- **Failure handling:** wrap the `ContentGenerator` call in a try/catch; on failure, store nothing as an agent turn, show a retry row bound to re-running the same request. This is the concrete implementation of feature 5.3's fallback requirement.

## Edge cases
- Very long history (months of daily check-ins) → pagination above is required, not optional, from day one — don't defer this to a later "performance pass."
- Two devices open simultaneously on the same account → real-time Firestore listener naturally reconciles ordering by `created_at`; no custom conflict resolution needed for MVP.
- A stored widget's `widget_type` no longer matches the current Catalog (schema evolved after an app update) → render a plain-text fallback summary of `widget_data` instead of crashing the history view.

## Out of scope (this feature)
- The specific widgets that render inside this surface (features 2.2, 3.3, 3.4, 4.2, 4.4)
- Manual one-tap logging outside the chat (feature 3.2, on the habit list screen instead)

## Dependencies
- Requires feature 1.1 (auth) for `uid` scoping.
- Requires feature 2.1's habit collection for context refresh.
- Is the required foundation for every other GenUI feature from this point forward (2.2, 3.3, 3.4, 3.5, 4.2, 4.4).
- Implements the client-side half of feature 5.3 (fallback on malformed/failed AI responses).
