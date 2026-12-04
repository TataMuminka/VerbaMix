import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/app/app_state.dart';

void main() {
  group('AppState.resolveLocale', () {
    test('falls back to English for an unsupported device language', () {
      expect(AppState.resolveLocale(const [Locale('de')]), const Locale('en'));
      expect(
        AppState.resolveLocale(const [Locale('ja', 'JP')]),
        const Locale('en'),
      );
      expect(
        AppState.resolveLocale(const [Locale('pt', 'BR')]),
        const Locale('en'),
      );
    });

    test('keeps Polish when the device asks for Polish', () {
      expect(AppState.resolveLocale(const [Locale('pl')]), const Locale('pl'));
      expect(
        AppState.resolveLocale(const [Locale('pl', 'PL')]),
        const Locale('pl'),
      );
    });

    test('takes the first supported language from the device list', () {
      expect(
        AppState.resolveLocale(const [Locale('de'), Locale('pl')]),
        const Locale('pl'),
      );
      expect(
        AppState.resolveLocale(const [Locale('en', 'GB'), Locale('pl')]),
        const Locale('en'),
      );
    });

    test('ignores case in the language code', () {
      expect(AppState.resolveLocale(const [Locale('PL')]), const Locale('pl'));
    });

    test('falls back to English for an empty device list', () {
      expect(AppState.resolveLocale(const []), const Locale('en'));
    });
  });

  group('AppState.storedLocale', () {
    test('returns the language saved from Settings', () {
      expect(AppState.storedLocale('pl'), const Locale('pl'));
      expect(AppState.storedLocale('en'), const Locale('en'));
    });

    test('returns null when nothing is saved', () {
      expect(AppState.storedLocale(null), isNull);
      expect(AppState.storedLocale(''), isNull);
    });

    test('returns null for a language that is no longer shipped', () {
      // A stale value must not pin the UI; the app follows the device again.
      expect(AppState.storedLocale('fr'), isNull);
    });

    test('ignores case in the stored value', () {
      expect(AppState.storedLocale('PL'), const Locale('pl'));
    });
  });

  group('supported locales', () {
    test('list the English fallback first', () {
      expect(AppState.supportedLocales.first, AppState.fallbackLocale);
      expect(AppState.fallbackLocale, const Locale('en'));
    });

    test('contain both shipped translations', () {
      expect(
        AppState.supportedLocales,
        containsAll(const [Locale('en'), Locale('pl')]),
      );
    });
  });
}
