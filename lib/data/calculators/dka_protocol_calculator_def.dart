import 'package:flutter/material.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/models/content_metadata.dart';

final dkaProtocolCalculatorDef = ClinicalCalculator(
  id: 'dka-protocol',
  name: 'DKA Management Protocol',
  description:
      'Fluid resuscitation, insulin dosing, and potassium replacement protocol.',
  icon: Icons.water_drop,
  module: 'medicine',
  isHighRisk: true,
  safetyWarnings: const [
    'CRITICAL: Serum potassium MUST be checked prior to insulin infusion. If K⁺ < 3.3 mEq/L, HOLD insulin and replete potassium first to prevent cardiac arrest.',
    'Pediatric fluid rehydration must be calculated and infused carefully over 48 hours to minimize risk of fatal cerebral edema.',
    'Continuous cardiac and capillary blood glucose monitoring (every 1 hr) is mandatory during insulin infusion.',
  ],
  falseReassuranceWarning:
      'Normalizing blood glucose does NOT equate to DKA resolution. Closure of the anion gap and normalization of venous bicarbonate/pH are required before transitioning to subcutaneous insulin.',
  metadata: ContentMetadata(
    source: 'American Diabetes Association (ADA) Guidelines',
    edition: '2023',
    sectionAndPage: 'Diabetes Care 2023;46(Suppl. 1):S244–S255',
    effectiveDate: DateTime(2023, 1, 1),
    reviewDate: DateTime(2024, 1, 1),
    reviewers: const ['Clinical Team'],
    facilityLevels: const ['Primary Hospital', 'General Hospital', 'Tertiary Hospital'],
    contentVersion: '1.0',
  ),
  inputs: const [
    CalculatorInput(
      id: 'patientWeight',
      label: 'Patient Weight (kg)',
      type: InputType.number,
      unit: 'kg',
      validationRules: {'min': 1, 'max': 300},
      warningRules: {
        'warnMin': 3,
        'warnMax': 160,
        'message': 'Physiologically extreme weight. Please re-verify scales.',
      },
      helperText: 'Enter dry or estimated weight (1 kg = 2.2 lbs)',
    ),
    CalculatorInput(
      id: 'bloodGlucose',
      label: 'Blood Glucose (mg/dL)',
      type: InputType.number,
      unit: 'mg/dL',
      validationRules: {'min': 20, 'max': 1500},
      warningRules: {
        'warnMin': 50,
        'warnMax': 800,
        'message': 'Extreme glycemic level. Immediate laboratory correlation required.',
      },
      helperText: '1 mmol/L ≈ 18 mg/dL',
    ),
    CalculatorInput(
      id: 'serumPotassium',
      label: 'Serum K⁺ (mEq/L)',
      type: InputType.number,
      unit: 'mEq/L',
      validationRules: {'min': 1.0, 'max': 10.0},
      warningRules: {
        'warnMin': 2.5,
        'warnMax': 6.5,
        'message': 'Severe dyskalemia risk. Urgent repeat chemistry & 12-lead ECG indicated.',
      },
      helperText: 'Target 4.0–5.0 mEq/L during active DKA protocol',
    ),
    CalculatorInput(
      id: 'isPediatric',
      label: 'Pediatric DKA (< 15 Yrs)',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
      helperText: 'Pediatric cases require slower fluid rehydration over 48 hours',
    ),
    CalculatorInput(
      id: 'insulinDeliveryMode',
      label: 'Insulin Delivery Mode',
      type: InputType.dropdown,
      options: ['Hourly IM/SC (Standard)', 'IV Infusion Pump'],
      defaultValue: 'Hourly IM/SC (Standard)',
      helperText: 'Use syringe pump or calibrated pediatric infusion set',
    ),
  ],
  calculate: (inputs) {
    final dynamic rawWeight = inputs['patientWeight'];
    final double? weight = rawWeight is num
        ? rawWeight.toDouble()
        : double.tryParse(rawWeight?.toString() ?? '');

    final dynamic rawGlucose = inputs['bloodGlucose'];
    final double? glucose = rawGlucose is num
        ? rawGlucose.toDouble()
        : double.tryParse(rawGlucose?.toString() ?? '');

    final dynamic rawPotassium = inputs['serumPotassium'];
    final double? potassium = rawPotassium is num
        ? rawPotassium.toDouble()
        : double.tryParse(rawPotassium?.toString() ?? '');

    final bool isPediatric =
        inputs['isPediatric'] == 'Yes' || inputs['isPediatric'] == true;
    final bool isIvPump =
        inputs['insulinDeliveryMode'] == 'IV Infusion Pump';

    if (weight == null || weight <= 0) {
      return const CalculatorOutput(
        value: 'Missing Weight',
        interpretation:
            'Please enter a valid patient weight to calculate fluid rates and insulin dosage.',
      );
    }

    final hourlyInsulin = (0.1 * weight).toStringAsFixed(1);
    final isSevereHypokalemia = potassium != null && potassium < 3.3;
    final isHyperkalemia = potassium != null && potassium > 5.2;

    final redFlags = <String>[];
    String? emergencyEscalation;

    if (isSevereHypokalemia) {
      redFlags.add(
        'CRITICAL ALERT: Serum K⁺ < 3.3 mEq/L! HOLD INSULIN. Give IV KCl 20–30 mEq/hr until K⁺ > 3.3 mEq/L to prevent fatal arrhythmias.',
      );
      emergencyEscalation =
          'IMMEDIATE ESCALATION: HOLD INSULIN. Administer IV potassium replacement with continuous ECG telemetry. Notify senior medical officer.';
    }

    if (glucose != null && glucose < 250) {
      redFlags.add(
        'Blood glucose dropped below 250 mg/dL: Add 5% dextrose to IV fluids and reduce insulin rate to 0.05 U/kg/hr to prevent severe hypoglycemia and cerebral edema.',
      );
    }

    final fluidPlan = isPediatric
        ? 'Pediatric initial bolus: 10 mL/kg (${(10 * weight).toStringAsFixed(0)} mL) 0.9% NS over 1 hr. Rehydrate slowly over 48 hr.'
        : 'Adult initial fluid: 1000 mL 0.9% NS in hour 1; then 250–500 mL/hr based on hydration status.';

    final insulinPlan = isIvPump
        ? 'Continuous IV regular insulin: $hourlyInsulin Units/hr (mix 50 Units in 50 mL NS -> 1 Unit/mL).'
        : 'Hourly IM/SC regular insulin: $hourlyInsulin Units deep IM every hour.';

    String potassiumAdvice;
    if (potassium == null) {
      potassiumAdvice =
          'Awaiting K⁺: Verify urine output (≥ 30 mL/hr) before adding 20–30 mEq KCl per liter of IV fluid.';
    } else if (isSevereHypokalemia) {
      potassiumAdvice =
          'Serum K⁺ < 3.3: HOLD INSULIN. Infuse IV KCl 20–30 mEq/hr until K⁺ > 3.3.';
    } else if (isHyperkalemia) {
      potassiumAdvice =
          'Serum K⁺ > 5.2: Do NOT add potassium to IV fluids. Recheck every 2 hours.';
    } else {
      potassiumAdvice =
          'Serum K⁺ 3.3–5.2: Add 20–30 mEq KCl per liter of IV fluid to maintain 4.0–5.0 mEq/L.';
    }

    final monitorList = [
      'Capillary blood glucose every 1 hour.',
      'Serum electrolytes and venous blood gas every 2–4 hours.',
      'Fluid input/output and urine output hourly (target ≥ 0.5–1 mL/kg/hr).',
      'Neurological checks hourly for early signs of cerebral edema (headache, lethargy, bradycardia).',
    ];

    return CalculatorOutput(
      value: '$hourlyInsulin Units/hr',
      interpretation: '$insulinPlan\n\n$fluidPlan\n\n$potassiumAdvice',
      whatItMeans:
          'DKA protocol calculated for ${weight.toStringAsFixed(1)} kg (${isPediatric ? "Pediatric" : "Adult"}). Target rate of glucose fall is 50–75 mg/dL/hr.',
      redFlags: redFlags.isNotEmpty ? redFlags : null,
      emergencyEscalation: emergencyEscalation,
      isEmergency: isSevereHypokalemia,
      monitor: monitorList,
      doNotUseWhen: isSevereHypokalemia
          ? const ['Do NOT start or continue insulin infusion when serum K⁺ is < 3.3 mEq/L.']
          : const ['Do not use without verified intravenous or deep IM access.'],
    );
  },
  tests: [
    const CalculatorTest(
      description: 'Adult DKA 70kg standard',
      inputs: {
        'patientWeight': 70.0,
        'serumPotassium': 4.5,
        'isPediatric': 'No',
        'insulinDeliveryMode': 'Hourly IM/SC (Standard)',
      },
      expectedOutput: CalculatorOutput(
        value: '7.0 Units/hr',
        interpretation:
            'Hourly IM/SC regular insulin: 7.0 Units deep IM every hour.\n\nAdult initial fluid: 1000 mL 0.9% NS in hour 1; then 250–500 mL/hr based on hydration status.\n\nSerum K⁺ 3.3–5.2: Add 20–30 mEq KCl per liter of IV fluid to maintain 4.0–5.0 mEq/L.',
        whatItMeans:
            'DKA protocol calculated for 70.0 kg (Adult). Target rate of glucose fall is 50–75 mg/dL/hr.',
        monitor: [
          'Capillary blood glucose every 1 hour.',
          'Serum electrolytes and venous blood gas every 2–4 hours.',
          'Fluid input/output and urine output hourly (target ≥ 0.5–1 mL/kg/hr).',
          'Neurological checks hourly for early signs of cerebral edema (headache, lethargy, bradycardia).',
        ],
        doNotUseWhen: [
          'Do not use without verified intravenous or deep IM access.',
        ],
      ),
    ),
    const CalculatorTest(
      description: 'Severe hypokalemia safety trigger',
      inputs: {
        'patientWeight': 60.0,
        'serumPotassium': 2.9,
        'isPediatric': 'No',
        'insulinDeliveryMode': 'IV Infusion Pump',
      },
      expectedOutput: CalculatorOutput(
        value: '6.0 Units/hr',
        interpretation:
            'Continuous IV regular insulin: 6.0 Units/hr (mix 50 Units in 50 mL NS -> 1 Unit/mL).\n\nAdult initial fluid: 1000 mL 0.9% NS in hour 1; then 250–500 mL/hr based on hydration status.\n\nSerum K⁺ < 3.3: HOLD INSULIN. Infuse IV KCl 20–30 mEq/hr until K⁺ > 3.3.',
        whatItMeans:
            'DKA protocol calculated for 60.0 kg (Adult). Target rate of glucose fall is 50–75 mg/dL/hr.',
        isEmergency: true,
        emergencyEscalation:
            'IMMEDIATE ESCALATION: HOLD INSULIN. Administer IV potassium replacement with continuous ECG telemetry. Notify senior medical officer.',
        redFlags: [
          'CRITICAL ALERT: Serum K⁺ < 3.3 mEq/L! HOLD INSULIN. Give IV KCl 20–30 mEq/hr until K⁺ > 3.3 mEq/L to prevent fatal arrhythmias.',
        ],
        monitor: [
          'Capillary blood glucose every 1 hour.',
          'Serum electrolytes and venous blood gas every 2–4 hours.',
          'Fluid input/output and urine output hourly (target ≥ 0.5–1 mL/kg/hr).',
          'Neurological checks hourly for early signs of cerebral edema (headache, lethargy, bradycardia).',
        ],
        doNotUseWhen: [
          'Do NOT start or continue insulin infusion when serum K⁺ is < 3.3 mEq/L.',
        ],
      ),
    ),
  ],
);