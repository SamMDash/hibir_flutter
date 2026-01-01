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
      'paralysis':
          "Paralysis, paresis, or recent orthopedic casting of lower extremity (1 point)",
      'bedridden':
          "Recently bedridden (more than 3 days) or major surgery within past 4 weeks (1 point)",
      'tenderness': "Localized tenderness in deep vein system (1 point)",
      'swellingLeg': "Swelling of entire leg (1 point)",
      'calfSwelling': "Calf swelling 3 cm greater than other leg (1 point)",
      'pittingEdema': "Pitting edema greater in the symptomatic leg (1 point)",
      'collateralVeins': "Collateral non-varicose superficial veins (1 point)",
      'activeCancer':
          "Active cancer or cancer treated within 6 months (1 point)",
      'alternativeDiagnosis':
          "Alternative diagnosis more likely than DVT (-2 points)",
    };

    return labels[key] ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final riskLevel = getRiskLevel(score);

    return Scaffold(
      appBar: AppBar(title: const Text('Wells Score for DVT'), elevation: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade50, Colors.indigo.shade50],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.indigo.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.3),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.assignment,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Wells Score for DVT',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Deep Vein Thrombosis Risk Assessment',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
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
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Clinical Signs & Symptoms',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        ...checked.keys.map((key) => _buildCheckboxItem(key)),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.calculate),
                          label: const Text('Auto Calculate'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          getRiskColor(score).withValues(alpha: 0.1),
                          getRiskColor(score).withValues(alpha: 0.05),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                getRiskColor(score),
                                getRiskColor(score).withValues(alpha: 0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: getRiskColor(
                                  score,
                                ).withValues(alpha: 0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            score >= 3
                                ? Icons.error
                                : score >= 1
                                ? Icons.warning
                                : Icons.check_circle,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Total Score: $score',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: getRiskColor(score),
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Risk Level: $riskLevel',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'DVT: deep vein thrombosis.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[600],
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
        ],
      ),
    );
  }

  Widget _buildCheckboxItem(String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: CheckboxListTile(
        title: Text(
          getCheckboxLabel(key),
          style: const TextStyle(fontSize: 13),
        ),
        value: checked[key],
        onChanged: (value) {
          setState(() {
            checked[key] = value ?? false;
          });
        },
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This calculator estimates DVT probability based on clinical findings. Ensure all checkboxes are evaluated for accuracy.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
