/// Application-wide constants.
abstract final class AppConstants {
  /// The name shown in the AppBar and window title.
  static const String appName = 'AI Habit Coach';

  /// Current Widget Catalog version — bump when the catalog schema changes.
  static const String catalogVersion = 'v1';

  /// Gemini model identifier for the AI layer.
  static const String geminiModel = 'gemini-1.5-flash';

  /// Maximum number of habit proposals generated in feature 1.3.
  static const int maxHabitProposals = 3;

  /// Firestore collection paths.
  static const String usersCollection = 'users';
  static const String habitsCollection = 'habits';
  static const String checkinsCollection = 'checkins';
  static const String streaksCollection = 'streaks';

  /// Firestore field names shared across features.
  static const String fieldActive = 'active';
  static const String fieldDeleted = 'deleted';
  static const String fieldDeletedAt = 'deleted_at';
  static const String fieldCreatedAt = 'created_at';
}
