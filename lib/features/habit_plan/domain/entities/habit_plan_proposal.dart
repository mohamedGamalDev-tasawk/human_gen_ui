import 'package:equatable/equatable.dart';

/// Lifecycle status of a single AI-proposed habit card.
enum ProposalStatus {
  /// Awaiting user action.
  pending,

  /// User tapped Accept; written to Firestore.
  accepted,

  /// User tapped Skip; removed from the visible list.
  skipped,

  /// User is in the inline Adjust flow.
  adjusting,
}

/// One AI-proposed habit plan before the user accepts, adjusts, or skips it.
///
/// Lives only on the client side. A [Habit] domain entity is created in
/// Firestore only when the user accepts this proposal via [AcceptHabitPlan].
class HabitPlanProposal extends Equatable {
  /// Client-side UUID assigned at parse time. Never a Firestore document ID.
  final String tempId;
  final String name;
  final String rationale;

  /// Recurrence pattern: `'daily' | 'weekdays' | 'weekly' | 'custom'`.
  final String cadence;

  /// Day abbreviations when [cadence] is `'custom'`.
  final List<String> customDays;

  /// `'easy' | 'medium' | 'hard'`.
  final String difficulty;

  /// Optional preferred time (free text).
  final String? targetTime;

  final ProposalStatus status;

  const HabitPlanProposal({
    required this.tempId,
    required this.name,
    required this.rationale,
    required this.cadence,
    this.customDays = const [],
    required this.difficulty,
    this.targetTime,
    this.status = ProposalStatus.pending,
  });

  /// Returns a copy with the given fields replaced.
  HabitPlanProposal copyWith({
    String? tempId,
    String? name,
    String? rationale,
    String? cadence,
    List<String>? customDays,
    String? difficulty,
    String? targetTime,
    ProposalStatus? status,
  }) =>
      HabitPlanProposal(
        tempId: tempId ?? this.tempId,
        name: name ?? this.name,
        rationale: rationale ?? this.rationale,
        cadence: cadence ?? this.cadence,
        customDays: customDays ?? this.customDays,
        difficulty: difficulty ?? this.difficulty,
        targetTime: targetTime ?? this.targetTime,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => [
        tempId,
        name,
        rationale,
        cadence,
        customDays,
        difficulty,
        targetTime,
        status,
      ];
}
