import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class Curb65Calculator extends StatefulWidget {
  const Curb65Calculator({super.key});

  @override
  State<Curb65Calculator> createState() => _Curb65CalculatorState();
}

class _Curb65CalculatorState extends State<Curb65Calculator> {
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

    // Check for confusion
    if (confusion == "yes") totalScore += 1;

    // Check for urea level
    final ureaValue = double.tryParse(_ureaController.text);
    if (ureaValue != null && ureaValue > 7) totalScore += 1;

    // Check for respiratory rate
    final respiratoryRateValue = double.tryParse(_respiratoryRateController.text);
    if (respiratoryRateValue != null && respiratoryRateValue >= 30) totalScore += 1;

    // Check for blood pressure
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

    // Check for age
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
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
      case 4:
      case 5:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  bool get allFieldsFilled => 
      confusion != null &&
      _ureaController.text.isNotEmpty &&
      _respiratoryRateController.text.isNotEmpty &&
      _bloodPressureController.text.isNotEmpty &&
      _ageController.text.isNotEmpty;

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('CURB-65 Calculator'),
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
                      'CURB-65 Severity Score Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorOptionButton(
                      selectedValue: confusion,
                      placeholder: "Select Confusion",
                      options: confusionOptions,
                      onSelected: (value) => setState(() => confusion = value),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _ureaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Blood Urea Nitrogen (BUN) in mmol/L',
                        border: OutlineInputBorder(),
                        hintText: 'Enter BUN value',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _respiratoryRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Respiratory Rate (breaths/min)',
                        border: OutlineInputBorder(),
                        hintText: 'Enter respiratory rate',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _bloodPressureController,
                      decoration: const InputDecoration(
                        labelText: 'Blood Pressure (systolic/diastolic)',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., 120/80',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Age (years)',
                        border: OutlineInputBorder(),
                        hintText: 'Enter age',
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: allFieldsFilled ? calculateScore : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        'Calculate Score',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    if (score != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: getSeverityColor(score!).withAlpha(26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'CURB-65 Score: $score',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: getSeverityColor(score!),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              getSeverityInterpretation(score!),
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
            _buildNotesCard(),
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
              'The CURB-65 score assesses the severity of pneumonia based on clinical factors. Make sure to fill all fields for an accurate result.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Interpretation:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• 0 to 1 point: Low severity (risk of death <3%)',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              '• 2 points: Moderate severity (risk of death 9%)',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              '• 3 to 5 points: High severity (risk of death 15 to 40%)',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
