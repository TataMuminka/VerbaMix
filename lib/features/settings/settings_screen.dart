import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/theme.dart';
import '../../data/word_dictionary.dart';
import '../../shared/utils/password_generator.dart';
import '../../shared/widgets/choice_wrap.dart';
import '../../shared/widgets/compact_choice_row.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/compact_action_button.dart';
import 'dictionary_groups.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Picker value meaning "follow the device language".
  static const _systemLocaleOption = 'system';

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final theme = Theme.of(context);
    final dictionaryGroups = groupDictionaries(
      app.dictionaries,
      app.isDictionaryEnabled,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SectionTitle('settings_appearance'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings_theme'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              CompactChoiceRow<ThemeMode>(
                selected: app.themeMode,
                onSelected: app.setThemeMode,
                options: [
                  ChoiceOption(value: ThemeMode.dark, label: 'theme_dark'.tr()),
                  ChoiceOption(
                    value: ThemeMode.light,
                    label: 'theme_light'.tr(),
                  ),
                  ChoiceOption(
                    value: ThemeMode.system,
                    label: 'theme_system'.tr(),
                  ),
                ],
              ),
              const Divider(height: 24),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.auto_awesome_outlined),
                value: app.materialYouEnabled,
                onChanged: app.materialYouSupported
                    ? (value) => app.setMaterialYouEnabled(value)
                    : null,
                title: Text('material_you'.tr()),
                subtitle: Text(
                  app.materialYouSupported
                      ? 'material_you_subtitle'.tr()
                      : 'material_you_unsupported'.tr(),
                ),
              ),
              if (app.materialYouEnabled && app.materialYouColors != null) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Row(
                    children: [
                      _MaterialYouDot(
                        color: app.materialYouColors!
                            .schemeFor(theme.brightness)
                            .primary,
                      ),
                      const SizedBox(width: 5),
                      _MaterialYouDot(
                        color: app.materialYouColors!
                            .schemeFor(theme.brightness)
                            .secondary,
                      ),
                      const SizedBox(width: 5),
                      _MaterialYouDot(
                        color: app.materialYouColors!
                            .schemeFor(theme.brightness)
                            .tertiary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'material_you_active'.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (app.materialYouEnabled)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 19,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'material_you_replaces_themes'.tr(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.72,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Text(
                  'app_theme'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'app_theme_subtitle'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                for (final option in AppThemes.all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ThemeChoice(
                      option: option,
                      selected: app.themeKey == option.key,
                      onTap: () => app.setAppTheme(option.key),
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              Text(
                'accent'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'accent_subtitle'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 10),
              Opacity(
                opacity: app.materialYouEnabled ? 0.45 : 1,
                child: IgnorePointer(
                  ignoring: app.materialYouEnabled,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final accent in AppAccents.all)
                        _AccentChoice(
                          accent: accent,
                          selected: app.accentKey == accent.key,
                          onTap: () => app.setAccent(accent.key),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings_language'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ChoiceWrap<String>(
                selected: app.followsSystemLocale
                    ? _systemLocaleOption
                    : app.locale.languageCode,
                onSelected: (code) => _setLocale(context, app, code),
                options: [
                  ChoiceOption(
                    value: _systemLocaleOption,
                    label: 'theme_system'.tr(),
                  ),
                  ChoiceOption(value: 'pl', label: 'wordlist_pl'.tr()),
                  ChoiceOption(value: 'en', label: 'wordlist_en'.tr()),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionTitle('settings_dictionaries'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings_dictionaries_subtitle'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'active_dictionaries'.tr(
                  args: ['${app.activeDictionaryCount}'],
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              for (final dictionary in dictionaryGroups.active) ...[
                _DictionarySwitch(
                  dictionary: dictionary,
                  enabled: true,
                  onChanged: (value) => _setDictionaryEnabled(
                    context,
                    app,
                    dictionary.code,
                    value,
                  ),
                ),
                if (dictionary != dictionaryGroups.active.last)
                  const Divider(height: 1),
              ],
              if (dictionaryGroups.inactive.isNotEmpty) ...[
                const Divider(height: 1),
                ExpansionTile(
                  key: const PageStorageKey('inactive-dictionaries'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text('other_dictionaries'.tr()),
                  subtitle: Text(
                    'other_dictionaries_subtitle'.tr(
                      args: ['${dictionaryGroups.inactive.length}'],
                    ),
                  ),
                  children: [
                    for (final dictionary in dictionaryGroups.inactive) ...[
                      _DictionarySwitch(
                        dictionary: dictionary,
                        enabled: false,
                        onChanged: (value) => _setDictionaryEnabled(
                          context,
                          app,
                          dictionary.code,
                          value,
                        ),
                      ),
                      if (dictionary != dictionaryGroups.inactive.last)
                        const Divider(height: 1),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionTitle('settings_generator'.tr()),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings_generator_subtitle'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 10),
              for (final dictionary in app.enabledDictionaries) ...[
                CountStepper(
                  label: dictionary.nameKey.tr(),
                  value: app.countFor(dictionary.code),
                  max: app.maxCountFor(dictionary.code),
                  onChanged: (value) => app.setCount(dictionary.code, value),
                ),
                if (dictionary != app.enabledDictionaries.last)
                  const Divider(height: 18),
              ],
              const SizedBox(height: 12),
              Text(
                'settings_digit_mode'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              CompactChoiceRow<DigitMode>(
                selected: app.digitMode,
                onSelected: app.setDigitMode,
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
                const SizedBox(height: 10),
                Text(
                  'digit_position'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ChoiceWrap<DigitPosition>(
                  selected: app.digitPosition,
                  onSelected: app.setDigitPosition,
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
              const SizedBox(height: 14),
              Text(
                'settings_case_mode'.tr(),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              CompactChoiceRow<CaseMode>(
                selected: app.caseMode,
                onSelected: app.setCaseMode,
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
                const SizedBox(height: 6),
                Text(
                  'case_capitalize_hint'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: app.capitalizeAtEnd,
                  onChanged: app.setCapitalizeAtEnd,
                  title: Text('capitalize_at_end'.tr()),
                  subtitle: Text('capitalize_at_end_subtitle'.tr()),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: app.replaceDiacritics,
                onChanged: app.setReplaceDiacritics,
                title: Text('settings_replace_diacritics'.tr()),
                subtitle: Text('replace_diacritics_subtitle'.tr()),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await app.resetDefaults();
                    if (!context.mounted) return;
                    await context.setLocale(app.locale);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('settings_defaults_reset_done'.tr()),
                      ),
                    );
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: Text('settings_defaults_reset'.tr()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SectionTitle('settings_about'.tr()),
        AppCard(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'app_name_full'.tr(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'about_version'.tr(args: [AppConstants.appVersion]),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'about_description'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 17,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'about_no_tracking'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 0,
                children: [
                  CompactActionButton(
                    icon: Icons.privacy_tip_outlined,
                    label: 'about_privacy'.tr(),
                    onPressed: () => _showPrivacy(context),
                  ),
                  CompactActionButton(
                    icon: Icons.description_outlined,
                    label: 'about_licenses'.tr(),
                    onPressed: () => _showLicenses(context),
                  ),
                  CompactActionButton(
                    icon: Icons.code,
                    label: 'about_source'.tr(),
                    onPressed: () => _showSource(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _setLocale(
    BuildContext context,
    AppState app,
    String code,
  ) async {
    if (code == _systemLocaleOption) {
      await app.followSystemLocale();
    } else {
      await app.setLocale(Locale(code));
    }
    if (!context.mounted) return;
    await context.setLocale(app.locale);
  }

  Future<void> _setDictionaryEnabled(
    BuildContext context,
    AppState app,
    String code,
    bool value,
  ) async {
    final changed = await app.setDictionaryEnabled(code, value);
    if (changed || !context.mounted) return;
    final message = value
        ? (app.activeDictionaryCount >= AppState.maxEnabledDictionaries
              ? 'max_dictionaries_warning'.tr()
              : 'error_loading_wordlists'.tr())
        : 'last_dictionary_warning'.tr();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('privacy_title'.tr()),
        content: SingleChildScrollView(child: Text('privacy_body'.tr())),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }

  void _showLicenses(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'app_name_full'.tr(),
      applicationVersion: AppConstants.appVersion,
      applicationLegalese: 'GPL-3.0-or-later',
    );
  }

  void _showSource(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('about_source'.tr()),
        content: const SelectableText(AppConstants.sourceUrl),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('close'.tr()),
          ),
        ],
      ),
    );
  }
}

class _DictionarySwitch extends StatelessWidget {
  const _DictionarySwitch({
    required this.dictionary,
    required this.enabled,
    required this.onChanged,
  });

  final WordDictionary dictionary;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      value: enabled,
      onChanged: onChanged,
      title: Text(dictionary.nameKey.tr()),
      subtitle: Text(
        enabled ? 'dictionary_active'.tr() : 'dictionary_inactive'.tr(),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final palette = brightness == Brightness.dark ? option.dark : option.light;
    final background = option.backgroundFor(brightness);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? palette.primary
                  : palette.ink.withValues(alpha: 0.14),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              _ThemeDot(color: palette.primary),
              const SizedBox(width: 5),
              _ThemeDot(color: palette.accent),
              const SizedBox(width: 5),
              _ThemeDot(color: palette.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: palette.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: accent.nameKey.tr(),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? theme.colorScheme.onSurface
                  : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.color.withValues(alpha: 0.35),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: selected
              ? Icon(Icons.check, size: 20, color: accent.onColor)
              : null,
        ),
      ),
    );
  }
}

class _MaterialYouDot extends StatelessWidget {
  const _MaterialYouDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}

class _ThemeDot extends StatelessWidget {
  const _ThemeDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
    );
  }
}
