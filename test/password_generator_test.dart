import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/shared/utils/password_generator.dart';

void main() {
  const polish = ['dom', 'kot', 'las', 'rzeka', 'chleb', 'oko'];
  const english = ['apple', 'stone', 'river', 'bread', 'light', 'house'];

  WordPasswordOptions options({
    int pl = 2,
    int en = 1,
    bool shuffle = true,
    DigitMode digits = DigitMode.none,
    DigitPosition digitPosition = DigitPosition.end,
    CaseMode caseMode = CaseMode.lower,
    bool capitalizeAtEnd = false,
    bool diacritics = false,
    String separator = '-',
    List<String>? polishWords,
    List<String>? englishWords,
  }) => WordPasswordOptions(
    selections: [
      DictionarySelection(
        code: 'pl',
        words: polishWords ?? polish,
        count: pl,
        stripDiacritics: true,
      ),
      DictionarySelection(
        code: 'en',
        words: englishWords ?? english,
        count: en,
      ),
    ],
    shuffleLanguages: shuffle,
    digitMode: digits,
    digitPosition: digitPosition,
    caseMode: caseMode,
    capitalizeAtEnd: capitalizeAtEnd,
    replaceDiacritics: diacritics,
    separator: separator,
  );

  test('generates the requested number of words', () {
    final result = PasswordGenerator.generateWords(
      options: options(),
      random: Random(42),
    );
    final words = result.password.split('-');
    expect(words, hasLength(3));
    expect(words.toSet(), hasLength(3));
    expect(result.entropyBits, closeTo(3 * (log(6) / ln2), 1e-9));
  });

  test('does not repeat words inside one password', () {
    final result = PasswordGenerator.generateWords(
      options: options(pl: 3, en: 3),
      random: Random(7),
    );
    final words = result.password.split('-');
    expect(words, hasLength(6));
    expect(words.toSet(), hasLength(6));
  });

  test('can add one digit at the end', () {
    final result = PasswordGenerator.generateWords(
      options: options(digits: DigitMode.one),
      random: Random(9),
    );
    expect(result.password, matches(RegExp(r'.*\d$')));
    expect(
      result.entropyBits,
      closeTo(3 * (log(6) / ln2) + log(10) / ln2, 1e-9),
    );
  });

  test('can put one digit at the beginning', () {
    final result = PasswordGenerator.generateWords(
      options: options(
        digits: DigitMode.one,
        digitPosition: DigitPosition.start,
      ),
      random: Random(10),
    );
    expect(result.password, matches(RegExp(r'^\d.*')));
  });

  test('can put a digit at the beginning of each word', () {
    final result = PasswordGenerator.generateWords(
      options: options(
        digits: DigitMode.perWord,
        digitPosition: DigitPosition.start,
      ),
      random: Random(12),
    );
    for (final word in result.password.split('-')) {
      expect(word, matches(RegExp(r'^\d.*')));
    }
  });

  test('can add a digit per word', () {
    final result = PasswordGenerator.generateWords(
      options: options(digits: DigitMode.perWord),
      random: Random(11),
    );
    final words = result.password.split('-');
    expect(words, hasLength(3));
    for (final word in words) {
      expect(word, matches(RegExp(r'.*\d$')));
    }
    expect(
      result.entropyBits,
      closeTo(3 * (log(6) / ln2) + 3 * (log(10) / ln2), 1e-9),
    );
  });

  test('applies capitalization and uppercase modes', () {
    final capitalized = PasswordGenerator.generateWords(
      options: options(caseMode: CaseMode.capitalize),
      random: Random(13),
    );
    for (final word in capitalized.password.split('-')) {
      expect(word[0], word[0].toUpperCase());
      expect(word.substring(1), word.substring(1).toLowerCase());
    }

    final uppercase = PasswordGenerator.generateWords(
      options: options(caseMode: CaseMode.upper),
      random: Random(13),
    );
    expect(uppercase.password, uppercase.password.toUpperCase());
  });

  test('can place the capital letter at the end of each word', () {
    final result = PasswordGenerator.generateWords(
      options: options(caseMode: CaseMode.capitalize, capitalizeAtEnd: true),
      random: Random(17),
    );
    for (final word in result.password.split('-')) {
      expect(
        word.substring(word.length - 1),
        word.substring(word.length - 1).toUpperCase(),
      );
      expect(
        word.substring(0, word.length - 1),
        word.substring(0, word.length - 1).toLowerCase(),
      );
    }
  });

  test('replaces Polish diacritics when requested', () {
    final result = PasswordGenerator.generateWords(
      options: options(
        pl: 1,
        en: 0,
        shuffle: false,
        diacritics: true,
        separator: '',
        polishWords: const ['ąćęłńóśźż'],
      ),
      random: Random(1),
    );
    expect(result.password, 'acelnoszz');
  });

  test('character generator respects length and selected pools', () {
    const symbols = r'!@#$%^&*()-_=+[]{};:,.?/|~';
    final result = PasswordGenerator.generateCharacters(
      options: const CharacterPasswordOptions(
        length: 12,
        lowercase: true,
        uppercase: true,
        digits: true,
        symbols: true,
        excludeAmbiguous: false,
      ),
      random: Random(21),
    );
    expect(result.password, hasLength(12));
    expect(result.poolSize, 26 + 26 + 10 + symbols.length);
    expect(
      result.entropyBits,
      closeTo(12 * (log(result.poolSize) / ln2), 1e-9),
    );
    expect(result.password, matches(RegExp(r'[a-z]')));
    expect(result.password, matches(RegExp(r'[A-Z]')));
    expect(result.password, matches(RegExp(r'[0-9]')));
  });

  test('excludes ambiguous characters when requested', () {
    final result = PasswordGenerator.generateCharacters(
      options: const CharacterPasswordOptions(
        length: 32,
        lowercase: true,
        uppercase: true,
        digits: true,
        symbols: false,
        excludeAmbiguous: true,
      ),
      random: Random(22),
    );
    for (final char in result.password.split('')) {
      expect('0O1lI|'.contains(char), isFalse);
    }
  });
}
