import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> _lines(String content) => content
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled dictionaries have valid metadata', () async {
    final raw = await rootBundle.loadString('assets/wordlists/index.json');
    final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    expect(entries, hasLength(8));

    for (final entry in entries) {
      final code = entry['code'] as String;
      final base = _lines(
        await rootBundle.loadString(entry['asset'] as String),
      );

      expect(entry.containsKey('profanity_asset'), isFalse, reason: code);
      expect(entry.containsKey('profanity_count'), isFalse, reason: code);
      expect(base, hasLength(entry['word_count']), reason: '$code word_count');
      expect(base.toSet(), hasLength(base.length), reason: '$code duplicates');
      expect(base, orderedEquals([...base]..sort()), reason: '$code sorted');
    }
  });

  test('bundled dictionary license files are present', () async {
    for (final code in ['pl', 'en', 'th', 'es', 'de', 'fr', 'nl', 'pt']) {
      final license = await rootBundle.loadString(
        'assets/wordlists/LICENSE-$code.txt',
      );
      expect(license, isNotEmpty, reason: code);
    }
  });
}
