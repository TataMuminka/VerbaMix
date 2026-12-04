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

  group('AppState.initialLocale', () {
    test('uses the language stored from Settings', () {
      expect(AppState.initialLocale('pl'), const Locale('pl'));
      expect(AppState.initialLocale('en'), const Locale('en'));
    });

    test('ignores an unsupported stored value', () {
      // A locale that is no longer shipped must not pin the UI.
      expect(AppState.initialLocale('fr'), AppState.systemLocale());
    });

    test('falls back to the device language when nothing is stored', () {
      expect(AppState.initialLocale(null), AppState.systemLocale());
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
