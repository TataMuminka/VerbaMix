import 'dart:math';

enum DigitMode { none, one, perWord }

enum DigitPosition { start, end }

enum CaseMode { lower, capitalize, upper }

class DictionarySelection {
  const DictionarySelection({
    required this.code,
    required this.words,
    required this.count,
    this.stripDiacritics = false,
  });

  final String code;
  final List<String> words;
  final int count;
  final bool stripDiacritics;
}

class WordPasswordOptions {
  const WordPasswordOptions({
    required this.selections,
    required this.shuffleLanguages,
    required this.digitMode,
    this.digitPosition = DigitPosition.end,
    required this.caseMode,
    this.capitalizeAtEnd = false,
    required this.replaceDiacritics,
    required this.separator,
  });

  final List<DictionarySelection> selections;
  final bool shuffleLanguages;
  final DigitMode digitMode;
  final DigitPosition digitPosition;
  final CaseMode caseMode;
  final bool capitalizeAtEnd;
  final bool replaceDiacritics;
  final String separator;

  int get totalWords =>
      selections.fold(0, (total, selection) => total + selection.count);
}

class WordPasswordResult {
  const WordPasswordResult({required this.password, required this.entropyBits});

  final String password;
  final double entropyBits;
}

class CharacterPasswordOptions {
  const CharacterPasswordOptions({
    required this.length,
    required this.lowercase,
    required this.uppercase,
    required this.digits,
    required this.symbols,
    required this.excludeAmbiguous,
  });

  final int length;
  final bool lowercase;
  final bool uppercase;
  final bool digits;
  final bool symbols;
  final bool excludeAmbiguous;
}

class CharacterPasswordResult {
  const CharacterPasswordResult({
    required this.password,
    required this.entropyBits,
    required this.poolSize,
  });

  final String password;
  final double entropyBits;
  final int poolSize;
}

class PasswordGenerator {
  PasswordGenerator._();

  static const _lower = 'abcdefghijklmnopqrstuvwxyz';
  static const _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _digits = '0123456789';
  static const _symbols = r'!@#$%^&*()-_=+[]{};:,.?/|~';
  static const _ambiguous = '0O1lI|';

  static const _diacritics = <String, String>{
    'ą': 'a',
    'ć': 'c',
    'ę': 'e',
    'ł': 'l',
    'ń': 'n',
    'ó': 'o',
    'ś': 's',
    'ź': 'z',
    'ż': 'z',
    'Ą': 'A',
    'Ć': 'C',
    'Ę': 'E',
    'Ł': 'L',
    'Ń': 'N',
    'Ó': 'O',
    'Ś': 'S',
    'Ź': 'Z',
    'Ż': 'Z',
  };

  static WordPasswordResult generateWords({
    required WordPasswordOptions options,
    Random? random,
  }) {
    if (options.totalWords < 1) {
      throw ArgumentError('At least one word is required.');
    }
    for (final selection in options.selections) {
      if (selection.count > selection.words.length) {
        throw ArgumentError(
          'Not enough words in dictionary ${selection.code}.',
        );
      }
    }

    final rnd = random ?? Random.secure();
    final picked = <_PickedWord>[
      for (final selection in options.selections)
        for (final word in _pickUnique(selection.words, selection.count, rnd))
          _PickedWord(word, stripDiacritics: selection.stripDiacritics),
    ];

    if (options.shuffleLanguages) {
      picked.shuffle(rnd);
    }

    final transformed = [
      for (final item in picked)
        applyCase(
          options.replaceDiacritics && item.stripDiacritics
              ? _stripDiacritics(item.word)
              : item.word,
          options.caseMode,
          capitalizeAtEnd: options.capitalizeAtEnd,
        ),
    ];

    final withDigits = switch (options.digitMode) {
      DigitMode.none => transformed,
      DigitMode.one => transformed,
      DigitMode.perWord => [
        for (final word in transformed)
          options.digitPosition == DigitPosition.start
              ? '${rnd.nextInt(10)}$word'
              : '$word${rnd.nextInt(10)}',
      ],
    };

    var password = withDigits.join(options.separator);
    if (options.digitMode == DigitMode.one) {
      final digit = '${rnd.nextInt(10)}';
      password = options.digitPosition == DigitPosition.start
          ? '$digit$password'
          : '$password$digit';
    }

    return WordPasswordResult(
      password: password,
      entropyBits: _wordEntropy(options),
    );
  }

  static CharacterPasswordResult generateCharacters({
    required CharacterPasswordOptions options,
    Random? random,
  }) {
    final pools = <String>[
      if (options.lowercase) _pool(_lower, options.excludeAmbiguous),
      if (options.uppercase) _pool(_upper, options.excludeAmbiguous),
      if (options.digits) _pool(_digits, options.excludeAmbiguous),
      if (options.symbols) _pool(_symbols, options.excludeAmbiguous),
    ];

    if (pools.isEmpty) {
      throw ArgumentError('At least one character set is required.');
    }

    final combined = pools.join();
    final rnd = random ?? Random.secure();
    final chars = <String>[
      for (final pool in pools) pool[rnd.nextInt(pool.length)],
    ];
    while (chars.length < options.length) {
      chars.add(combined[rnd.nextInt(combined.length)]);
    }
    chars.shuffle(rnd);

    final entropy = options.length * (log(combined.length) / ln2);
    return CharacterPasswordResult(
      password: chars.join(),
      entropyBits: entropy,
      poolSize: combined.length,
    );
  }

  static List<String> _pickUnique(List<String> source, int count, Random rnd) {
    if (count == 0) return const [];
    final indexes = <int>{};
    while (indexes.length < count) {
      indexes.add(rnd.nextInt(source.length));
    }
    return [for (final index in indexes) source[index]];
  }

  static String _pool(String source, bool excludeAmbiguous) {
    if (!excludeAmbiguous) return source;
    return source.split('').where((char) => !_ambiguous.contains(char)).join();
  }

  static String _stripDiacritics(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_diacritics[char] ?? char);
    }
    return buffer.toString();
  }

  static String applyCase(
    String word,
    CaseMode mode, {
    required bool capitalizeAtEnd,
  }) {
    if (word.isEmpty) return word;
    return switch (mode) {
      CaseMode.lower => word.toLowerCase(),
      CaseMode.upper => word.toUpperCase(),
      CaseMode.capitalize =>
        capitalizeAtEnd
            ? '${word.substring(0, word.length - 1).toLowerCase()}'
                  '${word.substring(word.length - 1).toUpperCase()}'
            : '${word.substring(0, 1).toUpperCase()}'
                  '${word.substring(1).toLowerCase()}',
    };
  }

  static double _wordEntropy(WordPasswordOptions options) {
    var bits = 0.0;
    for (final selection in options.selections) {
      if (selection.count > 0) {
        bits += selection.count * (log(selection.words.length) / ln2);
      }
    }
    switch (options.digitMode) {
      case DigitMode.none:
        break;
      case DigitMode.one:
        bits += log(10) / ln2;
      case DigitMode.perWord:
        bits += options.totalWords * (log(10) / ln2);
    }
    return bits;
  }
}

class _PickedWord {
  const _PickedWord(this.word, {required this.stripDiacritics});

  final String word;
  final bool stripDiacritics;
}
