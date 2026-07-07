# Feature 1.2 — Conversational onboarding

Type: `GenUI` · Priority: `P0` · Backend: Firebase (Firestore + Firebase AI Logic)

## Overview
Replaces a static onboarding form with a short adaptive chat: the agent asks about goals, current habits, availability, and preferred intensity, mixing free text with quick-tap choice widgets so it's fast, not a wall of typing. Ends in a structured onboarding profile that feature 1.3 uses to generate the first habit plan. This is the first real GenUI moment in the app, so it's worth getting the "feel" right — quick, warm, never form-like.

This feature introduces one new catalog widget: `choice_chips_selector` (generic single/multi-select chips), reused later for things like habit adjustment and settings.

## User stories
- As a new user, I want to describe my goal in my own words, so the coach understands context beyond a checkbox.
- As a new user, I want quick-tap options for common answers (goal category, available days) so onboarding is fast.
- As a new user, I want to skip a question I don't want to answer.
- As a new user, I want the coach to never ask about medical conditions or make me feel judged for where I'm starting from.

## Acceptance criteria
1. Onboarding starts automatically right after first successful sign-in — no separate "let's begin" screen.
2. Agent asks, one at a time, in this order: (a) primary goal, (b) current related habits [optional, free text], (c) available days/times, (d) preferred difficulty/intensity.
3. Each question renders as free-text chat, or a `choice_chips_selector` when the answer set is bounded (goal category, days of week, difficulty level).
4. User can type a free-text answer instead of tapping a chip at any point; the agent parses it and proceeds normally.
5. User can skip any question ("skip" button or saying so); agent proceeds with a stated reasonable default.
6. At the end, agent shows a plain-text summary of what it captured and asks for a quick confirmation before handing off to plan generation (1.3).
7. Onboarding never asks about weight, medical history, diagnoses, or medications.
8. If the user says something during onboarding that touches the safety boundary (self-harm, disordered eating, crisis language), the agent pauses data collection and responds per feature 5.2 rather than continuing the script.
9. If the app is closed mid-onboarding, it resumes from the next unanswered question on relaunch rather than restarting.

## UI flow
```
First sign-in → onboarding chat opens automatically
  Agent: "What's the one thing you'd like to build a habit around?"
    → user types free text
  Agent: choice_chips_selector — "Anything you've already tried for this?"
    → optional, skippable
  Agent: choice_chips_selector — "Which days generally work?"
  Agent: choice_chips_selector — "How intense do you want to start — easy, medium, or a real push?"
  Agent: plain text summary → "Here's what I've got: ... does that sound right?"
    → user confirms → hands off to feature 1.3 (plan generation)
    → user corrects something → agent updates the relevant field and re-confirms
```

## New catalog widget: `choice_chips_selector`
```json
{
  "type": "object",
  "properties": {
    "prompt_text": { "type": "string" },
    "options": { "type": "array", "items": { "type": "string" } },
    "multi_select": { "type": "boolean" },
    "skippable": { "type": "boolean" }
  },
  "required": ["prompt_text", "options", "multi_select"]
}
```
**Builder responsibility:** render as a row/wrap of tappable chip buttons; if `multi_select` is true allow toggling multiple, otherwise single-select auto-advances. A visible "Skip" affordance appears whenever `skippable` is true. Selection(s) submit back into the `Conversation` as the user's next turn.

## Data model
`users/{uid}/profile/onboarding` (Firestore document):
```json
{
  "primary_goal": "string",
  "goal_category": "fitness | nutrition | sleep | consistency | other",
  "current_habits": "string | null",
  "available_days": ["mon", "wed", "fri"],
  "difficulty_preference": "easy | medium | hard",
  "onboarding_status": "in_progress | completed",
  "skipped_fields": ["current_habits"],
  "completed_at": "timestamp | null"
}
```
Written incrementally after each answer (not just at the end) so a mid-flow app close can resume correctly.

## Technical implementation
- Use a distinct system-prompt mode for this phase (separate from the ongoing coaching prompt in the earlier spec) — same base persona and safety boundary, but with a strict "ask exactly one question at a time, in the fixed order below" instruction, since onboarding should feel guided, not open-ended.
- Onboarding-phase system prompt addition:
```
You are running the onboarding flow. Ask exactly one question at a time, in this
order: primary goal (free text) → current related habits (choice_chips_selector,
skippable) → available days (choice_chips_selector, multi-select) → difficulty
preference (choice_chips_selector, single-select). After all four, summarize in
plain text and ask for confirmation. Do not ask about weight, medical history,
diagnoses, or medications. If the user's message raises a safety concern, stop
the onboarding sequence and follow the safety boundary instructions instead.
```
- Catalog for this screen only needs two entries active: `choice_chips_selector` and plain text — keep the onboarding surface's catalog minimal so the model has less room to improvise the wrong widget.
- On confirmation, write `onboarding_status: completed` and trigger feature 1.3.

## Edge cases
- User goes off-script mid-onboarding (asks an unrelated question) → agent answers briefly, then returns to the next unanswered question rather than abandoning the sequence.
- User skips everything → proceed to 1.3 with sensible defaults (goal_category: "consistency", difficulty_preference: "easy") and let the user adjust the resulting plan directly.
- User re-opens the app after completing onboarding → this screen never shows again; route straight to Home.

## Out of scope (this feature)
- Actually generating the habit plan / `habit_plan_card` output (feature 1.3)
- Editing goals after onboarding (handled via normal coach conversation + feature 2.2)

## Dependencies
- Requires feature 1.1 (auth) to establish `uid`.
- Feeds directly into feature 1.3 (initial habit plan generation).
