import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class WFHCalculatorImproved extends StatefulWidget {
  const WFHCalculatorImproved({super.key});

  @override
  State<WFHCalculatorImproved> createState() => _WFHCalculatorImprovedState();
}

class _WFHCalculatorImprovedState extends State<WFHCalculatorImproved> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  
  String? _selectedSex;
  GrowthAssessment? _assessment;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Male", value: "Male"),
    CalculatorOption(label: "Female", value: "Female"),
  ];

  Color getResultColor(String severity) {
    switch (severity) {
      case 'Severe': return Colors.red;
      case 'Moderate': return Colors.orange;
      case 'High': return Colors.orange;
      default: return Colors.green;
    }
  }

  String getWastingStatus(double percentile) {
    if (percentile < 3) return "Severely wasted - immediate intervention required";
    if (percentile < 10) return "Moderately wasted - nutritional support needed";
    if (percentile >= 97) return "Overweight - dietary counseling recommended";
    return "Normal weight for height";
  }

  String getMalnutritionRisk(double percentile) {
    if (percentile < 3) return "Very high risk - emergency nutrition protocol";
    if (percentile < 10) return "High risk - therapeutic feeding program";
    if (percentile >= 97) return "Risk of metabolic complications";
    return "Low risk";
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

    final height = double.tryParse(_heightController.text);
    if (height == null || height <= 0) {
      _showErrorDialog("Please enter a valid height.");
      return;
    }

    // WHO WFH standards typically cover 45-120 cm
    if (height < 45 || height > 120) {
      _showErrorDialog("Height must be between 45-120 cm for WHO weight-for-height standards.");
      return;
    }

    if (weight < 1 || weight > 30) {
      _showErrorDialog("Weight must be between 1-30 kg for meaningful assessment.");
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      final assessment = await GrowthDataService.assessGrowth(
        _selectedSex!, 
        height.round(), 
        'wfh', 
        weight
      );
      
      if (assessment == null) {
        _showErrorDialog("No growth standard data found for the given height. Please ensure height is between 45-120 cm.");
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
      _weightController.clear();
      _heightController.clear();
      _selectedSex = null;
      _assessment = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight for Height'),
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
                      'Weight for Height Calculator',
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
                    CalculatorInputField(
                      controller: _heightController,
                      label: 'Height',
                      keyboardType: TextInputType.number,
                      suffixText: 'cm',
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
              _buildWastingCard(),
              const SizedBox(height: 16),
              _buildRiskCard(),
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
              'Weight-for-height indicates current nutritional status and is most sensitive to short-term changes in food intake or illness. It identifies children with acute malnutrition (wasting).',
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

  Widget _buildWastingCard() {
    final assessment = _assessment!;
    final statusText = getWastingStatus(assessment.percentile);
    final isWasted = assessment.percentile < 10;
    
    return Card(
      color: isWasted ? Colors.red.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isWasted ? Icons.warning : Icons.check_circle,
                  color: isWasted ? Colors.red : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Acute Malnutrition Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isWasted ? Colors.red.shade700 : Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isWasted ? FontWeight.w600 : FontWeight.normal,
                color: isWasted ? Colors.red.shade700 : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskCard() {
    final assessment = _assessment!;
    final riskText = getMalnutritionRisk(assessment.percentile);
    final isHighRisk = assessment.percentile < 10;
    
    return Card(
      color: isHighRisk ? Colors.orange.shade50 : Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isHighRisk ? Icons.priority_high : Icons.security,
                  color: isHighRisk ? Colors.orange : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Clinical Risk Assessment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isHighRisk ? Colors.orange.shade700 : Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              riskText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isHighRisk ? Colors.orange.shade700 : Colors.green.shade700,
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
            _buildMeasurementRow('Current Height', '${_heightController.text} cm'),
            _buildMeasurementRow('WHO Median Weight (50th percentile)', '${assessment.median.toStringAsFixed(1)} kg'),
            _buildMeasurementRow('Z-Score', assessment.zScore.toStringAsFixed(2)),
            _buildMeasurementRow('Percentile', '${assessment.percentile.toStringAsFixed(1)}%'),
            if (assessment.dataPoint.day != double.tryParse(_heightController.text)?.round()) ...[
              const SizedBox(height: 8),
              Text(
                'Note: Used WHO data for ${assessment.dataPoint.day} cm height',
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
              'WHO Growth Standards - Weight for Height',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• <3rd percentile: Severely wasted (emergency intervention)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 3rd-10th percentile: Moderately wasted (therapeutic feeding)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 10th-90th percentile: Normal weight for height', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 90th-97th percentile: Risk of overweight', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• ≥97th percentile: Overweight (obesity risk)', style: TextStyle(fontSize: 14)),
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
            const Text('Weight-for-height reflects current nutritional status and is the best indicator of acute malnutrition (wasting). It is particularly useful during emergencies and for monitoring short-term changes in nutritional status.', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
