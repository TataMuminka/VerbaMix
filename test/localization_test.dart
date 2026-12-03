import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('About app name follows the selected language', () async {
    for (final code in ['pl', 'en']) {
      final raw = await rootBundle.loadString('assets/translations/$code.json');
      final translations = jsonDecode(raw) as Map<String, dynamic>;
      expect(
        translations['app_name_full'],
        translations['app_name'],
        reason: code,
      );
      expect(
        translations['about_description'],
        contains(translations['app_name'] as String),
        reason: code,
      );
    }
  });
}
