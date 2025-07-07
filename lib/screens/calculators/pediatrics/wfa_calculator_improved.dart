import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class WFACalculatorImproved extends StatefulWidget {
  const WFACalculatorImproved({super.key});

  @override
  State<WFACalculatorImproved> createState() => _WFACalculatorImprovedState();
}

class _WFACalculatorImprovedState extends State<WFACalculatorImproved> {
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  
  String? _selectedSex;
  GrowthAssessment? _assessment;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Male", value: "Male"),
    CalculatorOption(label: "Female", value: "Female"),
  ];

  int calculateAgeInDays() {
    final years = int.tryParse(_yearsController.text) ?? 0;
    final months = int.tryParse(_monthsController.text) ?? 0;
    final days = int.tryParse(_daysController.text) ?? 0;
    return years * 365 + months * 30 + days;
  }

  Color getResultColor(String severity) {
    switch (severity) {
      case 'Severe': return Colors.red;
      case 'Moderate': return Colors.orange;
      case 'High': return Colors.orange;
      default: return Colors.green;
    }
  }

  String getNutritionalStatus(double percentile) {
    if (percentile < 3) return "Severely underweight - urgent intervention needed";
    if (percentile < 10) return "Moderately underweight - nutritional support required";
    if (percentile >= 97) return "Overweight - dietary counseling recommended";
    return "Normal nutritional status";
  }

  Future<void> _calculate() async {
    if (_selectedSex == null) {
      _showErrorDialog("Please select sex.");
      return;
    }

    final weight = double.tryParse(_weightController.text);
    if (weight == null || weight <= 0) {
      _showErrorDialog("Please enter a valid weight.");
      return;
    }

    final ageInDays = calculateAgeInDays();
    if (ageInDays < 0 || ageInDays > 1856) { // WHO standards up to ~5 years
      _showErrorDialog("Age must be between 0 and 5 years for WHO weight-for-age standards.");
      return;
    }

    if (weight < 0.5 || weight > 50) {
      _showErrorDialog("Weight must be between 0.5-50 kg for meaningful assessment.");
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      final assessment = await GrowthDataService.assessGrowth(
        _selectedSex!, 
        ageInDays, 
        'wfa', 
        weight
      );
      
      if (assessment == null) {
        _showErrorDialog("No growth standard data found for the given age.");
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      setState(() {
        _assessment = assessment;
        _isCalculating = false;
      });
    } catch (e) {
      _showErrorDialog("Error calculating: $e");
      setState(() {
        _isCalculating = false;
      });
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _yearsController.clear();
      _monthsController.clear();
      _daysController.clear();
      _weightController.clear();
      _selectedSex = null;
      _assessment = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight for Age'),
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
                      'Weight for Age Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorInputField(
                      controller: _weightController,
                      label: 'Weight',
                      keyboardType: TextInputType.number,
                      suffixText: 'kg',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CalculatorInputField(
                            controller: _yearsController,
                            label: 'Years',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CalculatorInputField(
                            controller: _monthsController,
                            label: 'Months',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CalculatorInputField(
                            controller: _daysController,
                            label: 'Days',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CalculatorOptionButton(
                      selectedValue: _selectedSex,
                      placeholder: "Select Sex",
                      options: sexOptions,
                      onSelected: (value) => setState(() => _selectedSex = value),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _isCalculating ? null : _calculate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: _isCalculating 
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text('Calculate'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearAll,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Clear'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_assessment != null) ...[
              const SizedBox(height: 20),
              _buildResultsCard(),
              const SizedBox(height: 16),
              _buildNutritionalCard(),
              const SizedBox(height: 16),
              _buildDetailedResults(),
            ],
            const SizedBox(height: 16),
            _buildInfoCard(),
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
              'Clinical Note:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Weight-for-age is a composite measure of underweight, combining both acute and chronic malnutrition. It should be interpreted alongside height-for-age and weight-for-height.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final assessment = _assessment!;
    final color = getResultColor(assessment.severityLevel);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assessment Results',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withAlpha(51)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Interpretation:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          assessment.severityLevel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    assessment.interpretation,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionalCard() {
    final assessment = _assessment!;
    final statusText = getNutritionalStatus(assessment.percentile);
    final isUrgent = assessment.percentile < 3;
    
    return Card(
      color: isUrgent ? Colors.red.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isUrgent ? Icons.warning : Icons.info,
                  color: isUrgent ? Colors.red : Colors.blue,
                ),
                const SizedBox(width: 8),
                Text(
                  'Nutritional Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isUrgent ? Colors.red.shade700 : Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isUrgent ? FontWeight.w600 : FontWeight.normal,
                color: isUrgent ? Colors.red.shade700 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedResults() {
    final assessment = _assessment!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detailed Measurements',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            _buildMeasurementRow('Current Weight', '${assessment.measurement.toStringAsFixed(1)} kg'),
            _buildMeasurementRow('WHO Median (50th percentile)', '${assessment.median.toStringAsFixed(1)} kg'),
            _buildMeasurementRow('Z-Score', assessment.zScore.toStringAsFixed(2)),
            _buildMeasurementRow('Percentile', '${assessment.percentile.toStringAsFixed(1)}%'),
            if (assessment.dataPoint.day != calculateAgeInDays()) ...[
              const SizedBox(height: 8),
              Text(
                'Note: Used WHO data for ${assessment.dataPoint.day} days of age',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WHO Growth Standards - Weight for Age',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• <3rd percentile: Severely underweight (urgent intervention)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 3rd-10th percentile: Moderately underweight', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 10th-90th percentile: Normal weight for age', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 90th-97th percentile: Above average weight', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• ≥97th percentile: Overweight (risk of obesity)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Text(
              'Clinical Significance:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 4),
            const Text('Weight-for-age reflects past and present health and nutrition. Low values indicate underweight, which may result from inadequate food intake, disease, or both. It is a composite measure that should be interpreted with height-for-age and weight-for-height.', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
