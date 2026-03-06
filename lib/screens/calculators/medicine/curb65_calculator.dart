import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class Curb65Calculator extends StatefulWidget {
  const Curb65Calculator({super.key});

  @override
  State<Curb65Calculator> createState() => _Curb65CalculatorState();
}

class _Curb65CalculatorState extends State<Curb65Calculator> {
  String? confusion;
  final TextEditingController _ureaController = TextEditingController();
  final TextEditingController _respiratoryRateController =
      TextEditingController();
  final TextEditingController _bloodPressureController =
      TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  int? score;

  final List<CalculatorOption> confusionOptions = [
    CalculatorOption(label: "Yes (1 point)", value: "yes"),
    CalculatorOption(label: "No (0 points)", value: "no"),
  ];

  void calculateScore() {
    int totalScore = 0;

    if (confusion == "yes") totalScore += 1;

    final ureaValue = double.tryParse(_ureaController.text);
    if (ureaValue != null && ureaValue > 7) totalScore += 1;

    final respiratoryRateValue = double.tryParse(
      _respiratoryRateController.text,
    );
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
    switch (score) {
      case 0:
      case 1:
        return "Low severity (risk of death <3%)";
      case 2:
        return "Moderate severity (risk of death 9%)";
      case 3:
      case 4:
      case 5:
        return "High severity (risk of death 15 to 40%)";
      default:
        return "Invalid score";
    }
  }

  Color getSeverityColor(int score) {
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

  bool get allFieldsFilled =>
      confusion != null &&
      _ureaController.text.isNotEmpty &&
      _respiratoryRateController.text.isNotEmpty &&
      _bloodPressureController.text.isNotEmpty &&
      _ageController.text.isNotEmpty;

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
    return Scaffold(
      appBar: AppBar(title: const Text('CURB-65 Calculator'), elevation: 0),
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
                    gradient: LinearGradient(
                      colors: [AppTheme.accentBlue, AppTheme.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentBlue.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.medical_services,
                    size: 36,
                    color: AppTheme.cardLight,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'CURB-65 Score',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentBlue.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Pneumonia Severity Assessment',
                  style: theme.textTheme.bodyMedium?.copyWith(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                Icons.medical_information,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Risk Factors',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        CalculatorOptionButton(
                          selectedValue: confusion,
                          placeholder: "Select Confusion Status",
                          options: confusionOptions,
                          onSelected: (value) =>
                              setState(() => confusion = value),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _ureaController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Blood Urea Nitrogen (mmol/L)',
                            hintText: 'Enter BUN value',
                            prefixIcon: const Icon(Icons.bloodtype),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _respiratoryRateController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Respiratory Rate (breaths/min)',
                            hintText: 'Enter respiratory rate',
                            prefixIcon: const Icon(Icons.air),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _bloodPressureController,
                          decoration: InputDecoration(
                            labelText: 'Blood Pressure (systolic/diastolic)',
                            hintText: 'e.g., 120/80',
                            prefixIcon: const Icon(Icons.favorite),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Age (years)',
                            hintText: 'Enter age',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: FilledButton.icon(
                                onPressed: allFieldsFilled
                                    ? calculateScore
                                    : null,
                                icon: const Icon(Icons.calculate),
                                label: const Text('Calculate'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _clearAll,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Clear'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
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
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            getSeverityColor(score!).withValues(alpha: 0.1),
                            getSeverityColor(score!).withValues(alpha: 0.05),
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
                                      getSeverityColor(score!),
                                      getSeverityColor(
                                        score!,
                                      ).withValues(alpha: 0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  score! <= 1
                                      ? Icons.check_circle
                                      : score! == 2
                                      ? Icons.info
                                      : Icons.warning,
                                  color: AppTheme.cardLight,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Assessment Results',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: getSeverityColor(score!),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildResultItem(
                            'CURB-65 Score',
                            '$score / 5',
                            getSeverityColor(score!),
                            isHighlight: true,
                          ),
                          const Divider(height: 24),
                          _buildResultItem(
                            'Severity Level',
                            getSeverityInterpretation(score!),
                            getSeverityColor(score!),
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

  Widget _buildResultItem(
    String label,
    String value,
    Color color, {
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isHighlight ? 15 : 14,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
            color: color,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.right,
        ),
      ],
    );
  }
}
