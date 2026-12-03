import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/data/word_dictionary.dart';

void main() {
  const dictionary = WordDictionary(
    code: 'pl',
    nameKey: 'wordlist_pl',
    words: ['dom', 'kot'],
    defaultCount: 2,
    stripDiacritics: true,
  );

  test('exposes bundled words and their count', () {
    expect(dictionary.words, ['dom', 'kot']);
    expect(dictionary.effectiveWordCount, 2);
  });

  test('metadata can describe a dictionary before its words are loaded', () {
    const lazy = WordDictionary(
      code: 'de',
      nameKey: 'wordlist_de',
      words: [],
      asset: 'assets/wordlists/de.txt',
      wordCount: 7620,
      defaultCount: 2,
    );
    expect(lazy.effectiveWordCount, 7620);

    final loaded = lazy.copyWithWords(['haus', 'baum']);
    expect(loaded.words, ['haus', 'baum']);
    expect(loaded.asset, 'assets/wordlists/de.txt');
    expect(loaded.effectiveWordCount, 7620);
  });
}
