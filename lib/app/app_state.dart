import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/word_dictionary.dart';
import '../shared/utils/password_generator.dart';
import 'native_bridge.dart';
import 'theme.dart';

class AppConstants {
  AppConstants._();

  static const appVersion = '0.10.3';
  static const packageId = 'pl.verbamix.app';
  static const sourceUrl = 'https://github.com/TataMuminka/VerbaMix';
}

class AppState extends ChangeNotifier with WidgetsBindingObserver {
  AppState._(this._prefs, this._native, this.dictionaries);

  final SharedPreferences _prefs;
  final NativeBridge _native;
  final List<WordDictionary> dictionaries;

  static const _themeModeKey = 'theme_mode';
  static const _themeKeyKey = 'theme_key';
  static const _accentKeyKey = 'accent_key';
  static const _materialYouKey = 'material_you_enabled';
  static const _localeKey = 'locale';
  static const _polishCountKey = 'polish_count';
  static const _englishCountKey = 'english_count';
  static const _shuffleKey = 'shuffle_languages';
  static const _digitModeKey = 'digit_mode';
  static const _digitPositionKey = 'digit_position';
  static const _caseModeKey = 'case_mode';
  static const _capitalizeAtEndKey = 'capitalize_at_end';
  static const _diacriticsKey = 'replace_diacritics';
  static const _separatorKey = 'separator';
  static const _characterLengthKey = 'character_length';
  static const _characterLowerKey = 'character_lower';
  static const _characterUpperKey = 'character_upper';
  static const _characterDigitsKey = 'character_digits';
  static const _characterSymbolsKey = 'character_symbols';
  static const _characterAmbiguousKey = 'character_exclude_ambiguous';
  static const _enabledDictionariesKey = 'enabled_dictionaries';

  static const defaultThemeKey = 'carbonfox';
  static const defaultAccentKey = 'blue';
  static const defaultSeparator = '-';
  static const defaultCharacterLength = 20;
  static const minWords = 2;
  static const maxWordsPerDictionary = 8;
  static const maxEnabledDictionaries = 3;
  static const minCharacterLength = 8;
  static const maxCharacterLength = 64;

  /// Locale the app falls back to when the device language is not supported.
  static const fallbackLocale = Locale('en');

  /// Translation languages shipped with the app, fallback first.
  static const supportedLocales = [Locale('en'), Locale('pl')];

  /// Picks the UI language when the user has not chosen one: the first
  /// supported language from [deviceLocales], otherwise English.
  static Locale resolveLocale(List<Locale> deviceLocales) {
    for (final deviceLocale in deviceLocales) {
      final code = deviceLocale.languageCode.toLowerCase();
      if (code == 'pl' || code == 'en') return Locale(code);
    }
    return fallbackLocale;
  }

  /// Device language as resolved by [resolveLocale].
  static Locale systemLocale() =>
      resolveLocale(PlatformDispatcher.instance.locales);

  /// Locale stored from an explicit choice in Settings, or null when the app
  /// follows the device language.
  static Locale? storedLocale(String? stored) {
    final code = stored?.toLowerCase();
    if (code == 'pl' || code == 'en') return Locale(code!);
    return null;
  }

  ThemeMode themeMode = ThemeMode.system;
  String themeKey = defaultThemeKey;
  String accentKey = defaultAccentKey;
  Locale locale = fallbackLocale;

  /// True while the UI follows the device language instead of an explicit
  /// choice made in Settings.
  bool followsSystemLocale = true;

  bool materialYouSupported = false;
  bool materialYouEnabled = false;
  MaterialYouColors? materialYouColors;

  final Map<String, int> _counts = {};
  final Set<String> enabledDictionaryCodes = {};
  bool shuffleLanguages = true;
  DigitMode digitMode = DigitMode.none;
  DigitPosition digitPosition = DigitPosition.end;
  CaseMode caseMode = CaseMode.lower;
  bool capitalizeAtEnd = false;
  bool replaceDiacritics = true;
  String separator = defaultSeparator;

  int characterLength = defaultCharacterLength;
  bool characterLower = true;
  bool characterUpper = true;
  bool characterDigits = true;
  bool characterSymbols = true;
  bool characterExcludeAmbiguous = false;

  static Future<AppState> create(
    SharedPreferences prefs, {
    NativeBridge? nativeBridge,
  }) async {
    final storedEnabled = prefs.getStringList(_enabledDictionariesKey);
    final dictionaries = await _loadDictionaries(
      initiallyEnabled: storedEnabled?.toSet(),
    );
    final state = AppState._(
      prefs,
      nativeBridge ?? NativeBridge(),
      dictionaries,
    );
    await state._load();
    return state;
  }

  static Future<List<WordDictionary>> _loadDictionaries({
    Set<String>? initiallyEnabled,
  }) async {
    try {
      final raw = await rootBundle.loadString('assets/wordlists/index.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final metadata = <WordDictionary>[];
      for (final entry in decoded) {
        final map = entry as Map<String, dynamic>;
        final code = map['code'] as String?;
        final asset = map['asset'] as String?;
        if (code == null || asset == null) continue;
        metadata.add(
          WordDictionary(
            code: code,
            nameKey: map['name_key'] as String? ?? 'wordlist_$code',
            words: const [],
            asset: asset,
            wordCount: (map['word_count'] as num?)?.toInt() ?? 0,
            defaultCount: (map['default_count'] as num?)?.toInt() ?? 1,
            stripDiacritics: map['strip_diacritics'] as bool? ?? false,
            defaultEnabled: map['default_enabled'] as bool? ?? true,
          ),
        );
      }
      if (metadata.isNotEmpty) {
        final validCodes = metadata
            .map((dictionary) => dictionary.code)
            .toSet();
        final defaultCodes = metadata
            .where((dictionary) => dictionary.defaultEnabled)
            .map((dictionary) => dictionary.code)
            .toSet();
        var enabledCodes = (initiallyEnabled ?? defaultCodes)
            .where(validCodes.contains)
            .toSet();
        if (enabledCodes.isEmpty) enabledCodes = defaultCodes;
        final result = await Future.wait([
          for (final dictionary in metadata)
            if (enabledCodes.contains(dictionary.code))
              _loadWordsFor(dictionary)
            else
              Future.value(dictionary),
        ]);
        return result;
      }
    } catch (_) {
      // Fall through to the built-in pair below.
    }

    final polish = await _loadWordList('assets/wordlists/pl.txt');
    final english = await _loadWordList('assets/wordlists/en.txt');
    return [
      if (polish.isNotEmpty)
        WordDictionary(
          code: 'pl',
          nameKey: 'wordlist_pl',
          words: polish,
          asset: 'assets/wordlists/pl.txt',
          wordCount: polish.length,
          defaultCount: 4,
          stripDiacritics: true,
        ),
      if (english.isNotEmpty)
        WordDictionary(
          code: 'en',
          nameKey: 'wordlist_en',
          words: english,
          asset: 'assets/wordlists/en.txt',
          wordCount: english.length,
          defaultCount: 2,
        ),
    ];
  }

  static Future<WordDictionary> _loadWordsFor(WordDictionary dictionary) async {
    final words = await _loadWordList(dictionary.asset);
    if (words.isEmpty) return dictionary;
    return dictionary.copyWithWords(words);
  }

  Future<bool> _ensureDictionaryLoaded(String code) async {
    final index = dictionaries.indexWhere(
      (dictionary) => dictionary.code == code,
    );
    if (index < 0) return false;
    final dictionary = dictionaries[index];
    if (dictionary.words.isNotEmpty || dictionary.effectiveWordCount == 0) {
      return true;
    }
    final words = await _loadWordList(dictionary.asset);
    if (words.isEmpty) return false;
    dictionaries[index] = dictionary.copyWithWords(words);
    return true;
  }

  static Future<List<String>> _loadWordList(String asset) async {
    try {
      final raw = await rootBundle.loadString(asset);
      return [
        for (final line in raw.split('\n'))
          if (line.trim().isNotEmpty) line.trim().toLowerCase(),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _load() async {
    WidgetsBinding.instance.addObserver(this);
    themeMode = switch (_prefs.getString(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    themeKey = AppThemes.byKey(
      _prefs.getString(_themeKeyKey) ?? defaultThemeKey,
    ).key;
    accentKey = AppAccents.byKey(
      _prefs.getString(_accentKeyKey) ?? defaultAccentKey,
    ).key;
    final stored = storedLocale(_prefs.getString(_localeKey));
    followsSystemLocale = stored == null;
    locale = stored ?? systemLocale();

    _counts.clear();
    for (final dictionary in dictionaries) {
      final legacyKey = switch (dictionary.code) {
        'pl' => _polishCountKey,
        'en' => _englishCountKey,
        _ => null,
      };
      final stored =
          _prefs.getInt('count_${dictionary.code}') ??
          (legacyKey == null ? null : _prefs.getInt(legacyKey)) ??
          dictionary.defaultCount;
      _counts[dictionary.code] = stored.clamp(0, maxCountFor(dictionary.code));
    }
    final storedEnabled = _prefs.getStringList(_enabledDictionariesKey);
    enabledDictionaryCodes
      ..clear()
      ..addAll(
        (storedEnabled ??
                dictionaries
                    .where((dictionary) => dictionary.defaultEnabled)
                    .map((dictionary) => dictionary.code))
            .where(
              (code) =>
                  dictionaries.any((dictionary) => dictionary.code == code),
            ),
      );
    if (enabledDictionaryCodes.isEmpty && dictionaries.isNotEmpty) {
      enabledDictionaryCodes.add(dictionaries.first.code);
    }
    if (enabledDictionaryCodes.length > maxEnabledDictionaries) {
      final selected = enabledDictionaryCodes.toSet();
      enabledDictionaryCodes
        ..clear()
        ..addAll(
          dictionaries
              .map((dictionary) => dictionary.code)
              .where(selected.contains)
              .take(maxEnabledDictionaries),
        );
    }
    if (totalWordCount < minWords) {
      for (final dictionary in dictionaries) {
        _counts[dictionary.code] = dictionary.defaultCount.clamp(
          0,
          maxCountFor(dictionary.code),
        );
      }
    }

    shuffleLanguages = _prefs.getBool(_shuffleKey) ?? true;
    digitMode = _digitModeFrom(_prefs.getString(_digitModeKey));
    digitPosition = _digitPositionFrom(_prefs.getString(_digitPositionKey));
    caseMode = _caseModeFrom(_prefs.getString(_caseModeKey));
    capitalizeAtEnd = _prefs.getBool(_capitalizeAtEndKey) ?? false;
    replaceDiacritics = _prefs.getBool(_diacriticsKey) ?? true;
    separator = _prefs.getString(_separatorKey) ?? defaultSeparator;
    characterLength =
        (_prefs.getInt(_characterLengthKey) ?? defaultCharacterLength).clamp(
          minCharacterLength,
          maxCharacterLength,
        );
    characterLower = _prefs.getBool(_characterLowerKey) ?? true;
    characterUpper = _prefs.getBool(_characterUpperKey) ?? true;
    characterDigits = _prefs.getBool(_characterDigitsKey) ?? true;
    characterSymbols = _prefs.getBool(_characterSymbolsKey) ?? true;
    characterExcludeAmbiguous = _prefs.getBool(_characterAmbiguousKey) ?? false;

    materialYouColors = await _readMaterialYouColors();
    materialYouSupported = materialYouColors != null;
    materialYouEnabled =
        materialYouSupported && (_prefs.getBool(_materialYouKey) ?? false);
  }

  AppThemeOption get themeOption => AppThemes.byKey(themeKey);
  AppAccent get accent => AppAccents.byKey(accentKey);

  WordDictionary? dictionaryFor(String code) {
    for (final dictionary in dictionaries) {
      if (dictionary.code == code) return dictionary;
    }
    return null;
  }

  int countFor(String code) => _counts[code] ?? 0;

  int maxCountFor(String code) {
    final dictionary = dictionaryFor(code);
    if (dictionary == null) return 0;
    return dictionary.effectiveWordCount < maxWordsPerDictionary
        ? dictionary.effectiveWordCount
        : maxWordsPerDictionary;
  }

  List<WordDictionary> get enabledDictionaries => [
    for (final dictionary in dictionaries)
      if (enabledDictionaryCodes.contains(dictionary.code)) dictionary,
  ];

  bool isDictionaryEnabled(String code) =>
      enabledDictionaryCodes.contains(code);

  int get activeDictionaryCount => enabledDictionaryCodes.length;

  int get totalWordCount =>
      [for (final code in enabledDictionaryCodes) _counts[code] ?? 0]
          .fold(0, (total, count) => total + count);

  int dictionarySizeFor(WordDictionary dictionary) =>
      dictionary.effectiveWordCount;

  WordPasswordOptions get wordOptions => WordPasswordOptions(
    selections: [
      for (final dictionary in enabledDictionaries)
        DictionarySelection(
          code: dictionary.code,
          words: dictionary.words,
          count: countFor(dictionary.code),
          stripDiacritics: dictionary.stripDiacritics,
        ),
    ],
    shuffleLanguages: shuffleLanguages,
    digitMode: digitMode,
    digitPosition: digitPosition,
    caseMode: caseMode,
    capitalizeAtEnd: capitalizeAtEnd,
    replaceDiacritics: replaceDiacritics,
    separator: separator,
  );

  CharacterPasswordOptions get characterOptions => CharacterPasswordOptions(
    length: characterLength,
    lowercase: characterLower,
    uppercase: characterUpper,
    digits: characterDigits,
    symbols: characterSymbols,
    excludeAmbiguous: characterExcludeAmbiguous,
  );

  bool get canGenerateWords =>
      enabledDictionaries.isNotEmpty &&
      totalWordCount >= minWords &&
      enabledDictionaries.every(
        (dictionary) =>
            dictionary.words.isNotEmpty || dictionary.effectiveWordCount == 0,
      );
  bool get canGenerateCharacters =>
      characterLower || characterUpper || characterDigits || characterSymbols;

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.setString(_themeModeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    notifyListeners();
  }

  Future<void> setAppTheme(String key) async {
    themeKey = AppThemes.byKey(key).key;
    await _prefs.setString(_themeKeyKey, themeKey);
    notifyListeners();
  }

  Future<void> setAccent(String key) async {
    accentKey = AppAccents.byKey(key).key;
    await _prefs.setString(_accentKeyKey, accentKey);
    notifyListeners();
  }

  Future<void> setLocale(Locale value) async {
    locale = value;
    followsSystemLocale = false;
    await _prefs.setString(_localeKey, value.languageCode);
    notifyListeners();
  }

  /// Drops the explicit choice and follows the device language again.
  Future<void> followSystemLocale() async {
    locale = systemLocale();
    followsSystemLocale = true;
    await _prefs.remove(_localeKey);
    notifyListeners();
  }

  Future<void> setMaterialYouEnabled(bool value) async {
    if (value && !materialYouSupported) return;
    if (value) {
      final colors = await _readMaterialYouColors();
      if (colors == null) {
        materialYouSupported = false;
        materialYouEnabled = false;
        notifyListeners();
        return;
      }
      materialYouColors = colors;
    }
    materialYouEnabled = value;
    await _prefs.setBool(_materialYouKey, value);
    notifyListeners();
  }

  Future<void> refreshMaterialYou() async {
    final colors = await _readMaterialYouColors();
    if (colors == null) return;
    materialYouColors = colors;
    materialYouSupported = true;
    notifyListeners();
  }

  Future<void> setCount(String code, int value) async {
    final dictionary = dictionaryFor(code);
    if (dictionary == null) return;
    _counts[code] = value.clamp(0, maxCountFor(code));
    await _prefs.setInt('count_$code', _counts[code]!);
    notifyListeners();
  }

  Future<bool> setDictionaryEnabled(String code, bool enabled) async {
    final dictionary = dictionaryFor(code);
    if (dictionary == null) return false;
    if (enabled) {
      if (enabledDictionaryCodes.contains(code)) return true;
      if (enabledDictionaryCodes.length >= maxEnabledDictionaries) {
        return false;
      }
      if (!await _ensureDictionaryLoaded(code)) return false;
      enabledDictionaryCodes.add(code);
    } else {
      if (!enabledDictionaryCodes.contains(code)) return true;
      if (enabledDictionaryCodes.length <= 1) return false;
      enabledDictionaryCodes.remove(code);
    }
    await _prefs.setStringList(
      _enabledDictionariesKey,
      enabledDictionaryCodes.toList(),
    );
    notifyListeners();
    return true;
  }

  Future<void> setShuffleLanguages(bool value) async {
    shuffleLanguages = value;
    await _prefs.setBool(_shuffleKey, value);
    notifyListeners();
  }

  Future<void> setDigitMode(DigitMode value) async {
    digitMode = value;
    await _prefs.setString(_digitModeKey, value.name);
    notifyListeners();
  }

  Future<void> setDigitPosition(DigitPosition value) async {
    digitPosition = value;
    await _prefs.setString(_digitPositionKey, value.name);
    notifyListeners();
  }

  Future<void> setCaseMode(CaseMode value) async {
    caseMode = value;
    await _prefs.setString(_caseModeKey, value.name);
    notifyListeners();
  }

  Future<void> setCapitalizeAtEnd(bool value) async {
    capitalizeAtEnd = value;
    await _prefs.setBool(_capitalizeAtEndKey, value);
    notifyListeners();
  }

  Future<void> setReplaceDiacritics(bool value) async {
    replaceDiacritics = value;
    await _prefs.setBool(_diacriticsKey, value);
    notifyListeners();
  }

  Future<void> setSeparator(String value) async {
    separator = value;
    await _prefs.setString(_separatorKey, value);
    notifyListeners();
  }

  Future<void> setCharacterLength(int value) async {
    characterLength = value.clamp(minCharacterLength, maxCharacterLength);
    await _prefs.setInt(_characterLengthKey, characterLength);
    notifyListeners();
  }

  Future<void> setCharacterLower(bool value) async {
    characterLower = value;
    await _prefs.setBool(_characterLowerKey, value);
    notifyListeners();
  }

  Future<void> setCharacterUpper(bool value) async {
    characterUpper = value;
    await _prefs.setBool(_characterUpperKey, value);
    notifyListeners();
  }

  Future<void> setCharacterDigits(bool value) async {
    characterDigits = value;
    await _prefs.setBool(_characterDigitsKey, value);
    notifyListeners();
  }

  Future<void> setCharacterSymbols(bool value) async {
    characterSymbols = value;
    await _prefs.setBool(_characterSymbolsKey, value);
    notifyListeners();
  }

  Future<void> setCharacterExcludeAmbiguous(bool value) async {
    characterExcludeAmbiguous = value;
    await _prefs.setBool(_characterAmbiguousKey, value);
    notifyListeners();
  }

  Future<void> resetDefaults() async {
    themeMode = ThemeMode.system;
    themeKey = defaultThemeKey;
    accentKey = defaultAccentKey;
    locale = systemLocale();
    followsSystemLocale = true;
    materialYouEnabled = false;
    enabledDictionaryCodes
      ..clear()
      ..addAll(
        dictionaries
            .where((dictionary) => dictionary.defaultEnabled)
            .map((dictionary) => dictionary.code)
            .take(maxEnabledDictionaries),
      );
    if (enabledDictionaryCodes.isEmpty && dictionaries.isNotEmpty) {
      enabledDictionaryCodes.add(dictionaries.first.code);
    }
    for (final dictionary in dictionaries.where(
      (dictionary) => dictionary.defaultEnabled,
    )) {
      await _ensureDictionaryLoaded(dictionary.code);
    }
    for (final dictionary in dictionaries) {
      _counts[dictionary.code] = dictionary.defaultCount.clamp(
        0,
        maxCountFor(dictionary.code),
      );
    }
    shuffleLanguages = true;
    digitMode = DigitMode.none;
    digitPosition = DigitPosition.end;
    caseMode = CaseMode.lower;
    capitalizeAtEnd = false;
    replaceDiacritics = true;
    separator = defaultSeparator;
    characterLength = defaultCharacterLength;
    characterLower = true;
    characterUpper = true;
    characterDigits = true;
    characterSymbols = true;
    characterExcludeAmbiguous = false;

    await _prefs.setString(_themeModeKey, 'system');
    await _prefs.setString(_themeKeyKey, themeKey);
    await _prefs.setString(_accentKeyKey, accentKey);
    await _prefs.remove(_localeKey);
    await _prefs.setBool(_materialYouKey, false);
    await _prefs.setStringList(
      _enabledDictionariesKey,
      enabledDictionaryCodes.toList(),
    );
    for (final dictionary in dictionaries) {
      await _prefs.setInt(
        'count_${dictionary.code}',
        _counts[dictionary.code]!,
      );
    }
    await _prefs.setBool(_shuffleKey, shuffleLanguages);
    await _prefs.setString(_digitModeKey, digitMode.name);
    await _prefs.setString(_digitPositionKey, digitPosition.name);
    await _prefs.setString(_caseModeKey, caseMode.name);
    await _prefs.setBool(_capitalizeAtEndKey, capitalizeAtEnd);
    await _prefs.setBool(_diacriticsKey, replaceDiacritics);
    await _prefs.setString(_separatorKey, separator);
    await _prefs.setInt(_characterLengthKey, characterLength);
    await _prefs.setBool(_characterLowerKey, characterLower);
    await _prefs.setBool(_characterUpperKey, characterUpper);
    await _prefs.setBool(_characterDigitsKey, characterDigits);
    await _prefs.setBool(_characterSymbolsKey, characterSymbols);
    await _prefs.setBool(_characterAmbiguousKey, characterExcludeAmbiguous);
    notifyListeners();
  }

  Future<MaterialYouColors?> _readMaterialYouColors() async {
    try {
      final palette = await _native.materialYouColors().timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => null,
      );
      if (palette == null) return null;
      return MaterialYouColors(palette);
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && materialYouEnabled) {
      unawaited(refreshMaterialYou());
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (!followsSystemLocale) return;
    final next = resolveLocale(locales ?? PlatformDispatcher.instance.locales);
    if (next == locale) return;
    locale = next;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static DigitMode _digitModeFrom(String? value) => switch (value) {
    'oneAtEnd' || 'one' => DigitMode.one,
    'perWord' => DigitMode.perWord,
    _ => DigitMode.none,
  };

  static DigitPosition _digitPositionFrom(String? value) => switch (value) {
    'start' => DigitPosition.start,
    _ => DigitPosition.end,
  };

  static CaseMode _caseModeFrom(String? value) => switch (value) {
    'capitalize' => CaseMode.capitalize,
    'upper' => CaseMode.upper,
    _ => CaseMode.lower,
  };
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope is missing in the widget tree.');
    return scope!.notifier!;
  }
}
