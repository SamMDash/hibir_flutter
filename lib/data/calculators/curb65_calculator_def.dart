import 'package:flutter/material.dart';
import '../../../models/calculator_model.dart';
import '../../../models/content_metadata.dart';

final curb65CalculatorDef = ClinicalCalculator(
  id: 'curb65',
  name: 'CURB-65 & CRB-65 Calculator',
  description: 'Pneumonia severity assessment & Ethiopian STG antibiotics',
  icon: Icons.air,
  module: 'medicine',
  safetyWarnings: const [
    'CURB-65 is validated for Community-Acquired Pneumonia (CAP) in adults only. Do NOT use for pediatric patients or hospital-acquired pneumonia.',
    'Use CRB-65 at health centres or primary clinics where blood urea testing is unavailable.',
  ],
  falseReassuranceWarning:
      'Caution against false reassurance: A low score (0–1) does NOT exclude severe illness in immunocompromised patients, elderly with atypical presentations, or those with severe hypoxia (SpO₂ < 90%).',
  metadata: ContentMetadata(
    source: 'Ethiopian Standard Treatment Guidelines for Hospitals',
    edition: '4th Edition',
    sectionAndPage: 'Chapter 10 (Respiratory Diseases: Pneumonia)',
    effectiveDate: DateTime(2021, 1, 1),
    reviewDate: DateTime(2023, 8, 15),
    reviewers: const ['National Clinical Guideline Committee'],
    facilityLevels: const ['Health Centre', 'Primary Hospital', 'General Hospital'],
    contentVersion: '1.0',
  ),
  inputs: const [
    CalculatorInput(
      id: 'mode',
      label: 'Calculation Mode',
      type: InputType.toggle,
      options: ['CURB-65 (Hospital)', 'CRB-65 (Health Center)'],
      defaultValue: 'CURB-65 (Hospital)',
      helperText: 'Select CRB-65 when blood chemistry/urea is unavailable',
    ),
    CalculatorInput(
      id: 'confusion',
      label: 'Confusion (new disorientation to person, place, or time)',
      type: InputType.dropdown,
      options: ['No', 'Yes'],
      defaultValue: 'No',
      helperText: 'Abbreviated Mental Test score ≤ 8 or acute confusion',
    ),
    CalculatorInput(
      id: 'urea',
      label: 'Blood Urea (mmol/L)',
      type: InputType.number,
      unit: 'mmol/L',
      validationRules: {'min': 0, 'max': 60},
      warningRules: {
        'warnMin': 1.5,
        'warnMax': 35,
        'message': 'Extreme urea value. Please re-verify laboratory unit (BUN vs Urea).',
      },
      helperText: 'Positive if > 7 mmol/L (BUN > 19 mg/dL). Ignored in CRB-65.',
    ),
    CalculatorInput(
      id: 'respiratoryRate',
      label: 'Respiratory Rate (breaths/min)',
      type: InputType.number,
      unit: 'breaths/min',
      validationRules: {'min': 5, 'max': 100},
      warningRules: {
        'warnMin': 8,
        'warnMax': 50,
        'message': 'Extreme respiratory rate. Assess airway and work of breathing immediately.',
      },
      helperText: 'Positive if ≥ 30 breaths/min',
    ),
    CalculatorInput(
      id: 'bloodPressure',
      label: 'Blood Pressure (systolic/diastolic)',
      type: InputType.text,
      unit: 'mmHg',
      defaultValue: '120/80',
      helperText: 'Format: SBP/DBP (e.g. 90/60). Positive if SBP < 90 or DBP ≤ 60 mmHg',
    ),
    CalculatorInput(
      id: 'age',
      label: 'Age (years)',
      type: InputType.number,
      unit: 'years',
      validationRules: {'min': 15, 'max': 125},
      helperText: 'Positive if ≥ 65 years',
    ),
  ],
  calculate: (inputs) {
    int score = 0;
    final redFlags = <String>[];

    if (inputs['confusion'] == 'Yes') {
      score++;
      redFlags.add('Acute confusion / altered mental status indicates severe disease or hypoxemia.');
    }

    final isHospitalMode = inputs['mode'] == 'CURB-65 (Hospital)';
    if (isHospitalMode) {
      final ureaRaw = inputs['urea'];
      final num? urea = ureaRaw is num ? ureaRaw : num.tryParse(ureaRaw?.toString() ?? '');
      if (urea != null && urea > 7) {
        score++;
      }
    }

    final rrRaw = inputs['respiratoryRate'];
    final num? rr = rrRaw is num ? rrRaw : num.tryParse(rrRaw?.toString() ?? '');
    if (rr != null && rr >= 30) {
      score++;
      redFlags.add('Tachypnea (RR ≥ 30/min) indicates respiratory fatigue and risk of respiratory failure.');
    }

    final bp = inputs['bloodPressure']?.toString() ?? '';
    final bpParts = bp.split('/');
    if (bpParts.length == 2) {
      final systolic = double.tryParse(bpParts[0].trim());
      final diastolic = double.tryParse(bpParts[1].trim());
      if (systolic != null && diastolic != null) {
        if (systolic < 90 || diastolic <= 60) {
          score++;
          redFlags.add('Hypotension (SBP < 90 or DBP ≤ 60 mmHg) indicates septic shock.');
        }
      }
    }

    final ageRaw = inputs['age'];
    final num? age = ageRaw is num ? ageRaw : num.tryParse(ageRaw?.toString() ?? '');
    if (age != null && age >= 65) {
      score++;
    }

    String interpretation;
    String whatItMeans;
    bool isHighSeverity = false;
    String? emergencyEscalation;
    final monitor = <String>[
      'Pulse oximetry (SpO₂): maintain ≥ 94% (or 88–92% in chronic hypercapnic COPD).',
      'Vital signs and conscious state every 4 hours (every 1–2 hours if score ≥ 2).',
      'Hydration and fluid balance.',
    ];

    if (inputs['mode'] == 'CRB-65 (Health Center)') {
      switch (score) {
        case 0:
          interpretation = 'Low risk (Mortality < 1%) — Outpatient care suitable';
          whatItMeans = 'Patient has community-acquired pneumonia suitable for home treatment with oral antibiotics (e.g. Amoxicillin or Azithromycin per Ethiopian STG).';
          break;
        case 1:
        case 2:
          interpretation = 'Intermediate risk (Mortality 1–10%) — Consider hospital admission';
          whatItMeans = 'Elevated mortality risk. Recommend referral or admission to a primary hospital for inpatient parenteral or supervised oral therapy.';
          break;
        default:
          isHighSeverity = true;
          interpretation = 'High risk (Mortality > 10–30%) — Urgent hospital admission / ICU evaluation';
          whatItMeans = 'Severe pneumonia with substantial mortality hazard. Requires immediate urgent referral and parenteral antibiotics.';
          emergencyEscalation = 'URGENT ESCALATION: High risk CRB-65. Administer first dose IV/IM Ceftriaxone, provide supplemental oxygen, and expedite ambulance transfer.';
      }
    } else {
      switch (score) {
        case 0:
        case 1:
          interpretation = 'Low severity (Mortality < 3%) — Outpatient care suitable';
          whatItMeans = 'Low risk of 30-day mortality. Home management with oral antibiotics is generally appropriate unless social factors or hypoxemia dictate otherwise.';
          break;
        case 2:
          interpretation = 'Moderate severity (Mortality ~9%) — Inpatient or supervised outpatient';
          whatItMeans = 'Intermediate risk. Hospital admission or closely monitored outpatient assessment recommended.';
          break;
        default:
          isHighSeverity = true;
          interpretation = 'High severity (Mortality 15–40%) — Inpatient admission, ICU triage if ≥ 4';
          whatItMeans = 'Severe community-acquired pneumonia requiring urgent inpatient admission. Evaluate for high-dependency or intensive care admission if score is 4 or 5.';
          emergencyEscalation = 'URGENT ESCALATION: Severe pneumonia. Initiate empiric broad-spectrum coverage (IV Ceftriaxone + Clarithromycin), assess for septic shock and intubation criteria.';
      }
    }

    return CalculatorOutput(
      value: score.toString(),
      interpretation: interpretation,
      whatItMeans: whatItMeans,
      isEmergency: isHighSeverity,
      emergencyEscalation: emergencyEscalation,
      redFlags: redFlags.isNotEmpty ? redFlags : null,
      monitor: monitor,
      doNotUseWhen: const [
        'Do NOT use in children (< 15 years).',
        'Do NOT use in Hospital-Acquired Pneumonia (HAP) or Ventilator-Associated Pneumonia (VAP).',
      ],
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
        isEmergency: true,
      ),
    ),
  ],
);