import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../characters/character_password_screen.dart';
import '../settings/settings_screen.dart';
import '../words/manual_word_password_screen.dart';
import '../words/word_password_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final titles = [
      'words_title'.tr(),
      'characters_title'.tr(),
      'settings_title'.tr(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _topAction(context)),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          WordPasswordScreen(),
          CharacterPasswordScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.text_fields_outlined),
            selectedIcon: const Icon(Icons.text_fields),
            label: 'nav_words'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.password_outlined),
            selectedIcon: const Icon(Icons.password),
            label: 'nav_characters'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: 'nav_settings'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _topAction(BuildContext context) {
    final theme = Theme.of(context);
    if (_index != 0) {
      return Text(
        'app_name'.tr(),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
        ),
      );
    }
    return TextButton.icon(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const ManualWordPasswordScreen(),
        ),
      ),
      icon: const Icon(Icons.edit_outlined, size: 18),
      label: Text('manual_builder_action'.tr()),
      style: TextButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
