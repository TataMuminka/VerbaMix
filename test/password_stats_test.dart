import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/shared/utils/password_stats.dart';

void main() {
  test('empty password has zero characters', () {
    expect(analyzePassword('').characters, 0);
  });

  test('counts ASCII characters', () {
    expect(analyzePassword('abc123').characters, 6);
  });

  test('counts Polish, Thai, and emoji grapheme clusters', () {
    expect(analyzePassword('ąćę').characters, 3);
    expect(analyzePassword('ไทย').characters, 3);
    expect(analyzePassword('🔐').characters, 1);
    expect(analyzePassword('กิ').characters, 1);
  });

  test('counts combining marks, flags, and joined emoji as one character', () {
    expect(analyzePassword('e\u0301').characters, 1);
    expect(analyzePassword('a\u0301b').characters, 2);
    expect(analyzePassword('🇵🇱').characters, 1);
    expect(analyzePassword('👨‍👩‍👧‍👦').characters, 1);
  });

  test('counts separator and word-password characters', () {
    expect(analyzePassword('3dom-kot7-8').characters, 11);
  });
}
