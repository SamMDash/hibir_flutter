import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class WFHCalculator extends StatefulWidget {
  const WFHCalculator({super.key});

  @override
  State<WFHCalculator> createState() => _WFHCalculatorState();
}

class _WFHCalculatorState extends State<WFHCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  
  String? _selectedSex;
  Map<String, dynamic>? _results;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Male", value: "Male"),
    CalculatorOption(label: "Female", value: "Female"),
  ];

  String getInterpretation(double percentile) {
    if (percentile < 2) return "Underweight (Weight-for-height)";
    if (percentile >= 2 && percentile < 98) return "Normal weight";
    if (percentile >= 98) return "Overweight";
    return "";
  }

  Color getResultColor(double percentile) {
    if (percentile < 2) return Colors.red;
    if (percentile >= 98) return Colors.orange;
    return Colors.green;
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

    setState(() {
      _isCalculating = true;
    });

    try {
      // For WFH, we use height as the lookup value instead of age
      final lmsData = await GrowthDataService.getLMSValues(_selectedSex!, height.round(), 'wfh');
      
      if (lmsData == null) {
        _showErrorDialog("No growth standard data found for the given height. Height range is typically 45-120 cm.");
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      final zScore = GrowthDataService.calculateZScore(
        weight, 
        lmsData.l, 
        lmsData.m, 
        lmsData.s
      );
      
      final percentile = GrowthDataService.zToPercentile(zScore);
      final interpretation = getInterpretation(percentile);

      setState(() {
        _results = {
          'zScore': zScore,
          'percentile': percentile,
          'interpretation': interpretation,
          'weight': weight,
          'height': height,
          'heightUsed': lmsData.day, // The actual height from the data
        };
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
      _results = null;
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
            if (_results != null) ...[
              const SizedBox(height: 20),
              _buildResultsCard(),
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
              'Note:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Weight-for-height is used to assess acute malnutrition or wasting. Height range is typically 45-120 cm for available WHO standards.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final results = _results!;
    final percentile = results['percentile'] as double;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Results:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: getResultColor(percentile),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: getResultColor(percentile).withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Z-Score: ${results['zScore'].toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Percentile: ${percentile.toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Interpretation: ${results['interpretation']}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: getResultColor(percentile),
                    ),
                  ),
                  if (results['heightUsed'] != results['height'].round()) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Note: Used closest available data for ${results['heightUsed']} cm',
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
          ],
        ),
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
              'Weight for Height Interpretation:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• <2nd percentile: Underweight (Weight-for-height)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 2nd-98th percentile: Normal weight', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• ≥98th percentile: Overweight', style: TextStyle(fontSize: 14)),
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
            const Text('Weight-for-height reflects current nutritional status and is used to identify acute malnutrition (wasting). More sensitive to short-term changes than weight-for-age. Based on WHO Child Growth Standards.', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
