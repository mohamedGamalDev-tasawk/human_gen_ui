import 'package:flutter/material.dart';
import '../../../../ai/catalog/catalog_renderer.dart';
import '../../domain/entities/onboarding_message.dart';

/// Renders one message in the onboarding chat.
/// Agent messages: left-aligned, glass card.
/// User messages: right-aligned, filled primary.
class OnboardingChatBubble extends StatelessWidget {
  final OnboardingMessage message;
  final void Function(Map<String, dynamic> event)? onEvent;

  const OnboardingChatBubble({
    super.key,
    required this.message,
    this.onEvent,
  });

  @override
  Widget build(BuildContext context) {
    final isAgent = message.role == MessageRole.agent;
    return Align(
      alignment: isAgent ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isAgent
                ? Theme.of(context).colorScheme.surfaceContainerHigh
                : Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: isAgent
                  ? const Radius.circular(4)
                  : const Radius.circular(18),
              bottomRight: isAgent
                  ? const Radius.circular(18)
                  : const Radius.circular(4),
            ),
          ),
          child: _buildContent(context, isAgent),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isAgent) {
    if (message.widgetPayload != null) {
      return CatalogRenderer(
        payload: message.widgetPayload!,
        onEvent: onEvent,
      );
    }
    return Text(
      message.text ?? '',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isAgent
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.onPrimary,
          ),
    );
  }
}
