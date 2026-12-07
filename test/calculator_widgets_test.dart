import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/widgets/calculator_widgets.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  Widget buildHost(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  testWidgets('calculator input renders label, hint, and suffix', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      buildHost(
        CalculatorInputField(
          controller: controller,
          label: 'Weight',
          hintText: 'e.g. 12.5',
          suffixText: 'kg',
        ),
      ),
    );

    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('e.g. 12.5'), findsOneWidget);
    expect(find.text('kg'), findsOneWidget);
  });

  testWidgets('calculator option invokes selection callback', (tester) async {
    String? selected;

    await tester.pumpWidget(
      buildHost(
        CalculatorOptionButton(
          selectedValue: null,
          placeholder: 'Select sex',
          options: const [
            CalculatorOption(label: 'Male', value: 'Male'),
            CalculatorOption(label: 'Female', value: 'Female'),
          ],
          onSelected: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Female').last);
    await tester.pumpAndSettle();

    expect(selected, 'Female');
  });

  testWidgets('action row invokes calculate and reset', (tester) async {
    var calculateCount = 0;
    var resetCount = 0;

    await tester.pumpWidget(
      buildHost(
        CalculatorActionRow(
          onCalculate: () => calculateCount++,
          onReset: () => resetCount++,
        ),
      ),
    );

    expect(find.byType(HibirGlassActionButton), findsNWidgets(2));
    await tester.tap(find.text('Calculate'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pump();

    expect(calculateCount, 1);
    expect(resetCount, 1);
  });


  testWidgets('busy calculator action row disables both glass actions',
      (tester) async {
    var calculateCount = 0;
    var resetCount = 0;

    await tester.pumpWidget(
      buildHost(
        CalculatorActionRow(
          onCalculate: () => calculateCount++,
          onReset: () => resetCount++,
          isBusy: true,
        ),
      ),
    );

    expect(find.byType(HibirGlassActionButton), findsNWidgets(2));
    final calculate = tester.widget<HibirGlassActionButton>(
      find.ancestor(
        of: find.text('Calculate'),
        matching: find.byType(HibirGlassActionButton),
      ).first,
    );
    final reset = tester.widget<HibirGlassActionButton>(
      find.ancestor(
        of: find.text('Reset'),
        matching: find.byType(HibirGlassActionButton),
      ).first,
    );
    expect(calculate.enabled, isFalse);
    expect(reset.enabled, isFalse);
    expect(calculate.onPressed, isNull);
    expect(reset.onPressed, isNull);
    expect(calculateCount, 0);
    expect(resetCount, 0);
  });

  testWidgets('result card renders critical escalation content', (tester) async {
    const output = CalculatorOutput(
      value: '18',
      interpretation: 'Immediate review required',
      isEmergency: true,
      emergencyEscalation: 'Escalate to senior clinician now.',
      redFlags: ['Hypotension'],
    );

    await tester.pumpWidget(
      buildHost(CalculatorResultCard(output: output)),
    );

    expect(find.text('Calculated Result'), findsOneWidget);
    expect(find.text('CRITICAL'), findsOneWidget);
    expect(find.text('Escalate to senior clinician now.'), findsOneWidget);
    expect(find.text('• Hypotension'), findsOneWidget);
  });
}
