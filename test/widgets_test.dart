import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbamix/app/theme.dart';
import 'package:verbamix/shared/widgets/choice_wrap.dart';
import 'package:verbamix/shared/widgets/compact_action_button.dart';
import 'package:verbamix/shared/widgets/compact_choice_row.dart';
import 'package:verbamix/shared/utils/password_generator.dart';
import 'package:verbamix/shared/widgets/dialog_actions.dart';
import 'package:verbamix/shared/widgets/common.dart';
import 'package:verbamix/shared/widgets/low_entropy_warning.dart';

void main() {
  testWidgets('CompactChoiceRow keeps options in one row and reports taps', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompactChoiceRow<String>(
            selected: 'a',
            onSelected: (value) => selected = value,
            options: const [
              ChoiceOption(value: 'a', label: 'Brak'),
              ChoiceOption(value: 'b', label: 'Jedna cyfra'),
              ChoiceOption(value: 'c', label: 'Przy każdym słowie'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Brak'), findsOneWidget);
    expect(find.text('Jedna cyfra'), findsOneWidget);
    expect(find.text('Przy każdym słowie'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Przy każdym słowie'));
    await tester.pump();
    expect(selected, 'c');
  });

  testWidgets('DialogActionsRow keeps both dialog actions visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Tytuł'),
                    content: const Text('Treść'),
                    actions: [
                      DialogActionsRow(
                        secondary: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Anuluj'),
                        ),
                        primary: FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Zapisz'),
                        ),
                      ),
                    ],
                  ),
                ),
                child: const Text('otwórz'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('otwórz'));
    await tester.pumpAndSettle();

    expect(find.text('Anuluj'), findsOneWidget);
    expect(find.text('Zapisz'), findsOneWidget);
    expect(tester.getSize(find.text('Anuluj')).width, greaterThan(0));
    expect(tester.getSize(find.text('Zapisz')).width, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('CompactChoiceRow keeps case options on one line', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompactChoiceRow<CaseMode>(
            selected: CaseMode.lower,
            onSelected: (_) {},
            options: const [
              ChoiceOption(value: CaseMode.lower, label: 'małe'),
              ChoiceOption(value: CaseMode.capitalize, label: 'Wielka litera'),
              ChoiceOption(value: CaseMode.upper, label: 'WIELKIE'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('małe'), findsOneWidget);
    expect(find.text('Wielka litera'), findsOneWidget);
    expect(find.text('WIELKIE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CompactChoiceRow keeps theme options on one line', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CompactChoiceRow<ThemeMode>(
            selected: ThemeMode.system,
            onSelected: (_) {},
            options: const [
              ChoiceOption(value: ThemeMode.dark, label: 'Ciemny'),
              ChoiceOption(value: ThemeMode.light, label: 'Jasny'),
              ChoiceOption(value: ThemeMode.system, label: 'Systemowy'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Ciemny'), findsOneWidget);
    expect(find.text('Jasny'), findsOneWidget);
    expect(find.text('Systemowy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LowEntropyWarning renders the warning message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LowEntropyWarning(message: 'Test warning message'),
        ),
      ),
    );
    expect(find.text('Test warning message'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CompactActionButton stays compact', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: CompactActionButton(
              icon: Icons.code,
              label: 'Kod źródłowy',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Kod źródłowy'), findsOneWidget);
    expect(find.byIcon(Icons.code), findsOneWidget);
    final size = tester.getSize(find.byType(CompactActionButton));
    expect(size.height, lessThan(40));
    expect(size.width, lessThan(200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppCard gives list tiles a Material ancestor', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            // onTap makes ListTile validate its background: without a Material
            // ancestor the framework reports that ripples would be invisible.
            child: ListTile(
              title: const Text('Polski'),
              onTap: () {},
              trailing: Switch(value: true, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Polski'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
