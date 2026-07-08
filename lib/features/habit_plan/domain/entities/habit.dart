import 'package:equatable/equatable.dart';

/// Core domain entity representing a single persisted habit.
///
/// Pure Dart — no Firebase or Flutter imports. Repository implementations
/// map this to/from [HabitModel] in the data layer.
class Habit extends Equatable {
  final String id;

  /// Human-readable habit name.
  final String name;

  /// Recurrence pattern: `'daily' | 'weekdays' | 'weekly' | 'custom'`.
  final String cadence;

  /// Day abbreviations used when [cadence] is `'custom'`.
  /// E.g. `['mon', 'wed', 'fri']`.
  final List<String> customDays;

  /// Optional preferred time of day (free text, e.g. `'07:00'`).
  final String? targetTime;

  /// Effort level: `'easy' | 'medium' | 'hard'`.
  final String difficulty;

  /// Personalised explanation referencing the user's own words.
  final String rationale;

  /// Origin: `'onboarding' | 'coach_adjustment' | 'manual'`.
  final String source;

  /// Whether this habit is currently active.
  final bool active;

  final DateTime createdAt;

  const Habit({
    required this.id,
    required this.name,
    required this.cadence,
    this.customDays = const [],
    this.targetTime,
    required this.difficulty,
    required this.rationale,
    required this.source,
    required this.active,
    required this.createdAt,
  });

  /// Returns a copy with the given fields replaced.
  Habit copyWith({
    String? id,
    String? name,
    String? cadence,
    List<String>? customDays,
    String? targetTime,
    String? difficulty,
    String? rationale,
    String? source,
    bool? active,
    DateTime? createdAt,
  }) =>
      Habit(
        id: id ?? this.id,
        name: name ?? this.name,
        cadence: cadence ?? this.cadence,
        customDays: customDays ?? this.customDays,
        targetTime: targetTime ?? this.targetTime,
        difficulty: difficulty ?? this.difficulty,
        rationale: rationale ?? this.rationale,
        source: source ?? this.source,
        active: active ?? this.active,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        cadence,
        customDays,
        targetTime,
        difficulty,
        rationale,
        source,
        active,
        createdAt,
      ];
}
