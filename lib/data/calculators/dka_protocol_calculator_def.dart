import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/models/content_metadata.dart';

final dkaProtocolCalculatorDef = ClinicalCalculator(
  id: 'dka-protocol',
  name: 'DKA Management Protocol',
  metadata: const ContentMetadata(
    source: 'American Diabetes Association (ADA) Guidelines',
    edition: '2023',
    sectionAndPage: 'Diabetes Care 2023;46(Suppl. 1):S244–S255',
    effectiveDate: '2023-01-01T00:00:00Z',
    reviewDate: '2024-01-01T00:00:00Z',
    facilityLevels: ['All'],
    contentVersion: '1.0',
  ),
  inputs: [
    const CalculatorInput(
      id: 'patientWeight',
      label: 'Patient Weight (kg)',
      type: InputType.number,
      unit: 'kg',
      isRequired: true,
    ),
    const CalculatorInput(
      id: 'bloodGlucose',
      label: 'Blood Glucose (mg/dL)',
      type: InputType.number,
      unit: 'mg/dL',
    ),
    const CalculatorInput(
      id: 'serumPotassium',
      label: 'Serum K⁺ (mEq/L)',
      type: InputType.number,
      unit: 'mEq/L',
    ),
    const CalculatorInput(
      id: 'isPediatric',
      label: 'Pediatric DKA (< 15 Yrs)',
      type: InputType.boolean,
      defaultValue: false,
    ),
    const CalculatorInput(
      id: 'insulinDeliveryMode',
      label: 'Insulin Delivery Mode',
      type: InputType.segmented,
      options: [
        CalculatorInputOption(id: 'im_sc', label: 'Hourly IM/SC (Standard)', value: 0),
        CalculatorInputOption(id: 'iv_pump', label: 'IV Infusion Pump', value: 1),
      ],
      defaultValue: 0,
    ),
  ],
  calculate: (inputs) {
    final double? weight = inputs['patientWeight'] as double?;
    final double? glucose = inputs['bloodGlucose'] as double?;
    final double? potassium = inputs['serumPotassium'] as double?;
    final bool isPediatric = inputs['isPediatric'] as bool? ?? false;
    final int insulinDeliveryMode = inputs['insulinDeliveryMode'] as int? ?? 0;

    if (weight == null || weight <= 0) {
      return [
        const CalculatorResult(
          id: 'error',
          title: 'Missing Weight',
          message: 'Enter patient weight to calculate exact fluid rates and insulin units.',
          type: ResultType.error,
        ),
      ];
    }

    final results = <CalculatorResult>[];

    // Potassium safety checks
    final bool isSevereHypokalemia = potassium != null && potassium < 3.3;
    final bool isNormalK = potassium != null && potassium >= 3.3 && potassium <= 5.2;
    final bool isHyperkalemia = potassium != null && potassium > 5.2;

    if (isSevereHypokalemia) {
      results.add(
        const CalculatorResult(
          id: 'potassium-alert',
          title: 'CRITICAL ALERT: HOLD INSULIN!',
          message:
              'Serum K⁺ is < 3.3 mEq/L! Giving insulin now will drive potassium into cells, causing fatal cardiac arrhythmias or arrest. Give IV Potassium Chloride 20–30 mEq/hr until K⁺ > 3.3 mEq/L before starting insulin.',
          type: ResultType.alert,
        ),
      );
    }

    // Fluid Resuscitation
    results.add(
      CalculatorResult(
        id: 'fluid-resuscitation',
        title: '1. IV Fluid Resuscitation Protocol',
        message: isPediatric
            ? 'Pediatric DKA Fluid (Caution: Avoid Cerebral Edema!):\n'
                '• Initial Bolus: 10 mL/kg of 0.9% Normal Saline (${(10 * weight).toStringAsFixed(0)} mL) infused over 1 hour. Do NOT give rapid boluses unless in profound shock!\n'
                '• Deficit & Maintenance: Calculate remaining deficit plus maintenance; rehydrate slowly over 48 hours.\n'
                '• Switch to 5% Dextrose in 0.45% Saline when glucose drops < 250–300 mg/dL.'
            : 'Adult DKA Fluid (0.9% Normal Saline):\n'
                '• Hour 1: 1000 mL (1 Liter) of 0.9% Normal Saline infused over the first hour.\n'
                '• Hours 2–4: 500 mL/hour of 0.9% Normal Saline (or 0.45% Saline if corrected Na is normal/high).\n'
                '• Subsequent Hours: 250–500 mL/hour according to hydration state and urine output.\n'
                '• Transition: When blood glucose drops < 200–250 mg/dL, change to 5% Dextrose in 0.45% Saline at 150–250 mL/hr.',
      ),
    );

    // Insulin Protocol
    final hourlyInsulinUnits = (0.1 * weight);
    results.add(
      CalculatorResult(
        id: 'insulin-protocol',
        title: '2. Regular (Soluble) Insulin Protocol',
        message: insulinDeliveryMode == 0
            ? '• Low-Dose IM/SC Protocol (Ethiopian District Hospital Standard):\n'
                '  - Administer ${hourlyInsulinUnits.toStringAsFixed(1)} Units Regular Insulin deep IM (deltoid or thigh) every hour.\n'
                '  - Target glucose decline: 50–70 mg/dL per hour.\n'
                '  - If glucose does not decrease by at least 50 mg/dL in the first 2 hours, double the hourly insulin dose.'
            : '• Continuous IV Infusion Protocol:\n'
                '  - Mix 50 units Regular Insulin in 50 mL 0.9% Normal Saline (1 Unit/mL concentration).\n'
                '  - Infusion rate: ${hourlyInsulinUnits.toStringAsFixed(1)} mL/hour on infusion pump.\n'
                '  - Check capillary blood glucose every 1 hour.',
        properties: {
          'hourlyDose': '${hourlyInsulinUnits.toStringAsFixed(1)} Units',
          'deliveryMode': insulinDeliveryMode == 0 ? 'Hourly IM / SC' : 'IV Infusion Rate',
        },
      ),
    );

    // Potassium Replacement
    results.add(
      CalculatorResult(
        id: 'potassium-replacement',
        title: '3. Potassium Replacement Rules',
        message: potassium == null
            ? '• Awaiting Serum Potassium: Check urine output first! Once patient produces urine (≥ 30–50 mL/hr), add 20–30 mEq Potassium Chloride (KCl) per liter of IV fluid to prevent hypokalemia.'
            : (isNormalK
                ? '• K⁺ is 3.3–5.2 mEq/L (Normal/Adequate): Add 20–30 mEq KCl to each liter of IV fluids once urine output is confirmed. Goal: maintain serum K⁺ between 4.0–5.0 mEq/L.'
                : (isHyperkalemia
                    ? '• K⁺ is > 5.2 mEq/L (High): Do NOT add potassium to IV fluids. Recheck serum K⁺ every 2 hours.'
                    : '• K⁺ is < 3.3 mEq/L: Give 20–30 mEq/hr IV piggyback until K⁺ > 3.3 mEq/L. HOLD INSULIN!')),
      ),
    );

    return results;
  },
  tests: [
    CalculatorTest(
      id: 'adult-dka-normal-k',
      description: 'Standard adult DKA with normal potassium',
      inputs: {'patientWeight': 70.0, 'serumPotassium': 4.5, 'isPediatric': false, 'insulinDeliveryMode': 0},
      expectedResultIds: ['fluid-resuscitation', 'insulin-protocol', 'potassium-replacement'],
    ),
    CalculatorTest(
      id: 'pediatric-dka-normal-k',
      description: 'Standard pediatric DKA with normal potassium',
      inputs: {'patientWeight': 25.0, 'serumPotassium': 4.0, 'isPediatric': true, 'insulinDeliveryMode': 1},
      expectedResultIds: ['fluid-resuscitation', 'insulin-protocol', 'potassium-replacement'],
    ),
    CalculatorTest(
      id: 'severe-hypokalemia-alert',
      description: 'Critical alert for severe hypokalemia',
      inputs: {'patientWeight': 60.0, 'serumPotassium': 2.8},
      expectedResultIds: ['potassium-alert', 'fluid-resuscitation', 'insulin-protocol', 'potassium-replacement'],
    ),
    CalculatorTest(
      id: 'hyperkalemia-rule',
      description: 'Potassium rule for hyperkalemia',
      inputs: {'patientWeight': 80.0, 'serumPotassium': 5.8},
      expectedResultIds: ['fluid-resuscitation', 'insulin-protocol', 'potassium-replacement'],
    ),
    CalculatorTest(
      id: 'missing-weight-error',
      description: 'Error for missing patient weight',
      inputs: {},
      expectedResultIds: ['error'],
    ),
  ],
);