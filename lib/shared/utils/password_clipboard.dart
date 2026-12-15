import 'dart:async';

import 'package:flutter/services.dart';

/// Copies generated passwords through the Android host instead of the plain
/// Flutter clipboard.
///
/// The host marks the clip as sensitive, so Android 13+ hides its preview in
/// the clipboard overlay, and wipes it a minute later unless the user copied
/// something else in the meantime. On hosts without the channel (tests,
/// desktop) it falls back to the regular clipboard so copying never breaks.
class PasswordClipboard {
  PasswordClipboard._();

  static const channelName = 'pl.verbamix.app/native_bridge';
  static const channel = MethodChannel(channelName);

  /// How long the host keeps the password in the clipboard.
  static const clearAfter = Duration(minutes: 1);

  /// The host answers immediately; a silent host must not block the screen.
  static const _hostTimeout = Duration(seconds: 2);

  static Future<void> copy(String text) async {
    try {
      await channel
          .invokeMethod<void>('copySensitive', {'text': text})
          .timeout(_hostTimeout);
    } on MissingPluginException {
      await _fallback(text);
    } on PlatformException {
      await _fallback(text);
    } on TimeoutException {
      await _fallback(text);
    }
  }

  static Future<void> _fallback(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on MissingPluginException {
      // Best effort: a host without a clipboard must not break the screen.
    }
  }
}
