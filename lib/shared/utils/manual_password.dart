import 'dart:math';

import 'package:characters/characters.dart';

import '../../data/word_dictionary.dart';

class ManualPasswordEstimate {
  const ManualPasswordEstimate({required this.entropyBits});

  final double entropyBits;
}

/// Conservative, transparent estimate for a hand-written passphrase.
///
/// Dictionary words contribute their dictionary space. Custom words contribute
/// the space of a 100,000-word list. The result is capped by a character-space
/// estimate so long but predictable phrases are not overestimated.
class ManualPasswordEstimator {
  ManualPasswordEstimator(List<WordDictionary> dictionaries) {
    for (final dictionary in dictionaries) {
      for (final word in dictionary.words) {
        final folded = foldForSearch(word);
        final size = dictionary.effectiveWordCount;
        final current = _wordSizes[folded];
        if (current == null || size > current) {
          _wordSizes[folded] = size;
        }
      }
    }
  }

  static final _tokenSplit = RegExp(r'[^a-zA-Z0-9\u00C0-\u024F\u0E00-\u0E7F]+');
  static final _digitsOnly = RegExp(r'^[0-9]+$');
  static final _lower = RegExp(r'[a-z]');
  static final _upper = RegExp(r'[A-Z]');
  static final _digit = RegExp(r'[0-9]');
  static final _symbol = RegExp(r'[^a-zA-Z0-9\u00C0-\u024F\u0E00-\u0E7F]');
  static final _nonAscii = RegExp(r'[^\x00-\x7F]');
  static const _customWordBits = 16.61; // log2(100000), rounded.

  final Map<String, int> _wordSizes = {};

  ManualPasswordEstimate estimate(String password) {
    if (password.isEmpty) return const ManualPasswordEstimate(entropyBits: 0);

    var wordBits = 0.0;
    for (final token in password.split(_tokenSplit)) {
      if (token.isEmpty) continue;
      if (_digitsOnly.hasMatch(token)) {
        wordBits += token.length * (log(10) / ln2);
        continue;
      }
      final dictionarySize = _wordSizes[foldForSearch(token)];
      if (dictionarySize != null && dictionarySize > 1) {
        wordBits += log(dictionarySize) / ln2;
      } else {
        wordBits += _customWordBits;
      }
    }

    if (wordBits == 0) return const ManualPasswordEstimate(entropyBits: 0);
    return ManualPasswordEstimate(
      entropyBits: min(wordBits, _characterEntropy(password)),
    );
  }

  double _characterEntropy(String password) {
    var pool = 0;
    if (_lower.hasMatch(password)) pool += 26;
    if (_upper.hasMatch(password)) pool += 26;
    if (_digit.hasMatch(password)) pool += 10;
    if (_symbol.hasMatch(password)) pool += 32;
    if (_nonAscii.hasMatch(password)) pool += 96;
    if (pool < 2) return 0;
    return password.characters.length * (log(pool) / ln2);
  }
}

class ManualWordSearchResult {
  const ManualWordSearchResult({required this.dictionary, required this.word});

  final WordDictionary dictionary;
  final String word;
}

/// Searches active dictionaries with exact matches first, then prefix matches,
/// then substring matches. Diacritics are folded for the search.
List<ManualWordSearchResult> searchManualWords({
  required List<WordDictionary> dictionaries,
  required String query,
  int limit = 50,
}) {
  final needle = foldForSearch(query.trim());
  if (needle.isEmpty) return const [];
  final matches = <({int score, int order, ManualWordSearchResult result})>[];
  var order = 0;
  for (final dictionary in dictionaries) {
    for (final word in dictionary.words) {
      final folded = foldForSearch(word);
      final index = folded.indexOf(needle);
      if (index < 0) continue;
      final score = folded == needle
          ? 0
          : index == 0
          ? 1
          : 2;
      matches.add((
        score: score,
        order: order++,
        result: ManualWordSearchResult(dictionary: dictionary, word: word),
      ));
    }
  }
  matches.sort((a, b) {
    final byScore = a.score.compareTo(b.score);
    return byScore != 0 ? byScore : a.order.compareTo(b.order);
  });
  return [for (final match in matches.take(limit)) match.result];
}

String foldForSearch(String value) {
  final buffer = StringBuffer();
  for (final rune in value.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_searchFolds[char] ?? char);
  }
  return buffer.toString();
}

const _searchFolds = <String, String>{
  'ą': 'a',
  'ć': 'c',
  'ę': 'e',
  'ł': 'l',
  'ń': 'n',
  'ó': 'o',
  'ś': 's',
  'ź': 'z',
  'ż': 'z',
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'æ': 'ae',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ø': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'ñ': 'n',
  'ç': 'c',
  'œ': 'oe',
  'ß': 'ss',
};
