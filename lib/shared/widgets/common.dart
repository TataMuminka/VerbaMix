import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../utils/entropy.dart';
import '../utils/password_stats.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: border,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: card,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 8,
    this.icon,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton.filledTonal(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class PasswordPanel extends StatelessWidget {
  const PasswordPanel({
    super.key,
    required this.password,
    required this.entropyBits,
    required this.onCopy,
    this.placeholder,
  });

  final String password;
  final double entropyBits;
  final VoidCallback onCopy;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPassword = password.isNotEmpty;
    final stats = analyzePassword(password);
    return AppCard(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'password'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (hasPassword)
                IconButton(
                  tooltip: 'copy'.tr(),
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_outlined),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: hasPassword
                    ? SelectableText(
                        password,
                        key: ValueKey(password),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontFamily: 'monospace',
                          fontFamilyFallback: const ['NotoSansThai'],
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          letterSpacing: 0.4,
                          color: theme.colorScheme.onSurface,
                        ),
                      )
                    : Text(
                        placeholder ?? 'password_placeholder'.tr(),
                        key: const ValueKey('empty'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.55,
                          ),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
              ),
            ),
          ),
          if (hasPassword) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.bolt_outlined,
                  label:
                      '${'entropy'.tr()}: ${entropyBits.toStringAsFixed(1)} ${'bits'.tr()}',
                  tooltip: 'entropy_note'.tr(),
                ),
                _InfoChip(
                  icon: Icons.timer_outlined,
                  label:
                      '${'crack_time'.tr()}: ${_formatCrackTime(context, entropyBits)}',
                  tooltip: 'crack_time_note'.tr(),
                ),
                _InfoChip(
                  icon: Icons.text_fields,
                  label: 'characters_count'.tr(args: ['${stats.characters}']),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatCrackTime(BuildContext context, double bits) {
    final estimate = estimateCrackTime(bits);
    final locale = context.locale.languageCode;
    final unit = estimate.unit.tr();
    if (estimate.unit == 'seconds' && estimate.value < 1) {
      return '< 1 $unit';
    }
    if (estimate.value >= 1e12) {
      final parts = estimate.value.toStringAsExponential(1).split('e+');
      final mantissa = parts.first.replaceAll('.', locale == 'pl' ? ',' : '.');
      return '$mantissa×10^${int.parse(parts.last)} $unit';
    }
    final compact = NumberFormat.compact(locale: locale);
    return '${compact.format(estimate.value)} $unit';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, this.tooltip});

  final IconData icon;
  final String label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
    if (tooltip == null) return chip;
    return Tooltip(message: tooltip!, child: chip);
  }
}
