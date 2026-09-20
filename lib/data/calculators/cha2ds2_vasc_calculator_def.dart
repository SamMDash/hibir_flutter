import 'package:flutter/material.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/models/content_metadata.dart';

final cha2ds2vascCalculatorDef = ClinicalCalculator(
  id: 'cha2ds2-vasc',
  name: 'CHA2DS2-VASc Score',
  description: 'Stroke risk assessment for atrial fibrillation.',
  icon: Icons.favorite,
  module: 'medicine',
  metadata: const ContentMetadata(
    source: '2014 AHA/ACC/HRS Guideline for the Management of Patients With Atrial Fibrillation',
    edition: '1.0',
    sectionAndPage: 'J Am Coll Cardiol. 2014;64(22):e1-76. doi:10.1016/j.jacc.2014.03.022',
    effectiveDate: '2014-12-02T00:00:00Z',
    reviewDate: '2023-10-01T00:00:00Z',
    reviewers: ['Clinical Team'],
    facilityLevels: ['All'],
    contentVersion: '1.0',
  ),
  inputs: [
    const CalculatorInput(
      id: 'sex',
      label: 'Sex',
      type: InputType.dropdown,
      options: ['Female', 'Male'],
      defaultValue: 'Male',
    ),
    const CalculatorInput(
      id: 'age',
      label: 'Age',
      type: InputType.dropdown,
      options: ['≤64 years', '65-74 years', '≥75 years'],
      defaultValue: '≤64 years',
    ),
    const CalculatorInput(
      id: 'heartFailure',
      label: 'Congestive Heart Failure',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    const CalculatorInput(
      id: 'hypertension',
      label: 'Hypertension',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    const CalculatorInput(
      id: 'diabetes',
      label: 'Diabetes Mellitus',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    const CalculatorInput(
      id: 'strokeHistory',
      label: 'History of Stroke/TIA/Thromboembolism',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    const CalculatorInput(
      id: 'vascularDisease',
      label: 'Vascular Disease',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
  ],
  calculate: (inputs) {
    int score = 0;
    if (inputs['sex'] == 'Female') score += 1;
    if (inputs['age'] == '65-74 years') score += 1;
    if (inputs['age'] == '≥75 years') score += 2;
    if (inputs['heartFailure'] == 'Yes') score += 1;
    if (inputs['hypertension'] == 'Yes') score += 1;
    if (inputs['diabetes'] == 'Yes') score += 1;
    if (inputs['strokeHistory'] == 'Yes') score += 2;
    if (inputs['vascularDisease'] == 'Yes') score += 1;

    String interpretation;
    switch (score) {
      case 0:
        interpretation = '0.2% per year';
        break;
      case 1:
        interpretation = '0.6% per year';
        break;
      case 2:
        interpretation = '2.2% per year';
        break;
      case 3:
        interpretation = '3.2% per year';
        break;
      case 4:
        interpretation = '4.8% per year';
        break;
      case 5:
        interpretation = '7.2% per year';
        break;
      case 6:
        interpretation = '9.7% per year';
        break;
      case 7:
        interpretation = '11.1% per year';
        break;
      case 8:
        interpretation = '11.0% per year';
        break;
      case 9:
        interpretation = '12.2% per year';
        break;
      default:
        interpretation = 'N/A';
    }

    return CalculatorOutput(
      value: score.toString(),
      interpretation: 'Annual Stroke Rate: $interpretation',
    );
  },
  tests: [
    const CalculatorTest(
      description: 'Low risk male',
      inputs: {
        'sex': 'Male',
        'age': '≤64 years',
        'heartFailure': 'No',
        'hypertension': 'No',
        'diabetes': 'No',
        'strokeHistory': 'No',
        'vascularDisease': 'No',
      },
      expectedOutput: CalculatorOutput(
        value: '0',
        interpretation: 'Annual Stroke Rate: 0.2% per year',
      ),
    ),
    const CalculatorTest(
      description: 'High risk female',
      inputs: {
        'sex': 'Female',
        'age': '≥75 years',
        'heartFailure': 'Yes',
        'hypertension': 'Yes',
        'diabetes': 'Yes',
        'strokeHistory': 'Yes',
        'vascularDisease': 'Yes',
      },
      expectedOutput: CalculatorOutput(
        value: '9',
        interpretation: 'Annual Stroke Rate: 12.2% per year',
      ),
    ),
  ],
);