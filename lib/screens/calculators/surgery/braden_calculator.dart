import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class BradenScoreCalculator extends StatefulWidget {
  const BradenScoreCalculator({super.key});

  @override
  State<BradenScoreCalculator> createState() => _BradenScoreCalculatorState();
}

class _BradenScoreCalculatorState extends State<BradenScoreCalculator> {
  String? sensoryPerception;
  String? moisture;
  String? activity;
  String? mobility;
  String? nutrition;
  String? frictionShear;

  final List<CalculatorOption> sensoryOptions = [
    CalculatorOption(label: "Completely limited (1 point)", value: "1"),
    CalculatorOption(label: "Very limited (2 points)", value: "2"),
    CalculatorOption(label: "Slightly limited (3 points)", value: "3"),
    CalculatorOption(label: "No limitation (4 points)", value: "4"),
  ];

  final List<CalculatorOption> moistureOptions = [
    CalculatorOption(label: "Constantly moist (1 point)", value: "1"),
    CalculatorOption(label: "Moist (2 points)", value: "2"),
    CalculatorOption(label: "Occasionally moist (3 points)", value: "3"),
    CalculatorOption(label: "Rarely moist (4 points)", value: "4"),
  ];

  final List<CalculatorOption> activityOptions = [
    CalculatorOption(label: "Bedfast (1 point)", value: "1"),
    CalculatorOption(label: "Chairfast (2 points)", value: "2"),
    CalculatorOption(label: "Slight limitation (3 points)", value: "3"),
    CalculatorOption(label: "No limitation (4 points)", value: "4"),
  ];

  final List<CalculatorOption> mobilityOptions = [
    CalculatorOption(label: "Immobile (1 point)", value: "1"),
    CalculatorOption(label: "Quite limited (2 points)", value: "2"),
    CalculatorOption(label: "Slight limitation (3 points)", value: "3"),
    CalculatorOption(label: "Normal mobility (4 points)", value: "4"),
  ];

  final List<CalculatorOption> nutritionOptions = [
    CalculatorOption(label: "Very poor (1 point)", value: "1"),
    CalculatorOption(label: "Inadequate (2 points)", value: "2"),
    CalculatorOption(label: "Adequate (3 points)", value: "3"),
    CalculatorOption(label: "Excellent (4 points)", value: "4"),
  ];

  final List<CalculatorOption> frictionShearOptions = [
    CalculatorOption(label: "Significant problem (1 point)", value: "1"),
    CalculatorOption(label: "Potential problem (2 points)", value: "2"),
    CalculatorOption(label: "No apparent problem (3 points)", value: "3"),
  ];

  int calculateScore() {
    int score = 0;

    if (sensoryPerception != null) score += int.parse(sensoryPerception!);
    if (moisture != null) score += int.parse(moisture!);
    if (activity != null) score += int.parse(activity!);
    if (mobility != null) score += int.parse(mobility!);
    if (nutrition != null) score += int.parse(nutrition!);
    if (frictionShear != null) score += int.parse(frictionShear!);

    return score;
  }

  String getRiskLevel(int score) {
    if (score <= 9) return "Very High Risk";
    if (score <= 12) return "High Risk";
    if (score <= 14) return "Moderate Risk";
    if (score <= 18) return "Mild Risk";
    return "No Risk";
  }

  Color getRiskColor(int score) {
    if (score <= 9) return Colors.red.shade700;
    if (score <= 12) return Colors.red.shade400;
    if (score <= 14) return Colors.orange;
    if (score <= 18) return Colors.yellow.shade700;
    return Colors.green;
  }

  bool get allFieldsSelected =>
      sensoryPerception != null &&
      moisture != null &&
      activity != null &&
      mobility != null &&
      nutrition != null &&
      frictionShear != null;

  void _clearAll() {
    setState(() {
      sensoryPerception = null;
      moisture = null;
      activity = null;
      mobility = null;
      nutrition = null;
      frictionShear = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final riskLevel = getRiskLevel(score);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Braden Score Calculator'),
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
                colors: [Colors.purple.shade50, Colors.deepPurple.shade50],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple.shade400,
                        Colors.deepPurple.shade600,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.health_and_safety,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Braden Score',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Pressure Ulcer Risk Assessment',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.assessment,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Risk Factors Assessment',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        CalculatorOptionButton(
                          selectedValue: sensoryPerception,
                          placeholder: "Select Sensory Perception",
                          options: sensoryOptions,
                          onSelected: (value) =>
                              setState(() => sensoryPerception = value),
                        ),
                        CalculatorOptionButton(
                          selectedValue: moisture,
                          placeholder: "Select Moisture",
                          options: moistureOptions,
                          onSelected: (value) =>
                              setState(() => moisture = value),
                        ),
                        CalculatorOptionButton(
                          selectedValue: activity,
                          placeholder: "Select Activity",
                          options: activityOptions,
                          onSelected: (value) =>
                              setState(() => activity = value),
                        ),
                        CalculatorOptionButton(
                          selectedValue: mobility,
                          placeholder: "Select Mobility",
                          options: mobilityOptions,
                          onSelected: (value) =>
                              setState(() => mobility = value),
                        ),
                        CalculatorOptionButton(
                          selectedValue: nutrition,
                          placeholder: "Select Nutrition",
                          options: nutritionOptions,
                          onSelected: (value) =>
                              setState(() => nutrition = value),
                        ),
                        CalculatorOptionButton(
                          selectedValue: frictionShear,
                          placeholder: "Select Friction & Shear",
                          options: frictionShearOptions,
                          onSelected: (value) =>
                              setState(() => frictionShear = value),
                        ),
                        if (allFieldsSelected) ...[
                          const SizedBox(height: 20),
                          OutlinedButton.icon(
                            onPressed: _clearAll,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Clear All'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (allFieldsSelected) ...[
                  const SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            getRiskColor(score).withValues(alpha: 0.1),
                            getRiskColor(score).withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      getRiskColor(score),
                                      getRiskColor(
                                        score,
                                      ).withValues(alpha: 0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  score <= 12
                                      ? Icons.warning
                                      : Icons.check_circle,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Risk Assessment Results',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: getRiskColor(score),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Braden Score',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$score / 23',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: getRiskColor(score),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Risk Level',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                riskLevel,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: getRiskColor(score),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInterpretationCard(),
                ],
              ],
            ),
          ),
        ],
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
              'The Braden Scale assesses risk factors for pressure sore development. Lower scores indicate higher risk.',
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
              'Risk Level Interpretation:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• ≤9: Very High Risk', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 10-12: High Risk', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text(
              '• 13-14: Moderate Risk',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text('• 15-18: Mild Risk', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 19-23: No Risk', style: TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
