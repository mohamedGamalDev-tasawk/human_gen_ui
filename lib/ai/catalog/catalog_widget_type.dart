/// All widget types the AI is allowed to render via the Catalog.
///
/// This enum is the authoritative list. The [CatalogRenderer] dispatches on it,
/// and the system prompt is generated from it so the model can't hallucinate
/// types outside this set.
///
/// **Versioning:** when a widget type is added or removed, bump the catalog
/// version constant in [AppConstants.catalogVersion] and create a new system
/// prompt version.
enum CatalogWidgetType {
  /// Single or multi-select chip selector (onboarding, adjustments).
  choiceChipsSelector,

  /// Proposed habit plan card with accept / adjust / skip actions.
  habitPlanCard,

  /// Mood / energy slider (1–5 scale) for daily check-ins.
  moodSlider,

  /// Alternative workout suggestion card.
  altWorkoutCard,

  /// Streak milestone celebration message.
  streakCelebration,

  /// Fallback: the AI returned plain conversational text only.
  plainText;

  /// Parses a raw string from the AI JSON into a [CatalogWidgetType].
  ///
  /// Returns [plainText] for any unrecognised value, providing a safe
  /// fallback rather than throwing.
  static CatalogWidgetType fromJson(String raw) => switch (raw) {
        'choice_chips_selector' => choiceChipsSelector,
        'habit_plan_card' => habitPlanCard,
        'mood_slider' => moodSlider,
        'alt_workout_card' => altWorkoutCard,
        'streak_celebration' => streakCelebration,
        _ => plainText,
      };

  /// Returns the canonical JSON key used in the AI response and system prompt.
  String toJson() => switch (this) {
        choiceChipsSelector => 'choice_chips_selector',
        habitPlanCard => 'habit_plan_card',
        moodSlider => 'mood_slider',
        altWorkoutCard => 'alt_workout_card',
        streakCelebration => 'streak_celebration',
        plainText => 'plain_text',
      };
}
