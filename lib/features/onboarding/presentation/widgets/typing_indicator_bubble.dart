import 'package:flutter/material.dart';

/// Three animated dots indicating the agent is typing.
class TypingIndicatorBubble extends StatefulWidget {
  const TypingIndicatorBubble({super.key});

  @override
  State<TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<TypingIndicatorBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                // Stagger each dot by a third of the animation cycle.
                final progress = (_controller.value + (i / 3)) % 1.0;
                final bounce = progress < 0.5
                    ? 4 * progress * progress * progress
                    : 1 - ((-2 * progress + 2) * (-2 * progress + 2) *
                            (-2 * progress + 2)) /
                        2;
                return Transform.translate(
                  offset: Offset(0, -4 * bounce),
                  child: Container(
                     width: 8,
                     height: 8,
                     margin: const EdgeInsets.symmetric(horizontal: 3),
                     decoration: BoxDecoration(
                       color: Theme.of(context)
                           .colorScheme
                           .onSurface
                           .withAlpha(160),
                       shape: BoxShape.circle,
                     ),
                   ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
