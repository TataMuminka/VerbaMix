import 'package:flutter/services.dart';

/// Small, privacy-preserving bridge to the Android host.
///
/// The only thing we ask the host for is the Material You tonal palette.
/// No analytics, no identifiers, no network.
class NativeBridge {
  NativeBridge({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('pl.verbamix.app/native_bridge');

  final MethodChannel _channel;

  Future<List<int>?> materialYouColors() async {
    final raw = await _channel.invokeMethod<List<Object?>>(
      'getMaterialYouColors',
    );
    if (raw == null || raw.length != 65) return null;
    return [
      for (final value in raw)
        if (value is num) value.toInt() & 0xFFFFFFFF else 0,
    ];
  }
}
