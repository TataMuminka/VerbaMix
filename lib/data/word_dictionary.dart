class WordDictionary {
  const WordDictionary({
    required this.code,
    required this.nameKey,
    required this.words,
    required this.defaultCount,
    this.asset = '',
    this.wordCount = 0,
    this.stripDiacritics = false,
    this.defaultEnabled = true,
  });

  final String code;
  final String nameKey;
  final List<String> words;
  final String asset;
  final int wordCount;
  final int defaultCount;
  final bool stripDiacritics;
  final bool defaultEnabled;

  int get effectiveWordCount => wordCount > 0 ? wordCount : words.length;

  WordDictionary copyWithWords(List<String> value) => WordDictionary(
    code: code,
    nameKey: nameKey,
    words: value,
    asset: asset,
    wordCount: wordCount,
    defaultCount: defaultCount,
    stripDiacritics: stripDiacritics,
    defaultEnabled: defaultEnabled,
  );
}
