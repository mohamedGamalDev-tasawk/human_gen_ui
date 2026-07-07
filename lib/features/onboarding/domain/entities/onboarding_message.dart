import 'package:equatable/equatable.dart';

/// The role of the sender in a conversation turn.
enum MessageRole { user, agent }

/// One message in the onboarding chat timeline.
class OnboardingMessage extends Equatable {
  final String id;
  final MessageRole role;

  /// Plain text content. Null when [widgetPayload] is present.
  final String? text;

  /// Structured AI widget payload (e.g. choice_chips_selector).
  /// Null for plain-text messages and user messages.
  final Map<String, dynamic>? widgetPayload;

  final DateTime timestamp;

  const OnboardingMessage({
    required this.id,
    required this.role,
    this.text,
    this.widgetPayload,
    required this.timestamp,
  }) : assert(
          text != null || widgetPayload != null,
          'OnboardingMessage must have either text or widgetPayload',
        );

  @override
  List<Object?> get props => [id, role, text, widgetPayload, timestamp];
}
