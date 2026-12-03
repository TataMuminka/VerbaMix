import 'package:flutter/material.dart';

import 'choice_wrap.dart';

/// A one-line choice row with equal-width tiles.
///
/// [ChoiceWrap] is flexible and may wrap to a second line on narrow screens;
/// this widget is intended for short option sets that must stay on one line.
class CompactChoiceRow<T> extends StatelessWidget {
  const CompactChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.spacing = 8,
  });

  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < options.length; index++) ...[
          if (index > 0) SizedBox(width: spacing),
          Expanded(
            child: _CompactChoice<T>(
              option: options[index],
              selected: options[index].value == selected,
              onSelected: onSelected,
            ),
          ),
        ],
      ],
    );
  }
}

class _CompactChoice<T> extends StatelessWidget {
  const _CompactChoice({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final ChoiceOption<T> option;
  final bool selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelected(option.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
            ),
            child: Text(
              option.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
