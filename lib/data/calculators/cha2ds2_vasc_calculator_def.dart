import 'package:flutter/material.dart';
import 'package:hibir/models/calculator_model.dart';
import 'package:hibir/models/content_metadata.dart';

final cha2ds2vascCalculatorDef = ClinicalCalculator(
  id: 'cha2ds2-vasc',
  name: 'CHA2DS2-VASc Score',
  description: 'Stroke risk assessment for non-valvular atrial fibrillation.',
  icon: Icons.favorite,
  module: 'medicine',
  safetyWarnings: const [
    'Validated strictly for NON-VALVULAR atrial fibrillation. Patients with moderate-to-severe mitral stenosis or mechanical prosthetic valves require anticoagulation regardless of score.',
    'Always assess bleeding risk concurrently (e.g. HAS-BLED) before initiating oral anticoagulation.',
  ],
  falseReassuranceWarning:
      'Caution: Female sex is a risk modifier rather than an independent risk factor. A score of 1 based on female sex alone carries very low stroke risk and typically does not mandate anticoagulation.',
  metadata: ContentMetadata(
    source: '2014 AHA/ACC/HRS Guideline for the Management of Patients With Atrial Fibrillation',
    edition: '1.0',
    sectionAndPage: 'J Am Coll Cardiol. 2014;64(22):e1-76. doi:10.1016/j.jacc.2014.03.022',
    effectiveDate: DateTime(2014, 12, 2),
    reviewDate: DateTime(2023, 10, 1),
    reviewers: const ['Clinical Team'],
    facilityLevels: const ['All'],
    contentVersion: '1.0',
  ),
  inputs: const [
    CalculatorInput(
      id: 'sex',
      label: 'Sex assigned at birth',
      type: InputType.dropdown,
      options: ['Female', 'Male'],
      defaultValue: 'Male',
      helperText: 'Female sex awards 1 point as a risk modifier',
    ),
    CalculatorInput(
      id: 'age',
      label: 'Age category',
      type: InputType.dropdown,
      options: ['≤64 years', '65-74 years', '≥75 years'],
      defaultValue: '≤64 years',
      helperText: '≥75 years awards 2 points; 65-74 years awards 1 point',
    ),
    CalculatorInput(
      id: 'heartFailure',
      label: 'Congestive Heart Failure / LVEF ≤ 40%',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    CalculatorInput(
      id: 'hypertension',
      label: 'Hypertension (resting BP > 140/90 or on treatment)',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    CalculatorInput(
      id: 'diabetes',
      label: 'Diabetes Mellitus (fasting glucose > 126 mg/dL or on treatment)',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
    CalculatorInput(
      id: 'strokeHistory',
      label: 'History of Stroke, TIA, or Systemic Thromboembolism',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
      helperText: 'High risk factor: awards 2 points',
    ),
    CalculatorInput(
      id: 'vascularDisease',
      label: 'Vascular Disease (prior MI, PAD, or aortic plaque)',
      type: InputType.toggle,
      options: ['No', 'Yes'],
      defaultValue: 'No',
    ),
  ],
  calculate: (inputs) {
    int score = 0;
    final isFemale = inputs['sex'] == 'Female';
    if (isFemale) score += 1;
    if (inputs['age'] == '65-74 years') score += 1;
    if (inputs['age'] == '≥75 years') score += 2;
    if (inputs['heartFailure'] == 'Yes') score += 1;
    if (inputs['hypertension'] == 'Yes') score += 1;
    if (inputs['diabetes'] == 'Yes') score += 1;
    if (inputs['strokeHistory'] == 'Yes') score += 2;
    if (inputs['vascularDisease'] == 'Yes') score += 1;

    String strokeRate;
    switch (score) {
      case 0:
        strokeRate = '0.2% per year (Low risk)';
        break;
      case 1:
        strokeRate = '0.6% per year (Low-moderate risk)';
        break;
      case 2:
        strokeRate = '2.2% per year (Moderate risk)';
        break;
      case 3:
        strokeRate = '3.2% per year (High risk)';
        break;
      case 4:
        strokeRate = '4.8% per year (High risk)';
        break;
      case 5:
        strokeRate = '7.2% per year (High risk)';
        break;
      case 6:
        strokeRate = '9.7% per year (High risk)';
        break;
      case 7:
        strokeRate = '11.1% per year (Very high risk)';
        break;
      case 8:
        strokeRate = '11.0% per year (Very high risk)';
        break;
      case 9:
        strokeRate = '12.2% per year (Very high risk)';
        break;
      default:
        strokeRate = 'N/A';
    }

    // Recommendation rules per guidelines
    String recommendation;
    if ((!isFemale && score == 0) || (isFemale && score == 1)) {
      recommendation = 'No antithrombotic therapy recommended (or aspirin only if vascular indication).';
    } else if (!isFemale && score == 1) {
      recommendation = 'Oral anticoagulation (OAC) may be considered based on shared decision making.';
    } else {
      recommendation = 'Oral anticoagulation (DOAC or Warfarin) strongly recommended unless contraindicated.';
    }

    final redFlags = <String>[];
    if (inputs['strokeHistory'] == 'Yes') {
      redFlags.add('Secondary prevention: Prior stroke or TIA carries very high recurrence risk.');
    }
    if (score >= 4) {
      redFlags.add('High cumulative thromboembolic hazard (≥ 4.8%/year). Prioritize stroke prevention.');
    }

    return CalculatorOutput(
      value: 'Score: $score',
      interpretation: 'Annual Thromboembolic Risk: $strokeRate\n\nGuideline Recommendation: $recommendation',
      whatItMeans:
          'Estimates 1-year ischemic stroke risk in non-valvular AF to guide systemic oral anticoagulation decisions.',
      redFlags: redFlags.isNotEmpty ? redFlags : null,
      monitor: const [
        'Baseline renal panel (CrCl / eGFR) and hepatic function before starting DOAC or Warfarin.',
        'If Warfarin prescribed: monitor INR (target 2.0–3.0) frequently.',
        'Review modifiable bleeding risk factors: uncontrolled hypertension, NSAID use, alcohol.',
      ],
      doNotUseWhen: const [
        'Do NOT use in patients with mechanical heart valves or moderate-to-severe rheumatic mitral stenosis (valvular AF requires Warfarin regardless of score).',
      ],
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
        value: 'Score: 0',
        interpretation:
            'Annual Thromboembolic Risk: 0.2% per year (Low risk)\n\nGuideline Recommendation: No antithrombotic therapy recommended (or aspirin only if vascular indication).',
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
        value: 'Score: 9',
        interpretation:
            'Annual Thromboembolic Risk: 12.2% per year (Very high risk)\n\nGuideline Recommendation: Oral anticoagulation (DOAC or Warfarin) strongly recommended unless contraindicated.',
      ),
    ),
  ],
);