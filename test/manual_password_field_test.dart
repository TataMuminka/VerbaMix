import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/features/words/manual_password_field.dart';

void main() {
  testWidgets('the passphrase field keeps the keyboard out of the password', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ManualPasswordField(
            controller: controller,
            onChanged: (_) {},
            onClear: () {},
            label: 'Twoje hasło',
            hint: 'Wpisz słowa',
            clearTooltip: 'Wyczyść',
            isEmpty: true,
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    expect(field.enableIMEPersonalizedLearning, isFalse);
    expect(field.obscureText, isFalse);
  });

  testWidgets('the clear action appears only when there is text', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    Widget build({required bool empty}) => MaterialApp(
      home: Scaffold(
        body: ManualPasswordField(
          controller: controller,
          onChanged: (_) {},
          onClear: () {},
          label: 'Twoje hasło',
          hint: 'Wpisz słowa',
          clearTooltip: 'Wyczyść',
          isEmpty: empty,
        ),
      ),
    );

    await tester.pumpWidget(build(empty: true));
    expect(find.byIcon(Icons.close), findsNothing);

    await tester.pumpWidget(build(empty: false));
    expect(find.byIcon(Icons.close), findsOneWidget);
  });
}
