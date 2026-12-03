import '../../data/word_dictionary.dart';

class DictionaryGroups {
  const DictionaryGroups({required this.active, required this.inactive});

  final List<WordDictionary> active;
  final List<WordDictionary> inactive;
}

DictionaryGroups groupDictionaries(
  List<WordDictionary> dictionaries,
  bool Function(String code) isEnabled,
) {
  final active = <WordDictionary>[];
  final inactive = <WordDictionary>[];
  for (final dictionary in dictionaries) {
    (isEnabled(dictionary.code) ? active : inactive).add(dictionary);
  }
  return DictionaryGroups(active: active, inactive: inactive);
}
