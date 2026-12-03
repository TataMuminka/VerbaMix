import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/data/word_dictionary.dart';
import 'package:verbamix/features/settings/dictionary_groups.dart';

void main() {
  const dictionaries = [
    WordDictionary(
      code: 'pl',
      nameKey: 'wordlist_pl',
      words: ['dom'],
      defaultCount: 1,
    ),
    WordDictionary(
      code: 'en',
      nameKey: 'wordlist_en',
      words: ['house'],
      defaultCount: 1,
    ),
    WordDictionary(
      code: 'th',
      nameKey: 'wordlist_th',
      words: ['บ้าน'],
      defaultCount: 1,
    ),
    WordDictionary(
      code: 'es',
      nameKey: 'wordlist_es',
      words: ['casa'],
      defaultCount: 1,
    ),
  ];

  test('groups enabled dictionaries as active and the rest as inactive', () {
    final groups = groupDictionaries(
      dictionaries,
      (code) => code == 'pl' || code == 'th',
    );
    expect(groups.active.map((d) => d.code), ['pl', 'th']);
    expect(groups.inactive.map((d) => d.code), ['en', 'es']);
  });

  test('keeps all dictionaries in one of the groups', () {
    final groups = groupDictionaries(dictionaries, (_) => false);
    expect(groups.active, isEmpty);
    expect(groups.inactive, hasLength(dictionaries.length));
  });
}
