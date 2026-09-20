import 'package:flutter/material.dart';
import '../../../models/calculator_model.dart';
import '../../../models/content_metadata.dart';

final curb65CalculatorDef = ClinicalCalculator(
  id: 'curb65',
  name: 'CURB-65 & CRB-65 Calculator',
  description: 'Pneumonia severity assessment & Ethiopian STG antibiotics',
  icon: Icons.air,
  module: 'medicine',
  metadata: const ContentMetadata(
    source: 'Ethiopian Standard Treatment Guidelines for Hospitals',
    edition: '4th Edition',
    sectionAndPage: 'Chapter 10',
    effectiveDate: '2021-01-01T00:00:00Z',
    reviewDate: '2023-08-15T00:00:00Z',
    reviewers: ['National Clinical Guideline Committee'],
    facilityLevels: ['Health Centre', 'Primary Hospital', 'General Hospital'],
    contentVersion: '1.0',
  ),
  inputs: [
    const CalculatorInput(
      id: 'mode',
      label: 'Calculation Mode',
      type: InputType.toggle,
      options: ['CURB-65 (Hospital)', 'CRB-65 (Health Center)'],
      defaultValue: 'CURB-65 (Hospital)',
    ),
    const CalculatorInput(
      id: 'confusion',
      label: 'Confusion (new disorientation)',
      type: InputType.dropdown,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    const CalculatorInput(
      id: 'urea',
      label: 'Blood Urea (mmol/L)',
      type: InputType.number,
      unit: 'mmol/L',
      validationRules: {'min': 0},
    ),
    const CalculatorInput(
      id: 'respiratoryRate',
      label: 'Respiratory Rate (breaths/min)',
      type: InputType.number,
      unit: 'breaths/min',
      validationRules: {'min': 0},
    ),
    const CalculatorInput(
      id: 'bloodPressure',
      label: 'Blood Pressure (systolic/diastolic)',
      type: InputType.text,
      unit: 'mmHg',
    ),
    const CalculatorInput(
      id: 'age',
      label: 'Age (years)',
      type: InputType.number,
      unit: 'years',
      validationRules: {'min': 0, 'max': 150},
    ),
  ],
  calculate: (inputs) {
    int score = 0;
    if (inputs['confusion'] == 'Yes') score++;
    if (inputs['mode'] == 'CURB-65 (Hospital)' && (inputs['urea'] as double) > 7) score++;
    if ((inputs['respiratoryRate'] as double) >= 30) score++;
    final bp = inputs['bloodPressure'] as String;
    final bpParts = bp.split('/');
    if (bpParts.length == 2) {
      final systolic = double.tryParse(bpParts[0]);
      final diastolic = double.tryParse(bpParts[1]);
      if (systolic != null && diastolic != null) {
        if (systolic < 90 || diastolic <= 60) score++;
      }
    }
    if ((inputs['age'] as double) >= 65) score++;

    String interpretation;
    if (inputs['mode'] == 'CRB-65 (Health Center)') {
      switch (score) {
        case 0:
          interpretation = 'Low risk (Mortality < 1%) — Outpatient care suitable';
          break;
        case 1:
        case 2:
          interpretation = 'Intermediate risk (Mortality 1–10%) — Consider hospital admission';
          break;
        default:
          interpretation = 'High risk (Mortality > 10–30%) — Urgent hospital admission / ICU evaluation';
      }
    } else {
      switch (score) {
        case 0:
        case 1:
          interpretation = 'Low severity (Mortality < 3%) — Outpatient care suitable';
          break;
        case 2:
          interpretation = 'Moderate severity (Mortality ~9%) — Inpatient or supervised outpatient';
          break;
        default:
          interpretation = 'High severity (Mortality 15–40%) — Inpatient admission, ICU triage if ≥ 4';
      }
    }

    return CalculatorOutput(
      value: score.toString(),
      interpretation: interpretation,
    );
  },
  tests: [
    const CalculatorTest(
      description: 'Low risk CURB-65',
      inputs: {
        'mode': 'CURB-65 (Hospital)',
        'confusion': 'No',
        'urea': 5.0,
        'respiratoryRate': 20.0,
        'bloodPressure': '120/80',
        'age': 50.0,
      },
      expectedOutput: CalculatorOutput(
        value: '0',
        interpretation: 'Low severity (Mortality < 3%) — Outpatient care suitable',
      ),
    ),
    const CalculatorTest(
      description: 'High risk CRB-65',
      inputs: {
        'mode': 'CRB-65 (Health Center)',
        'confusion': 'Yes',
        'respiratoryRate': 35.0,
        'bloodPressure': '80/50',
        'age': 70.0,
      },
      expectedOutput: CalculatorOutput(
        value: '4',
        interpretation: 'High risk (Mortality > 10–30%) — Urgent hospital admission / ICU evaluation',
      ),
    ),
  ],
);