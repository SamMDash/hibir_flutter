import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class SofaScoreCalculator extends StatefulWidget {
  const SofaScoreCalculator({super.key});

  @override
  State<SofaScoreCalculator> createState() => _SofaScoreCalculatorState();
}

class _SofaScoreCalculatorState extends State<SofaScoreCalculator> {
  String? paO2FiO2;
  String? platelets;
  String? bilirubin;
  String? bloodPressure;
  String? gcs;
  String? creatinine;

  final List<CalculatorOption> paO2FiO2Options = [
    CalculatorOption(label: ">400 mmHg (0 points)", value: "0"),
    CalculatorOption(label: "301 to 400 mmHg (1 point)", value: "1"),
    CalculatorOption(label: "≤300 mmHg (2 points)", value: "2"),
    CalculatorOption(label: "101 to 200 mmHg with ventilatory support (3 points)", value: "3"),
    CalculatorOption(label: "≤100 mmHg with ventilatory support (4 points)", value: "4"),
  ];

  final List<CalculatorOption> plateletsOptions = [
    CalculatorOption(label: ">150 x10³/mm³ (0 points)", value: "0"),
    CalculatorOption(label: "101 to 150 x10³/mm³ (1 point)", value: "1"),
    CalculatorOption(label: "51 to 100 x10³/mm³ (2 points)", value: "2"),
    CalculatorOption(label: "21 to 50 x10³/mm³ (3 points)", value: "3"),
    CalculatorOption(label: "≤20 x10³/mm³ (4 points)", value: "4"),
  ];

  final List<CalculatorOption> bilirubinOptions = [
    CalculatorOption(label: "<1.2 mg/dL (0 points)", value: "0"),
    CalculatorOption(label: "1.2 to 1.9 mg/dL (1 point)", value: "1"),
    CalculatorOption(label: "2 to 5.9 mg/dL (2 points)", value: "2"),
    CalculatorOption(label: "6 to 11.9 mg/dL (3 points)", value: "3"),
    CalculatorOption(label: ">12 mg/dL (4 points)", value: "4"),
  ];

  final List<CalculatorOption> bloodPressureOptions = [
    CalculatorOption(label: "Hypotension absent (0 points)", value: "0"),
    CalculatorOption(label: "Mean arterial pressure <70 mmHg (1 point)", value: "1"),
    CalculatorOption(label: "On dopamine ≤5 mcg/kg/min or any dobutamine (2 points)", value: "2"),
    CalculatorOption(label: "On dopamine >5 mcg/kg/min, epinephrine ≤0.1 mcg/kg/min, or norepinephrine ≤0.1 mcg/kg/min (3 points)", value: "3"),
    CalculatorOption(label: "On dopamine >15 mcg/kg/min, epinephrine >0.1 mcg/kg/min, or norepinephrine >0.1 mcg/kg/min (4 points)", value: "4"),
  ];

  final List<CalculatorOption> gcsOptions = [
    CalculatorOption(label: "15 (0 points)", value: "0"),
    CalculatorOption(label: "13 to 14 (1 point)", value: "1"),
    CalculatorOption(label: "10 to 12 (2 points)", value: "2"),
    CalculatorOption(label: "6 to 9 (3 points)", value: "3"),
    CalculatorOption(label: "<6 (4 points)", value: "4"),
  ];

  final List<CalculatorOption> creatinineOptions = [
    CalculatorOption(label: "<1.2 mg/dL (0 points)", value: "0"),
    CalculatorOption(label: "1.2 to 1.9 mg/dL (1 point)", value: "1"),
    CalculatorOption(label: "2 to 3.4 mg/dL (2 points)", value: "2"),
    CalculatorOption(label: "3.5 to 4.9 mg/dL (3 points)", value: "3"),
    CalculatorOption(label: ">5 mg/dL (4 points)", value: "4"),
  ];

  int calculateScore() {
    int score = 0;
    
    if (paO2FiO2 != null) score += int.parse(paO2FiO2!);
    if (platelets != null) score += int.parse(platelets!);
    if (bilirubin != null) score += int.parse(bilirubin!);
    if (bloodPressure != null) score += int.parse(bloodPressure!);
    if (gcs != null) score += int.parse(gcs!);
    if (creatinine != null) score += int.parse(creatinine!);
    
    return score;
  }

  String getInterpretation(int score) {
    if (score <= 6) return "Low risk of mortality";
    if (score <= 9) return "Intermediate risk of mortality";
    if (score <= 12) return "High risk of mortality";
    return "Very high risk of mortality";
  }

  Color getScoreColor(int score) {
    if (score <= 6) return Colors.green;
    if (score <= 9) return Colors.orange;
    if (score <= 12) return Colors.red.shade400;
    return Colors.red.shade700;
  }

  bool get allFieldsSelected => 
      paO2FiO2 != null &&
      platelets != null &&
      bilirubin != null &&
      bloodPressure != null &&
      gcs != null &&
      creatinine != null;

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final interpretation = getInterpretation(score);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SOFA Score Calculator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildNoteCard(),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'SOFA Score Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorOptionButton(
                      selectedValue: paO2FiO2,
                      placeholder: "Select PaO2/FiO2",
                      options: paO2FiO2Options,
                      onSelected: (value) => setState(() => paO2FiO2 = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: platelets,
                      placeholder: "Select Platelets",
                      options: plateletsOptions,
                      onSelected: (value) => setState(() => platelets = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: bilirubin,
                      placeholder: "Select Bilirubin",
                      options: bilirubinOptions,
                      onSelected: (value) => setState(() => bilirubin = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: bloodPressure,
                      placeholder: "Select Blood Pressure",
                      options: bloodPressureOptions,
                      onSelected: (value) => setState(() => bloodPressure = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: gcs,
                      placeholder: "Select Glasgow Coma Scale",
                      options: gcsOptions,
                      onSelected: (value) => setState(() => gcs = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: creatinine,
                      placeholder: "Select Creatinine",
                      options: creatinineOptions,
                      onSelected: (value) => setState(() => creatinine = value),
                    ),
                    if (allFieldsSelected) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: getScoreColor(score).withAlpha(26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'SOFA Score: $score',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: getScoreColor(score),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              interpretation,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildInterpretationCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'The SOFA score is used to assess the severity of organ dysfunction. It evaluates respiratory, coagulation, liver, cardiovascular, neurological, and renal functions.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInterpretationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Score Interpretation:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• 0-6: Low risk of mortality', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 7-9: Intermediate risk of mortality', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 10-12: High risk of mortality', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• >12: Very high risk of mortality', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Text(
              'Parameters:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text('• Respiratory: PaO2/FiO2 ratio', style: TextStyle(fontSize: 13)),
            const Text('• Coagulation: Platelet count', style: TextStyle(fontSize: 13)),
            const Text('• Liver: Bilirubin level', style: TextStyle(fontSize: 13)),
            const Text('• Cardiovascular: Blood pressure/vasopressors', style: TextStyle(fontSize: 13)),
            const Text('• Neurological: Glasgow Coma Scale', style: TextStyle(fontSize: 13)),
            const Text('• Renal: Creatinine level', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
