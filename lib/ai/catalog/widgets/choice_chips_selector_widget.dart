import 'package:flutter/material.dart';

/// Renders a set of tappable chip buttons from the AI choice_chips_selector payload.
///
/// Single-select: tapping a chip immediately calls [onSelection].
/// Multi-select: chips toggle; a confirm button calls [onSelection] with all selected.
/// If [skippable] is true, a 'Skip' button is shown below the chips.
class ChoiceChipsSelectorWidget extends StatefulWidget {
  final String promptText;
  final List<String> options;
  final bool multiSelect;
  final bool skippable;
  final void Function(List<String> values) onSelection;
  final VoidCallback? onSkip;

  const ChoiceChipsSelectorWidget({
    super.key,
    required this.promptText,
    required this.options,
    required this.multiSelect,
    this.skippable = false,
    required this.onSelection,
    this.onSkip,
  });

  @override
  State<ChoiceChipsSelectorWidget> createState() =>
      _ChoiceChipsSelectorWidgetState();
}

class _ChoiceChipsSelectorWidgetState extends State<ChoiceChipsSelectorWidget> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.options.map((option) {
            final isSelected = _selected.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (selected) {
                if (widget.multiSelect) {
                  setState(() {
                    if (selected) {
                      _selected.add(option);
                    } else {
                      _selected.remove(option);
                    }
                  });
                } else {
                  widget.onSelection([option]);
                }
              },
              selectedColor: theme.colorScheme.primaryContainer,
              checkmarkColor: theme.colorScheme.onPrimaryContainer,
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
              ),
            );
          }).toList(),
        ),
        if (widget.multiSelect && _selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton(
              onPressed: () => widget.onSelection(_selected.toList()),
              child: const Text('Confirm'),
            ),
          ),
        if (widget.skippable)
          TextButton(
            onPressed: widget.onSkip,
            child: const Text('Skip'),
          ),
      ],
    );
  }
}
