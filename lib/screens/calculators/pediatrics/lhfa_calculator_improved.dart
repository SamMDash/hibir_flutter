import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class LHFACalculatorImproved extends StatefulWidget {
  const LHFACalculatorImproved({super.key});

  @override
  State<LHFACalculatorImproved> createState() => _LHFACalculatorImprovedState();
}

class _LHFACalculatorImprovedState extends State<LHFACalculatorImproved> {
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _lengthHeightController = TextEditingController();
  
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

  String getMeasurementType() {
    final ageInDays = calculateAgeInDays();
    return ageInDays < 730 ? 'Length (recumbent)' : 'Height (standing)'; // 2 years = 730 days
  }

  String getGrowthStatus(double percentile) {
    if (percentile < 3) return "Severely stunted - chronic malnutrition";
    if (percentile < 10) return "Moderately stunted - nutritional intervention needed";
    if (percentile >= 97) return "Tall stature - consider endocrine evaluation if extreme";
    return "Normal linear growth";
  }

  Future<void> _calculate() async {
    if (_selectedSex == null) {
      _showErrorDialog("Please select sex.");
      return;
    }

    final lengthHeight = double.tryParse(_lengthHeightController.text);
    if (lengthHeight == null || lengthHeight <= 0) {
      _showErrorDialog("Please enter a valid length/height.");
      return;
    }

    final ageInDays = calculateAgeInDays();
    if (ageInDays < 0 || ageInDays > 1856) { // WHO standards up to ~5 years
      _showErrorDialog("Age must be between 0 and 5 years for WHO length/height-for-age standards.");
      return;
    }

    if (lengthHeight < 30 || lengthHeight > 150) {
      _showErrorDialog("Length/height must be between 30-150 cm for meaningful assessment.");
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      final assessment = await GrowthDataService.assessGrowth(
        _selectedSex!, 
        ageInDays, 
        'lhfa', 
        lengthHeight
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
      _lengthHeightController.clear();
      _selectedSex = null;
      _assessment = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Length/Height for Age'),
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
                      'Length/Height for Age Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorInputField(
                      controller: _lengthHeightController,
                      label: getMeasurementType(),
                      keyboardType: TextInputType.number,
                      suffixText: 'cm',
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
              _buildGrowthCard(),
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
              'Measurement Guidelines:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Length (recumbent): Children < 2 years, measured lying down\n• Height (standing): Children ≥ 2 years, measured standing upright\n• Use appropriate measuring board/stadiometer for accuracy',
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

  Widget _buildGrowthCard() {
    final assessment = _assessment!;
    final statusText = getGrowthStatus(assessment.percentile);
    final isStunted = assessment.percentile < 10;
    
    return Card(
      color: isStunted ? Colors.red.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isStunted ? Icons.warning : Icons.trending_up,
                  color: isStunted ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Linear Growth Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isStunted ? Colors.red.shade700 : Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isStunted ? FontWeight.w600 : FontWeight.normal,
                color: isStunted ? Colors.red.shade700 : Colors.grey.shade700,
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
            _buildMeasurementRow('Current ${getMeasurementType()}', '${assessment.measurement.toStringAsFixed(1)} cm'),
            _buildMeasurementRow('WHO Median (50th percentile)', '${assessment.median.toStringAsFixed(1)} cm'),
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
              'WHO Growth Standards - Length/Height for Age',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• <3rd percentile: Severely stunted (chronic malnutrition)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 3rd-10th percentile: Moderately stunted', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 10th-90th percentile: Normal height for age', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 90th-97th percentile: Above average height', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• ≥97th percentile: Tall stature (consider evaluation)', style: TextStyle(fontSize: 14)),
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
            const Text('Height-for-age reflects cumulative linear growth and indicates chronic nutritional status. Stunting results from prolonged inadequate nutrition or repeated illness and has long-term consequences for cognitive and physical development.', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
