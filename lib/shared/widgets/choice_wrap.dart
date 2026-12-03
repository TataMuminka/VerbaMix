import 'package:flutter/material.dart';

class ChoiceOption<T> {
  const ChoiceOption({required this.value, required this.label, this.tooltip});

  final T value;
  final String label;
  final String? tooltip;
}

Widget _maybeTooltip(String? message, Widget child) {
  if (message == null || message.isEmpty) return child;
  return Tooltip(message: message, child: child);
}

class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.spacing = 8,
    this.runSpacing = 8,
  });

  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: [
        for (final option in options)
          _maybeTooltip(
            option.tooltip,
            ChoiceChip(
              label: Text(option.label),
              selected: option.value == selected,
              onSelected: (_) => onSelected(option.value),
            ),
          ),
      ],
    );
  }
}
