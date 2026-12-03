import 'package:characters/characters.dart';

class PasswordStats {
  const PasswordStats({required this.characters});

  final int characters;
}

/// Counts extended grapheme clusters, i.e. the characters a user actually sees.
/// This is exact for combining marks, emoji sequences, flags, and the scripts
/// bundled in this app.
PasswordStats analyzePassword(String password) =>
    PasswordStats(characters: password.characters.length);
