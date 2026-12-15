import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../shared/utils/password_clipboard.dart';
import '../../shared/utils/password_generator.dart';
import '../../shared/widgets/choice_wrap.dart';
import '../../shared/widgets/compact_choice_row.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/dialog_actions.dart';
import '../../shared/widgets/low_entropy_warning.dart';

const _customSeparatorValue = '\u0000custom';

class WordPasswordScreen extends StatefulWidget {
  const WordPasswordScreen({super.key});

  @override
  State<WordPasswordScreen> createState() => _WordPasswordScreenState();
}

class _WordPasswordScreenState extends State<WordPasswordScreen> {
  String _password = '';
  double _entropyBits = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _generate();
  }

  Future<void> _generate() async {
    if (!mounted) return;
    final app = AppStateScope.of(context);
    if (!app.canGenerateWords) {
      setState(() {
        _password = '';
        _entropyBits = 0;
      });
      return;
    }
    if (app.enabledDictionaries.isEmpty) {
      _showMessage('error_loading_wordlists'.tr());
      return;
    }
    try {
      final result = PasswordGenerator.generateWords(options: app.wordOptions);
      if (!mounted) return;
      setState(() {
        _password = result.password;
        _entropyBits = result.entropyBits;
      });
      HapticFeedback.selectionClick();
    } catch (_) {
      _showMessage('error_loading_wordlists'.tr());
    }
  }

  Future<void> _copy() async {
    if (_password.isEmpty) return;
    await PasswordClipboard.copy(_password);
    HapticFeedback.lightImpact();
    _showMessage('copied'.tr());
  }

  Future<void> _update(Future<void> Function() action) async {
    await action();
    if (!mounted) return;
    await _generate();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final standardSeparators = <String>[
      '',
      '-',
      '.',
      '_',
      ' ',
      ',',
      ';',
      ':',
      '/',
      '|',
      '+',
      '#',
      '@',
      '!',
      '?',
      '~',
      '*',
      '&',
      '%',
      '=',
      '^',
      '·',
    ];
    final isCustomSeparator = !standardSeparators.contains(app.separator);
    final separatorOptions = <ChoiceOption<String>>[
      ChoiceOption(value: '', label: 'separator_none'.tr()),
      for (final separator in standardSeparators.skip(1))
        ChoiceOption(
          value: separator,
          label: separator == ' ' ? '␠' : separator,
          tooltip: separator == ' ' ? 'spacja' : null,
        ),
      ChoiceOption(
        value: _customSeparatorValue,
        label: isCustomSeparator ? app.separator : 'separator_custom'.tr(),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        PasswordPanel(
          password: _password,
          entropyBits: _entropyBits,
          onCopy: _copy,
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: _password.isNotEmpty && _entropyBits < 60
              ? Padding(
                  key: const ValueKey('low-entropy'),
                  padding: const EdgeInsets.only(top: 8),
                  child: LowEntropyWarning(message: 'low_entropy_warning'.tr()),
                )
              : const SizedBox(key: ValueKey('no-low-entropy')),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: app.canGenerateWords ? _generate : null,
            icon: const Icon(Icons.casino_outlined),
            label: Text('generate'.tr()),
          ),
        ),
        if (!app.canGenerateWords) ...[
          const SizedBox(height: 8),
          Text(
            'too_few_words'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 18),
        SectionTitle('language_mix'.tr()),
        AppCard(
          child: Column(
            children: [
              for (final dictionary in app.enabledDictionaries) ...[
                CountStepper(
                  label: dictionary.nameKey.tr(),
                  value: app.countFor(dictionary.code),
                  max: app.maxCountFor(dictionary.code),
                  onChanged: (value) =>
                      _update(() => app.setCount(dictionary.code, value)),
                  icon: Icons.flag_outlined,
                ),
                if (dictionary != app.enabledDictionaries.last)
                  const Divider(height: 18),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  app.enabledDictionaries
                      .map(
                        (dictionary) =>
                            '${dictionary.nameKey.tr()}: ${app.dictionarySizeFor(dictionary)}',
                      )
                      .join('  •  '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: app.shuffleLanguages,
                onChanged: (value) =>
                    _update(() => app.setShuffleLanguages(value)),
                title: Text('mix_languages'.tr()),
                subtitle: Text('mix_languages_subtitle'.tr()),
              ),
              Row(
                children: [
                  Text(
                    'total_words'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${app.totalWordCount}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle('digit_mode'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompactChoiceRow<DigitMode>(
                selected: app.digitMode,
                onSelected: (value) => _update(() => app.setDigitMode(value)),
                options: [
                  ChoiceOption(
                    value: DigitMode.none,
                    label: 'digits_none'.tr(),
                  ),
                  ChoiceOption(value: DigitMode.one, label: 'digits_one'.tr()),
                  ChoiceOption(
                    value: DigitMode.perWord,
                    label: 'digits_per_word'.tr(),
                  ),
                ],
              ),
              if (app.digitMode != DigitMode.none) ...[
                const Divider(height: 18),
                Text(
                  'digit_position'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ChoiceWrap<DigitPosition>(
                  selected: app.digitPosition,
                  onSelected: (value) =>
                      _update(() => app.setDigitPosition(value)),
                  options: [
                    ChoiceOption(
                      value: DigitPosition.start,
                      label: 'digit_start'.tr(),
                    ),
                    ChoiceOption(
                      value: DigitPosition.end,
                      label: 'digit_end'.tr(),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle('case_mode'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CompactChoiceRow<CaseMode>(
                selected: app.caseMode,
                onSelected: (value) => _update(() => app.setCaseMode(value)),
                options: [
                  ChoiceOption(value: CaseMode.lower, label: 'case_lower'.tr()),
                  ChoiceOption(
                    value: CaseMode.capitalize,
                    label: 'case_capitalize'.tr(),
                  ),
                  ChoiceOption(value: CaseMode.upper, label: 'case_upper'.tr()),
                ],
              ),
              if (app.caseMode == CaseMode.capitalize) ...[
                const Divider(height: 18),
                Text(
                  'case_capitalize_hint'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.capitalizeAtEnd,
                  onChanged: (value) =>
                      _update(() => app.setCapitalizeAtEnd(value)),
                  title: Text('capitalize_at_end'.tr()),
                  subtitle: Text('capitalize_at_end_subtitle'.tr()),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: EdgeInsets.zero,
          child: ExpansionTile(
            key: const PageStorageKey('separator-expansion'),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              'separator'.tr(),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'separator_current'.tr(args: [_separatorLabel(app)]),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            children: [
              ChoiceWrap<String>(
                selected: isCustomSeparator
                    ? _customSeparatorValue
                    : app.separator,
                onSelected: (value) {
                  if (value == _customSeparatorValue) {
                    _showCustomSeparatorDialog(app);
                  } else {
                    _update(() => app.setSeparator(value));
                  }
                },
                options: separatorOptions,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _separatorLabel(AppState app) {
    if (app.separator.isEmpty) return 'separator_none'.tr();
    if (app.separator == ' ') return '␠';
    return '„${app.separator}”';
  }

  Future<void> _showCustomSeparatorDialog(AppState app) async {
    final controller = TextEditingController(
      text: app.separator == '' || app.separator == _customSeparatorValue
          ? ''
          : app.separator,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('custom_separator'.tr()),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 8,
          decoration: InputDecoration(hintText: 'custom_separator_hint'.tr()),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          DialogActionsRow(
            secondary: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('cancel'.tr()),
            ),
            primary: FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text('save'.tr()),
            ),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    await _update(() => app.setSeparator(value));
  }
}
