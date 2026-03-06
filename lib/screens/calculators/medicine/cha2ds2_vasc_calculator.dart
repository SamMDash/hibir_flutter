import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../constants/theme.dart';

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
      case 0:
        return "0.2% per year";
      case 1:
        return "0.6% per year";
      case 2:
        return "2.2% per year";
      case 3:
        return "3.2% per year";
      case 4:
        return "4.8% per year";
      case 5:
        return "7.2% per year";
      case 6:
        return "9.7% per year";
      case 7:
        return "11.1% per year";
      case 8:
        return "11% per year";
      case 9:
        return "12.2% per year";
      default:
        return "N/A";
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = calculateScore();
    final strokeRate = getStrokeRate(score);
    final allSelected = sex != null && age != null;

    return Scaffold(
      appBar: AppBar(title: const Text('CHA2DS2-VASc Score'), elevation: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Gradient header
          Container(
            padding: const EdgeInsets.all(24),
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
                    gradient: LinearGradient(
                      colors: [AppTheme.accentBlue, AppTheme.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentBlue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.medical_information,
                    size: 36,
                    color: AppTheme.cardLight,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'CHA2DS2-VASc Score',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Stroke risk assessment for atrial fibrillation',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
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
                                color: AppTheme.accentBlue.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.info_outline,
                                color: AppTheme.accentBlue,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Patient Information',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        CalculatorOptionButton(
                          selectedValue: sex,
                          placeholder: "Select Sex",
                          options: sexOptions,
                          onSelected: (value) => setState(() => sex = value),
                        ),
                        const SizedBox(height: 12),
                        CalculatorOptionButton(
                          selectedValue: age,
                          placeholder: "Select Age",
                          options: ageOptions,
                          onSelected: (value) => setState(() => age = value),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'Medical History',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        CalculatorToggleButton(
                          isSelected: heartFailure,
                          label: "Heart Failure (1 point)",
                          onTap: () =>
                              setState(() => heartFailure = !heartFailure),
                        ),
                        CalculatorToggleButton(
                          isSelected: hypertension,
                          label: "Hypertension (1 point)",
                          onTap: () =>
                              setState(() => hypertension = !hypertension),
                        ),
                        CalculatorToggleButton(
                          isSelected: diabetes,
                          label: "Diabetes Mellitus (1 point)",
                          onTap: () => setState(() => diabetes = !diabetes),
                        ),
                        CalculatorToggleButton(
                          isSelected: strokeHistory,
                          label:
                              "History of Stroke/TIA/Thromboembolism (2 points)",
                          onTap: () =>
                              setState(() => strokeHistory = !strokeHistory),
                        ),
                        CalculatorToggleButton(
                          isSelected: vascularDisease,
                          label: "Vascular Disease (1 point)",
                          onTap: () => setState(
                            () => vascularDisease = !vascularDisease,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (allSelected) ...[
                  const SizedBox(height: 20),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.accentBlue.withValues(alpha: 0.1),
                            AppTheme.secondaryColor.withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.accentBlue,
                                      AppTheme.secondaryColor,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.assessment,
                                  color: AppTheme.cardLight,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Risk Assessment Results',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.accentBlue.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Total Score: $score',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.cardLight,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Annual Stroke Rate',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.cardLight.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strokeRate,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.cardLight,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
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
}
