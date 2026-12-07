import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/screens/calculators/surgery/triage_calculator.dart';

void main() {
  testWidgets('RED discriminator immediately escalates and reset clears it',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TriageCalculator()),
    );

    expect(find.text('RED (Immediate Priority)'), findsNothing);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pump();

    expect(find.text('RED (Immediate Priority)'), findsOneWidget);
    expect(find.text('IMMEDIATE (0 minutes) — Resuscitation Room'),
        findsOneWidget);
    expect(find.textContaining('Transfer immediately to Resuscitation Room'),
        findsOneWidget);

    await tester.tap(find.byTooltip('Reset triage assessment'));
    await tester.pump();

    expect(find.text('RED (Immediate Priority)'), findsNothing);
    expect(find.text('IMMEDIATE (0 minutes) — Resuscitation Room'),
        findsNothing);
  });

  testWidgets('ORANGE discriminator displays urgent assessment state',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TriageCalculator()),
    );

    await tester.tap(find.byType(SwitchListTile).at(1));
    await tester.pump();

    expect(find.text('ORANGE (Very Urgent)'), findsOneWidget);
    expect(find.text('Target: < 15 minutes — Procedure Room'),
        findsOneWidget);
    expect(find.textContaining('Place patient in Major Treatment'),
        findsOneWidget);
  });
}
