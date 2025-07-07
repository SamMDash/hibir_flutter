import 'package:flutter/material.dart';

class WellsScoreCalculator extends StatefulWidget {
  const WellsScoreCalculator({super.key});

  @override
  State<WellsScoreCalculator> createState() => _WellsScoreCalculatorState();
}

class _WellsScoreCalculatorState extends State<WellsScoreCalculator> {
  Map<String, bool> checked = {
    'paralysis': false,
    'bedridden': false,
    'tenderness': false,
    'swellingLeg': false,
    'calfSwelling': false,
    'pittingEdema': false,
    'collateralVeins': false,
    'activeCancer': false,
    'alternativeDiagnosis': false,
  };

  int calculateScore() {
    int score = 0;

    if (checked['paralysis']!) score += 1;
    if (checked['bedridden']!) score += 1;
    if (checked['tenderness']!) score += 1;
    if (checked['swellingLeg']!) score += 1;
    if (checked['calfSwelling']!) score += 1;
    if (checked['pittingEdema']!) score += 1;
    if (checked['collateralVeins']!) score += 1;
    if (checked['activeCancer']!) score += 1;
    if (checked['alternativeDiagnosis']!) score -= 2;

    return score;
  }

  String getRiskLevel(int score) {
    if (score >= 3) return "High probability of DVT";
    if (score >= 1) return "Moderate probability";
    return "Low probability";
  }

  Color getRiskColor(int score) {
    if (score >= 3) return Colors.red;
    if (score >= 1) return Colors.orange;
    return Colors.green;
  }

  String getCheckboxLabel(String key) {
    const labels = {
      'paralysis': "Paralysis, paresis, or recent orthopedic casting of lower extremity (1 point)",
      'bedridden': "Recently bedridden (more than 3 days) or major surgery within past 4 weeks (1 point)",
      'tenderness': "Localized tenderness in deep vein system (1 point)",
      'swellingLeg': "Swelling of entire leg (1 point)",
      'calfSwelling': "Calf swelling 3 cm greater than other leg (1 point)",
      'pittingEdema': "Pitting edema greater in the symptomatic leg (1 point)",
      'collateralVeins': "Collateral non-varicose superficial veins (1 point)",
      'activeCancer': "Active cancer or cancer treated within 6 months (1 point)",
      'alternativeDiagnosis': "Alternative diagnosis more likely than DVT (-2 points)",
    };

    return labels[key] ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final riskLevel = getRiskLevel(score);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wells Score for DVT'),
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
                      'Wells Score for DVT Risk',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ...checked.keys.map((key) => _buildCheckboxItem(key)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: getRiskColor(score).withAlpha(26),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Total Score: $score',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: getRiskColor(score),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Risk Level: $riskLevel',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'DVT: deep vein thrombosis.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxItem(String key) {
    return CheckboxListTile(
      title: Text(
        getCheckboxLabel(key),
        style: const TextStyle(fontSize: 14),
      ),
      value: checked[key],
      onChanged: (value) {
        setState(() {
          checked[key] = value ?? false;
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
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
              'This calculator estimates the probability of deep vein thrombosis (DVT) based on clinical signs and symptoms. Ensure all checkboxes are selected for an accurate score.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
