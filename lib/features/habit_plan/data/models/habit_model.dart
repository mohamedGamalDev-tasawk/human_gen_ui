import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/habit.dart';

/// Firestore-aware model extending [Habit].
///
/// Provides [fromFirestore] and [toFirestore] for serialization, and
/// [fromEntity] for converting domain entities before writing.
class HabitModel extends Habit {
  const HabitModel({
    required super.id,
    required super.name,
    required super.cadence,
    super.customDays,
    super.targetTime,
    required super.difficulty,
    required super.rationale,
    required super.source,
    required super.active,
    required super.createdAt,
  });

  /// Deserializes a Firestore document snapshot into a [HabitModel].
  factory HabitModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return HabitModel(
      id: docId,
      name: data['name'] as String? ?? '',
      cadence: data['cadence'] as String? ?? 'daily',
      customDays: List<String>.from(data['custom_days'] as List? ?? []),
      targetTime: data['target_time'] as String?,
      difficulty: data['difficulty'] as String? ?? 'easy',
      rationale: data['rationale'] as String? ?? '',
      source: data['source'] as String? ?? 'onboarding',
      active: data['active'] as bool? ?? true,
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  /// Serializes this model to a Firestore-compatible map.
  ///
  /// Note: the document ID is not included — Firestore manages it separately.
  Map<String, dynamic> toFirestore() => {
        'name': name,
        'cadence': cadence,
        'custom_days': customDays,
        'target_time': targetTime,
        'difficulty': difficulty,
        'rationale': rationale,
        'source': source,
        'active': active,
        'created_at': Timestamp.fromDate(createdAt),
      };

  /// Converts a pure domain [Habit] entity into a [HabitModel] for writing.
  factory HabitModel.fromEntity(Habit entity) => HabitModel(
        id: entity.id,
        name: entity.name,
        cadence: entity.cadence,
        customDays: entity.customDays,
        targetTime: entity.targetTime,
        difficulty: entity.difficulty,
        rationale: entity.rationale,
        source: entity.source,
        active: entity.active,
        createdAt: entity.createdAt,
      );
}
