import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/calculators/cha2ds2_vasc_calculator_def.dart';
import 'package:hibir/data/calculators/curb65_calculator_def.dart';
import 'package:hibir/data/calculators/dka_protocol_calculator_def.dart';
import 'package:hibir/data/content_catalog.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/screens/calculators/calculator_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Clinical Calculator Model & Contract Verification', () {
    final calculators = <ClinicalCalculator>[
      curb65CalculatorDef,
      cha2ds2vascCalculatorDef,
      dkaProtocolCalculatorDef,
    ];

    test('All calculators have complete metadata, inputs, and test vectors', () {
      for (final calc in calculators) {
        expect(calc.id.isNotEmpty, isTrue, reason: 'ID must not be empty');
        expect(calc.name.isNotEmpty, isTrue, reason: '${calc.id} missing name');
        expect(calc.description.isNotEmpty, isTrue, reason: '${calc.id} missing description');
        expect(calc.inputs.isNotEmpty, isTrue, reason: '${calc.id} must have inputs');
        expect(calc.tests.isNotEmpty, isTrue, reason: '${calc.id} must define test vectors');
      }
    });

    test('Each calculator successfully passes its predefined test vectors', () {
      for (final calc in calculators) {
        for (final testVector in calc.tests) {
          final actualOutput = calc.calculate(testVector.inputs);
          expect(actualOutput.value, equals(testVector.expectedOutput.value),
              reason: '${calc.id}: ${testVector.description} value mismatch');
          expect(actualOutput.interpretation, equals(testVector.expectedOutput.interpretation),
              reason: '${calc.id}: ${testVector.description} interpretation mismatch');
        }
      }
    });
  });

  group('CURB-65 & CRB-65 Boundary & Safety Logic', () {
    test('Boundary: Age 64 vs 65', () {
      final inputUnder65 = {
        'mode': 'CURB-65 (Hospital)',
        'confusion': 'No',
        'urea': 5.0,
        'respiratoryRate': 20.0,
        'bloodPressure': '120/80',
        'age': 64.0,
      };
      final input65 = Map<String, dynamic>.from(inputUnder65)..['age'] = 65.0;

      expect(curb65CalculatorDef.calculate(inputUnder65).value, '0');
      expect(curb65CalculatorDef.calculate(input65).value, '1');
    });

    test('Boundary: Respiratory Rate 29 vs 30', () {
      final input29 = {
        'mode': 'CURB-65 (Hospital)',
        'confusion': 'No',
        'urea': 5.0,
        'respiratoryRate': 29.0,
        'bloodPressure': '120/80',
        'age': 50.0,
      };
      final input30 = Map<String, dynamic>.from(input29)..['respiratoryRate'] = 30.0;

      expect(curb65CalculatorDef.calculate(input29).value, '0');
      final output30 = curb65CalculatorDef.calculate(input30);
      expect(output30.value, '1');
      expect(output30.redFlags, isNotNull);
      expect(output30.redFlags!.any((String f) => f.contains('Tachypnea')), isTrue);
    });

    test('Boundary: Blood Pressure SBP 90 vs 89 and DBP 61 vs 60', () {
      final normalBP = {
        'mode': 'CURB-65 (Hospital)',
        'confusion': 'No',
        'urea': 5.0,
        'respiratoryRate': 20.0,
        'bloodPressure': '90/61',
        'age': 50.0,
      };
      final lowSBP = Map<String, dynamic>.from(normalBP)..['bloodPressure'] = '89/70';
      final lowDBP = Map<String, dynamic>.from(normalBP)..['bloodPressure'] = '110/60';

      expect(curb65CalculatorDef.calculate(normalBP).value, '0');
      expect(curb65CalculatorDef.calculate(lowSBP).value, '1');
      expect(curb65CalculatorDef.calculate(lowDBP).value, '1');
    });

    test('CRB-65 mode ignores urea value for resource-limited primary care', () {
      final crbHighUrea = {
        'mode': 'CRB-65 (Health Center)',
        'confusion': 'No',
        'urea': 25.0, // High, but should be ignored in CRB-65
        'respiratoryRate': 20.0,
        'bloodPressure': '120/80',
        'age': 50.0,
      };
      expect(curb65CalculatorDef.calculate(crbHighUrea).value, '0');
    });

    test('High score triggers emergency escalation', () {
      final severeInputs = {
        'mode': 'CURB-65 (Hospital)',
        'confusion': 'Yes',
        'urea': 12.0,
        'respiratoryRate': 36.0,
        'bloodPressure': '80/50',
        'age': 75.0,
      };
      final output = curb65CalculatorDef.calculate(severeInputs);
      expect(output.value, '5');
      expect(output.isEmergency, isTrue);
      expect(output.emergencyEscalation, isNotNull);
    });
  });

  group('DKA Protocol High-Risk Safety & Potassium Trigger', () {
    test('CRITICAL TRIGGER: Serum Potassium < 3.3 MUST hold insulin and flag emergency', () {
      final inputs = {
        'patientWeight': 70.0,
        'serumPotassium': 3.1,
        'bloodGlucose': 450.0,
        'isPediatric': 'No',
        'insulinDeliveryMode': 'Hourly IM/SC (Standard)',
      };
      final output = dkaProtocolCalculatorDef.calculate(inputs);
      expect(output.isEmergency, isTrue);
      expect(output.emergencyEscalation, contains('HOLD INSULIN'));
      expect(output.redFlags?.any((String f) => f.contains('HOLD INSULIN')), isTrue);
      expect(output.doNotUseWhen?.any((String c) => c.contains('Do NOT start or continue insulin')), isTrue);
    });

    test('Pediatric vs Adult fluid rate branching', () {
      final adult = {
        'patientWeight': 40.0,
        'serumPotassium': 4.2,
        'isPediatric': 'No',
        'insulinDeliveryMode': 'Hourly IM/SC (Standard)',
      };
      final peds = Map<String, dynamic>.from(adult)..['isPediatric'] = 'Yes';

      final adultOutput = dkaProtocolCalculatorDef.calculate(adult);
      final pedsOutput = dkaProtocolCalculatorDef.calculate(peds);

      expect(adultOutput.interpretation, contains('Adult initial fluid'));
      expect(pedsOutput.interpretation, contains('Pediatric initial bolus: 10 mL/kg (400 mL)'));
    });

    test('Missing weight returns prompt and safe zero dosage', () {
      final inputs = {
        'patientWeight': null,
        'serumPotassium': 4.2,
      };
      final output = dkaProtocolCalculatorDef.calculate(inputs);
      expect(output.value, 'Missing Weight');
    });
  });

  group('CHA2DS2-VASc Scoring & Recommendation Rules', () {
    test('Male score 0: No antithrombotic recommended', () {
      final inputs = {
        'sex': 'Male',
        'age': '≤64 years',
        'heartFailure': 'No',
        'hypertension': 'No',
        'diabetes': 'No',
        'strokeHistory': 'No',
        'vascularDisease': 'No',
      };
      final output = cha2ds2vascCalculatorDef.calculate(inputs);
      expect(output.value, 'Score: 0');
      expect(output.interpretation, contains('No antithrombotic therapy recommended'));
    });

    test('Prior stroke adds 2 points and triggers red flag secondary prevention', () {
      final inputs = {
        'sex': 'Male',
        'age': '≤64 years',
        'heartFailure': 'No',
        'hypertension': 'No',
        'diabetes': 'No',
        'strokeHistory': 'Yes',
        'vascularDisease': 'No',
      };
      final output = cha2ds2vascCalculatorDef.calculate(inputs);
      expect(output.value, 'Score: 2');
      expect(output.redFlags?.any((String f) => f.contains('Secondary prevention')), isTrue);
      expect(output.interpretation, contains('strongly recommended'));
    });
  });

  group('Calculator Screen UI & Safety Shell Integration', () {
    testWidgets('Renders high-risk review barrier on first opening of DKA calculator',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: CalculatorScreen(calculator: dkaProtocolCalculatorDef),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('High-Risk Clinical Calculation'), findsOneWidget);
      expect(find.text('I have reviewed the clinical protocol — Proceed'), findsOneWidget);

      // Tap proceed
      await tester.tap(find.text('I have reviewed the clinical protocol — Proceed'));
      await tester.pumpAndSettle();

      // Form now visible
      expect(find.text('Patient Weight (kg)'), findsOneWidget);
      expect(find.text('Calculate'), findsOneWidget);
    });

    testWidgets('Physiological range warning displayed for unusual weight',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Pre-acknowledge high risk for dka-protocol
      SharedPreferences.setMockInitialValues({
        'ack_high_risk_dka-protocol_${ContentCatalog.bundleVersion}': true,
      });

      await tester.pumpWidget(
        MaterialApp(
          home: CalculatorScreen(calculator: dkaProtocolCalculatorDef),
        ),
      );
      await tester.pumpAndSettle();

      // Enter unusual weight 250 kg (warnMax is 160)
      final weightField = find.widgetWithText(TextFormField, 'Patient Weight (kg)');
      await tester.enterText(weightField, '250');
      await tester.pumpAndSettle();

      expect(find.textContaining('Physiologically extreme weight'), findsOneWidget);
    });
  });
}

