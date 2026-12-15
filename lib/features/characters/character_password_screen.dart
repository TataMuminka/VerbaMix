import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../shared/utils/password_clipboard.dart';
import '../../shared/utils/password_generator.dart';
import '../../shared/widgets/common.dart';

class CharacterPasswordScreen extends StatefulWidget {
  const CharacterPasswordScreen({super.key});

  @override
  State<CharacterPasswordScreen> createState() =>
      _CharacterPasswordScreenState();
}

class _CharacterPasswordScreenState extends State<CharacterPasswordScreen> {
  String _password = '';
  double _entropyBits = 0;
  int _poolSize = 0;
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
    if (!app.canGenerateCharacters) {
      setState(() {
        _password = '';
        _entropyBits = 0;
        _poolSize = 0;
      });
      return;
    }
    try {
      final result = PasswordGenerator.generateCharacters(
        options: app.characterOptions,
      );
      if (!mounted) return;
      setState(() {
        _password = result.password;
        _entropyBits = result.entropyBits;
        _poolSize = result.poolSize;
      });
      HapticFeedback.selectionClick();
    } catch (_) {
      // The only expected failure is an empty character pool.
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        PasswordPanel(
          password: _password,
          entropyBits: _entropyBits,
          onCopy: _copy,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: app.canGenerateCharacters ? _generate : null,
            icon: const Icon(Icons.casino_outlined),
            label: Text('generate'.tr()),
          ),
        ),
        if (!app.canGenerateCharacters) ...[
          const SizedBox(height: 8),
          Text(
            'characters_no_sets'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 18),
        SectionTitle('character_length'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'character_length'.tr(),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${app.characterLength}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Slider(
                value: app.characterLength.toDouble(),
                min: AppState.minCharacterLength.toDouble(),
                max: AppState.maxCharacterLength.toDouble(),
                divisions:
                    AppState.maxCharacterLength - AppState.minCharacterLength,
                label: '${app.characterLength}',
                onChanged: (value) => app.setCharacterLength(value.round()),
                onChangeEnd: (_) => _generate(),
              ),
              const SizedBox(height: 4),
              Text(
                'characters_pool'.tr(args: ['$_poolSize']),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionTitle('characters_sets'.tr()),
        AppCard(
          child: Column(
            children: [
              _SwitchRow(
                title: 'characters_lower'.tr(),
                value: app.characterLower,
                onChanged: (value) =>
                    _update(() => app.setCharacterLower(value)),
              ),
              const Divider(height: 1),
              _SwitchRow(
                title: 'characters_upper'.tr(),
                value: app.characterUpper,
                onChanged: (value) =>
                    _update(() => app.setCharacterUpper(value)),
              ),
              const Divider(height: 1),
              _SwitchRow(
                title: 'characters_digits'.tr(),
                value: app.characterDigits,
                onChanged: (value) =>
                    _update(() => app.setCharacterDigits(value)),
              ),
              const Divider(height: 1),
              _SwitchRow(
                title: 'characters_symbols'.tr(),
                value: app.characterSymbols,
                onChanged: (value) =>
                    _update(() => app.setCharacterSymbols(value)),
              ),
              const Divider(height: 1),
              _SwitchRow(
                title: 'characters_exclude_ambiguous'.tr(),
                subtitle: 'characters_exclude_ambiguous_subtitle'.tr(),
                value: app.characterExcludeAmbiguous,
                onChanged: (value) =>
                    _update(() => app.setCharacterExcludeAmbiguous(value)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
    );
  }
}
