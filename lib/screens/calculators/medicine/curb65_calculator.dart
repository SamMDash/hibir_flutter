import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class Curb65Calculator extends StatefulWidget {
  const Curb65Calculator({super.key});

  @override
  State<Curb65Calculator> createState() => _Curb65CalculatorState();
}

class _Curb65CalculatorState extends State<Curb65Calculator> {
  // Calculation mode: Hospital (CURB-65 with Urea) vs Health Center / Primary (CRB-65 without Urea)
  bool isCRB65Mode = false;

  String? confusion;
  final TextEditingController _ureaController = TextEditingController();
  final TextEditingController _respiratoryRateController = TextEditingController();
  final TextEditingController _bloodPressureController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  int? score;

  final List<CalculatorOption> confusionOptions = [
    CalculatorOption(label: "Yes (1 point)", value: "yes"),
    CalculatorOption(label: "No (0 points)", value: "no"),
  ];

  void calculateScore() {
    int totalScore = 0;

    if (confusion == "yes") totalScore += 1;

    if (!isCRB65Mode) {
      final ureaValue = double.tryParse(_ureaController.text);
      if (ureaValue != null && ureaValue > 7) totalScore += 1;
    }

    final respiratoryRateValue = double.tryParse(_respiratoryRateController.text);
    if (respiratoryRateValue != null && respiratoryRateValue >= 30) {
      totalScore += 1;
    }

    final bloodPressure = _bloodPressureController.text;
    if (bloodPressure.contains('/')) {
      final parts = bloodPressure.split('/');
      if (parts.length == 2) {
        final systolic = double.tryParse(parts[0]);
        final diastolic = double.tryParse(parts[1]);
        if (systolic != null && diastolic != null) {
          if (systolic < 90 || diastolic <= 60) totalScore += 1;
        }
      }
    }

    final ageValue = int.tryParse(_ageController.text);
    if (ageValue != null && ageValue >= 65) totalScore += 1;

    setState(() {
      score = totalScore;
    });
  }

  String getSeverityInterpretation(int score) {
    if (isCRB65Mode) {
      switch (score) {
        case 0:
          return "Low risk (Mortality < 1%) — Outpatient care suitable";
        case 1:
        case 2:
          return "Intermediate risk (Mortality 1–10%) — Consider hospital admission";
        case 3:
        case 4:
          return "High risk (Mortality > 10–30%) — Urgent hospital admission / ICU evaluation";
        default:
          return "Invalid score";
      }
    } else {
      switch (score) {
        case 0:
        case 1:
          return "Low severity (Mortality < 3%) — Outpatient care suitable";
        case 2:
          return "Moderate severity (Mortality ~9%) — Inpatient or supervised outpatient";
        case 3:
        case 4:
        case 5:
          return "High severity (Mortality 15–40%) — Inpatient admission, ICU triage if ≥ 4";
        default:
          return "Invalid score";
      }
    }
  }

  Color getSeverityColor(int score) {
    if (isCRB65Mode) {
      switch (score) {
        case 0:
          return AppTheme.successColor;
        case 1:
        case 2:
          return AppTheme.warningColor;
        case 3:
        case 4:
          return AppTheme.errorColor;
        default:
          return AppTheme.greyMedium;
      }
    } else {
      switch (score) {
        case 0:
        case 1:
          return AppTheme.successColor;
        case 2:
          return AppTheme.warningColor;
        case 3:
        case 4:
        case 5:
          return AppTheme.errorColor;
        default:
          return AppTheme.greyMedium;
      }
    }
  }

  bool get allFieldsFilled {
    if (confusion == null ||
        _respiratoryRateController.text.isEmpty ||
        _bloodPressureController.text.isEmpty ||
        _ageController.text.isEmpty) {
      return false;
    }
    if (!isCRB65Mode && _ureaController.text.isEmpty) {
      return false;
    }
    return true;
  }

  void _clearAll() {
    setState(() {
      confusion = null;
      _ureaController.clear();
      _respiratoryRateController.clear();
      _bloodPressureController.clear();
      _ageController.clear();
      score = null;
    });
  }

  @override
  void dispose() {
    _ureaController.dispose();
    _respiratoryRateController.dispose();
    _bloodPressureController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxScore = isCRB65Mode ? 4 : 5;

    return Scaffold(
      appBar: AppBar(
        title: Text(isCRB65Mode ? 'CRB-65 Calculator' : 'CURB-65 Calculator'),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.accentBlue.withValues(alpha: 0.1),
                  AppTheme.secondaryColor.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.accentBlue, AppTheme.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.air, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Community-Acquired Pneumonia Severity & Ethiopian STG Regimens',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Nyala',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Mode Toggle: CURB-65 vs CRB-65
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('CURB-65 (Hospital)'),
                      icon: Icon(Icons.local_hospital, size: 16),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('CRB-65 (Health Center / No Urea)'),
                      icon: Icon(Icons.health_and_safety, size: 16),
                    ),
                  ],
                  selected: {isCRB65Mode},
                  onSelectionChanged: (newSelection) {
                    setState(() {
                      isCRB65Mode = newSelection.first;
                      score = null;
                    });
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Confusion (Mental Status)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'New disorientation in person, place, or time',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        CalculatorOptionButton(
                          placeholder: 'Select Confusion Status',
                          selectedValue: confusion,
                          options: confusionOptions,
                          onSelected: (v) => setState(() => confusion = v),
                        ),
                      if (!isCRB65Mode) ...[
                        const Divider(height: 32),
                        Text(
                          '2. Blood Urea Nitrogen (BUN)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Serum Urea > 7 mmol/L (or BUN > 19 mg/dL) = 1 point',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ureaController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Blood Urea (mmol/L)',
                            hintText: 'e.g., 8.2',
                            prefixIcon: Icon(Icons.science_outlined),
                          ),
                        ),
                      ],
                      const Divider(height: 32),
                      Text(
                        isCRB65Mode ? '2. Respiratory Rate' : '3. Respiratory Rate',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Respiratory rate ≥ 30 breaths/min = 1 point',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _respiratoryRateController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Respiratory Rate (breaths/min)',
                          hintText: 'e.g., 32',
                          prefixIcon: Icon(Icons.speed),
                        ),
                      ),
                      const Divider(height: 32),
                      Text(
                        isCRB65Mode ? '3. Blood Pressure' : '4. Blood Pressure',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Systolic < 90 mmHg OR Diastolic ≤ 60 mmHg = 1 point',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _bloodPressureController,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          labelText: 'Blood Pressure (systolic/diastolic)',
                          hintText: 'e.g., 85/55',
                          prefixIcon: Icon(Icons.favorite_border),
                        ),
                      ),
                      const Divider(height: 32),
                      Text(
                        isCRB65Mode ? '4. Age' : '5. Age',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Age ≥ 65 years = 1 point',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age in years',
                          hintText: 'e.g., 68',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: calculateScore,
                              icon: const Icon(Icons.calculate),
                              label: Text(
                                'Calculate ${isCRB65Mode ? 'CRB-65' : 'CURB-65'}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _clearAll,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Clear'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (score != null) ...[
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          getSeverityColor(score!).withValues(alpha: 0.12),
                          getSeverityColor(score!).withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              score! <= (isCRB65Mode ? 0 : 1)
                                  ? Icons.check_circle
                                  : score! == (isCRB65Mode ? 1 : 2)
                                  ? Icons.info
                                  : Icons.warning,
                              color: getSeverityColor(score!),
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${isCRB65Mode ? 'CRB-65' : 'CURB-65'} Score: $score / $maxScore',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: getSeverityColor(score!),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          getSeverityInterpretation(score!),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: getSeverityColor(score!),
                          ),
                        ),
                        const Divider(height: 24),
                        _buildSTGManagementSection(context, score!),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildSTGManagementSection(BuildContext context, int currentScore) {
    final theme = Theme.of(context);
    final isLow = isCRB65Mode ? currentScore == 0 : currentScore <= 1;
    final isModerate = isCRB65Mode ? (currentScore == 1 || currentScore == 2) : currentScore == 2;

    String dispositionTitle;
    String firstLineRx;
    String alternativeRx;
    String monitoring;

    if (isLow) {
      dispositionTitle = 'Outpatient Management (Health Center / OPD)';
      firstLineRx = '• Amoxicillin: 500 mg – 1 g PO TID for 5–7 days';
      alternativeRx =
          '• Clarithromycin: 500 mg PO BID x 5 days\n• OR Azithromycin: 500 mg PO Day 1, then 250 mg PO daily for 4 days (especially if atypical or penicillin-allergic)';
      monitoring =
          '• Follow-up in 48–72 hours if no improvement.\n• Return immediately if difficulty breathing, cyanosis, or chest indrawing.';
    } else if (isModerate) {
      dispositionTitle = 'Hospital Ward Admission or Supervised Day-Care';
      firstLineRx =
          '• Amoxicillin-Clavulanate: 1 g (875/125 mg) PO BID + Clarithromycin 500 mg PO BID\n• OR Ceftriaxone: 1 g IV once daily + Azithromycin 500 mg PO daily';
      alternativeRx =
          '• Ampicillin-Sulbactam: 1.5 g IV q6h + Macrolide\n• Levofloxacin: 500 mg PO/IV once daily (if severe beta-lactam allergy)';
      monitoring =
          '• Monitor vitals (SpO2, RR, BP, Temp) every 4 hours.\n• Supplemental oxygen to maintain SpO2 ≥ 94% (or ≥ 88–92% in COPD).\n• Switch to oral antibiotics once afebrile for 24–48 hours.';
    } else {
      dispositionTitle = 'Urgent Inpatient Admission / ICU Evaluation';
      firstLineRx =
          '• Ceftriaxone: 1–2 g IV daily + Azithromycin 500 mg IV/PO daily\n• OR Cefotaxime: 2 g IV q8h + Clarithromycin 500 mg PO/IV BID';
      alternativeRx =
          '• If Pseudomonas risk (structural lung disease/bronchiectasis): Piperacillin-Tazobactam 4.5 g IV q6h OR Ceftazidime 2 g IV q8h + Ciprofloxacin 400 mg IV q12h';
      monitoring =
          '• Immediate blood culture before starting antibiotics (do not delay Rx > 1 hour).\n• Arterial blood gas (ABG) and chest X-ray.\n• Sepsis fluid resuscitation with Ringer\'s Lactate or Normal Saline 30 mL/kg.\n• Assess for mechanical ventilation or vasopressor support.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medical_services_outlined, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Ethiopian STG Management Protocol',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dispositionTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              const Text(
                'First-Line Regimen (EFDA / FMOH):',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.accentTeal),
              ),
              const SizedBox(height: 2),
              Text(firstLineRx, style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 8),
              const Text(
                'Alternative / Penicillin-Allergic Regimen:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.accentOrange),
              ),
              const SizedBox(height: 2),
              Text(alternativeRx, style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 8),
              const Text(
                'Supportive Care & Monitoring:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(monitoring, style: const TextStyle(fontSize: 12, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
