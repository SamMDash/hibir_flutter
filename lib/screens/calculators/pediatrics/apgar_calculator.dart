import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class ApgarCalculator extends StatefulWidget {
  const ApgarCalculator({super.key});

  @override
  State<ApgarCalculator> createState() => _ApgarCalculatorState();
}

class _ApgarCalculatorState extends State<ApgarCalculator> {
  String? heartRate;
  String? lungMaturity;
  String? muscleTone;
  String? skinColor;
  String? reflexResponse;
  int? totalScore;

  final List<CalculatorOption> heartRateOptions = [
    CalculatorOption(label: "100 beats/minute or more (2 points)", value: "2"),
    CalculatorOption(label: "Less than 100 (1 point)", value: "1"),
    CalculatorOption(label: "None (0 points)", value: "0"),
  ];

  final List<CalculatorOption> lungMaturityOptions = [
    CalculatorOption(label: "Regular breathing (2 points)", value: "2"),
    CalculatorOption(label: "Irregular (1 point)", value: "1"),
    CalculatorOption(label: "None (0 points)", value: "0"),
  ];

  final List<CalculatorOption> muscleToneOptions = [
    CalculatorOption(label: "Active (2 points)", value: "2"),
    CalculatorOption(label: "Moderate (1 point)", value: "1"),
    CalculatorOption(label: "Limp (0 points)", value: "0"),
  ];

  final List<CalculatorOption> skinColorOptions = [
    CalculatorOption(label: "Pink (2 points)", value: "2"),
    CalculatorOption(label: "Bluish extremities (1 point)", value: "1"),
    CalculatorOption(label: "Totally blue (0 points)", value: "0"),
  ];

  final List<CalculatorOption> reflexResponseOptions = [
    CalculatorOption(label: "Crying (2 points)", value: "2"),
    CalculatorOption(label: "Whimpering (1 point)", value: "1"),
    CalculatorOption(label: "Silence (0 points)", value: "0"),
  ];

  void calculateApgarScore() {
    if (heartRate != null && lungMaturity != null && muscleTone != null && 
        skinColor != null && reflexResponse != null) {
      final score = [
        int.parse(heartRate!),
        int.parse(lungMaturity!),
        int.parse(muscleTone!),
        int.parse(skinColor!),
        int.parse(reflexResponse!),
      ].reduce((a, b) => a + b);

      setState(() {
        totalScore = score;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all fields.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  String getApgarInterpretation(int score) {
    if (score >= 7) return "Normal";
    if (score >= 4) return "Mild distress";
    return "Severe distress";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apgar Score Calculator'),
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
                      'Apgar Score Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorOptionButton(
                      selectedValue: heartRate,
                      placeholder: "Select Heart Rate",
                      options: heartRateOptions,
                      onSelected: (value) => setState(() => heartRate = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: lungMaturity,
                      placeholder: "Select Respiratory Effort",
                      options: lungMaturityOptions,
                      onSelected: (value) => setState(() => lungMaturity = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: muscleTone,
                      placeholder: "Select Muscle Tone",
                      options: muscleToneOptions,
                      onSelected: (value) => setState(() => muscleTone = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: skinColor,
                      placeholder: "Select Skin Color",
                      options: skinColorOptions,
                      onSelected: (value) => setState(() => skinColor = value),
                    ),
                    CalculatorOptionButton(
                      selectedValue: reflexResponse,
                      placeholder: "Select Reflex Response",
                      options: reflexResponseOptions,
                      onSelected: (value) => setState(() => reflexResponse = value),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: calculateApgarScore,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        'Calculate Apgar Score',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    if (totalScore != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: totalScore! >= 7 
                              ? Colors.green.shade50 
                              : totalScore! >= 4 
                                  ? Colors.orange.shade50
                                  : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Apgar Score: $totalScore',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: totalScore! >= 7 
                                    ? Colors.green.shade700
                                    : totalScore! >= 4 
                                        ? Colors.orange.shade700
                                        : Colors.red.shade700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              getApgarInterpretation(totalScore!),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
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
              'This calculator helps evaluate the newborn\'s health condition based on the Apgar score. Select all options for an accurate result.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
