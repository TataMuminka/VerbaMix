import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/data/word_dictionary.dart';
import 'package:verbamix/shared/utils/manual_password.dart';

const _dictionary = WordDictionary(
  code: 'pl',
  nameKey: 'wordlist_pl',
  words: ['dom', 'kot', 'żółw'],
  defaultCount: 1,
  wordCount: 7776,
);

ManualPasswordEstimator get _estimator =>
    ManualPasswordEstimator(const [_dictionary]);

void main() {
  test('empty passphrase has zero entropy', () {
    expect(_estimator.estimate('').entropyBits, 0);
  });

  test('known dictionary words use their dictionary space', () {
    final estimate = _estimator.estimate('dom-kot').entropyBits;
    expect(estimate, closeTo(2 * log(7776) / ln2, 9));
  });

  test('custom words use a conservative word-list estimate', () {
    final estimate = _estimator.estimate('mojehaslo').entropyBits;
    expect(estimate, closeTo(16.61, 0.01));
  });

  test('matching is case-insensitive and diacritic-insensitive', () {
    expect(_estimator.estimate('DOM').entropyBits, closeTo(log(7776) / ln2, 9));
    expect(
      _estimator.estimate('zolw').entropyBits,
      closeTo(log(7776) / ln2, 9),
    );
  });

  test('digit-only tokens use the digit space', () {
    expect(
      _estimator.estimate('1234').entropyBits,
      closeTo(4 * log(10) / ln2, 9),
    );
  });

  test('search ranks exact and prefix matches before substrings', () {
    const dictionary = WordDictionary(
      code: 'pl',
      nameKey: 'wordlist_pl',
      words: ['bezdomna', 'dom', 'domowy', 'kot'],
      defaultCount: 1,
    );
    final results = searchManualWords(
      dictionaries: const [dictionary],
      query: 'dom',
    );
    expect(results.map((result) => result.word).toList(), [
      'dom',
      'domowy',
      'bezdomna',
    ]);
  });

  test('search folds Polish diacritics', () {
    const dictionary = WordDictionary(
      code: 'pl',
      nameKey: 'wordlist_pl',
      words: ['żółw', 'zamek'],
      defaultCount: 1,
    );
    final results = searchManualWords(
      dictionaries: const [dictionary],
      query: 'zolw',
    );
    expect(results.map((result) => result.word).toList(), ['żółw']);
  });
}
