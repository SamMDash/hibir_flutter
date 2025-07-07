import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class CHA2DS2VAScCalculator extends StatefulWidget {
  const CHA2DS2VAScCalculator({super.key});

  @override
  State<CHA2DS2VAScCalculator> createState() => _CHA2DS2VAScCalculatorState();
}

class _CHA2DS2VAScCalculatorState extends State<CHA2DS2VAScCalculator> {
  String? sex;
  String? age;
  bool heartFailure = false;
  bool hypertension = false;
  bool diabetes = false;
  bool strokeHistory = false;
  bool vascularDisease = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Female (1 point)", value: "1"),
    CalculatorOption(label: "Male (0 points)", value: "0"),
  ];

  final List<CalculatorOption> ageOptions = [
    CalculatorOption(label: "≤64 years old (0 points)", value: "0"),
    CalculatorOption(label: "65 to 74 years old (1 point)", value: "1"),
    CalculatorOption(label: "≥75 years old (2 points)", value: "2"),
  ];

  int calculateScore() {
    int score = 0;
    if (sex == "1") score += 1;
    if (age == "1") score += 1;
    if (age == "2") score += 2;
    if (heartFailure) score += 1;
    if (hypertension) score += 1;
    if (diabetes) score += 1;
    if (strokeHistory) score += 2;
    if (vascularDisease) score += 1;
    return score;
  }

  String getStrokeRate(int score) {
    switch (score) {
      case 0: return "0.2% per year";
      case 1: return "0.6% per year";
      case 2: return "2.2% per year";
      case 3: return "3.2% per year";
      case 4: return "4.8% per year";
      case 5: return "7.2% per year";
      case 6: return "9.7% per year";
      case 7: return "11.1% per year";
      case 8: return "11% per year";
      case 9: return "12.2% per year";
      default: return "N/A";
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final strokeRate = getStrokeRate(score);
    final allSelected = sex != null && age != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHA2DS2-VASc Calculator'),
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
                      'CHA2DS2-VASc Stroke Risk Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorOptionButton(
                      selectedValue: sex,
                      placeholder: "Select Sex",
                      options: sexOptions,
                      onSelected: (value) => setState(() => sex = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: age,
                      placeholder: "Select Age",
                      options: ageOptions,
                      onSelected: (value) => setState(() => age = value),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Medical History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CalculatorToggleButton(
                      isSelected: heartFailure,
                      label: "Heart Failure (1 point)",
                      onTap: () => setState(() => heartFailure = !heartFailure),
                    ),
                    CalculatorToggleButton(
                      isSelected: hypertension,
                      label: "Hypertension (1 point)",
                      onTap: () => setState(() => hypertension = !hypertension),
                    ),
                    CalculatorToggleButton(
                      isSelected: diabetes,
                      label: "Diabetes Mellitus (1 point)",
                      onTap: () => setState(() => diabetes = !diabetes),
                    ),
                    CalculatorToggleButton(
                      isSelected: strokeHistory,
                      label: "History of Stroke, TIA, or Thromboembolism (2 points)",
                      onTap: () => setState(() => strokeHistory = !strokeHistory),
                    ),
                    CalculatorToggleButton(
                      isSelected: vascularDisease,
                      label: "Vascular Disease (1 point)",
                      onTap: () => setState(() => vascularDisease = !vascularDisease),
                    ),
                    if (allSelected) ...[
                      const Divider(height: 32),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Score: $score',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Unadjusted Stroke Rate: $strokeRate',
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
              'This calculator estimates stroke risk based on the CHA2DS2-VASc score. Make sure to select all options for an accurate result.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
