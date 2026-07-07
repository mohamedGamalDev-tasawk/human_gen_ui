# Feature 2.3 — Cadence & reminder settings per habit

Type: `Core` · Priority: `P0` · Backend: Firebase (Firestore now, FCM delivery is P1)

## Overview
The settings layer that sits on top of a habit's cadence: what time of day to be reminded, whether reminders are on at all, and (later) how delivery actually happens. This feature ships the UI and data model at P0; actual push notification *delivery* depends on the notification service backend (features 4.5 / 8.4), which is P1. That's an intentional split — the settings should exist and persist correctly before the delivery pipeline is built, so nothing needs to be retrofitted.

## User stories
- As a user, I want to set a specific time of day I'd like to be reminded for each habit.
- As a user, I want to turn reminders off for a specific habit without deleting it.
- As a user, I want to change a habit's cadence (which days) from a simple settings screen, not just through chat.

## Acceptance criteria
1. Accessible from the habit edit screen introduced in feature 2.1.
2. User can set: cadence (daily / weekdays / weekly / custom day selection), a target reminder time, and a reminder on/off toggle — independently per habit.
3. Changing cadence here updates the same `habits/{habitId}` document used everywhere else (features 1.3, 2.1, 2.2) — there's exactly one source of truth for a habit's cadence, never a separate "settings" copy that can drift out of sync.
4. Turning reminders off stops any scheduled notification for that habit without changing `active` status or cadence.
5. If a user sets a reminder time before the notification delivery backend (P1) exists, the setting still saves correctly and takes effect automatically once that backend ships — no data migration should be needed later.
6. Custom cadence lets the user pick specific days of the week (chip-style multi-select, reusing the same interaction pattern as the `choice_chips_selector` GenUI widget, but as a plain Flutter widget here since this screen has no AI involvement).

## UI flow
```
Habit edit screen (from 2.1)
  → "Reminders" section
       Cadence: daily / weekdays / weekly / custom → day picker if custom
       Reminder time: time picker
       Reminder toggle: on/off
  → Save → single Firestore update on the habit document
```

## Data model additions
Extends `habits/{habitId}` (already carries `cadence`, `custom_days`, `target_time` from feature 1.3):
```json
{
  "...": "existing fields",
  "reminder_enabled": true,
  "reminder_time": "07:00"
}
```
No new collection — this is purely additive fields on the existing habit document.

## Technical implementation
- Plain Flutter form: a segmented control or dropdown for cadence, a day-of-week chip picker (shown only when cadence is `custom`), a native time picker for `reminder_time`, and a switch for `reminder_enabled`.
- Single `.update()` call on Save — same document, same security rules as feature 2.1, no new rules needed.
- No GenUI, no model call anywhere in this feature — everything here is deterministic settings storage.
- When the notification backend (4.5 / 8.4) ships, it queries habits where `reminder_enabled == true` and schedules FCM messages against `reminder_time` — this feature just needs to guarantee that data shape is correct and stable now.

## Edge cases
- User sets a custom cadence but selects zero days → block Save with inline validation ("pick at least one day") rather than allowing an invalid state.
- User changes cadence here right after the agent proposed a different cadence via feature 2.2 in the same session → last write to Firestore wins; no special reconciliation needed since both paths write to the same document field.
- Time zone handling: store `reminder_time` as a local time string plus the device's time zone identifier (captured once at habit creation) rather than a UTC timestamp, so reminders fire at the intended local time even if delivery infra is added later in a different region's server.

## Out of scope (this feature)
- Actually sending push notifications (features 4.5 and 8.4, both P1)
- Snooze / reschedule-in-app-notification interactions (P2, post-MVP)

## Dependencies
- Extends the `habits/{habitId}` document from feature 1.3.
- Lives inside the edit screen built in feature 2.1.
- Data shape here is a prerequisite for features 4.5 and 8.4 (notification delivery) — build this first so that work isn't blocked later.
