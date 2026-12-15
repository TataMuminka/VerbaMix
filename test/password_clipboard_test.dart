import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/shared/utils/password_clipboard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PasswordClipboard.channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
  });

  testWidgets('copy passes the password to the host as sensitive', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PasswordClipboard.channel, (call) async {
          calls.add(call);
          return null;
        });

    await PasswordClipboard.copy('kawa-kot-okno');

    expect(calls, hasLength(1));
    expect(calls.single.method, 'copySensitive');
    expect(calls.single.arguments, {'text': 'kawa-kot-okno'});
  });

  testWidgets('copy falls back when the host rejects the call', (tester) async {
    final platformCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PasswordClipboard.channel, (call) async {
          throw PlatformException(code: 'unavailable');
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call);
          return null;
        });

    await PasswordClipboard.copy('abc');

    expect(platformCalls.single.method, 'Clipboard.setData');
    expect(platformCalls.single.arguments, {'text': 'abc'});
  });

  testWidgets('the host channel name matches the Android bridge', (
    tester,
  ) async {
    expect(PasswordClipboard.channelName, 'pl.verbamix.app/native_bridge');
    expect(PasswordClipboard.clearAfter, const Duration(minutes: 1));
  });
}
