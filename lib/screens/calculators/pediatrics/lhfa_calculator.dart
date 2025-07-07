import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class LHFACalculator extends StatefulWidget {
  const LHFACalculator({super.key});

  @override
  State<LHFACalculator> createState() => _LHFACalculatorState();
}

class _LHFACalculatorState extends State<LHFACalculator> {
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _lengthHeightController = TextEditingController();
  
  String? _selectedSex;
  Map<String, dynamic>? _results;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Male", value: "Male"),
    CalculatorOption(label: "Female", value: "Female"),
  ];

  int calculateAgeInDays() {
    final years = int.tryParse(_yearsController.text) ?? 0;
    final months = int.tryParse(_monthsController.text) ?? 0;
    final days = int.tryParse(_daysController.text) ?? 0;
    return years * 365 + months * 30 + days; // Approximate month as 30 days
  }

  String getInterpretation(double percentile) {
    if (percentile < 2) return "Stunted growth (Height-for-age)";
    if (percentile >= 2 && percentile < 98) return "Normal height";
    if (percentile >= 98) return "Tall stature";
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

    final lengthHeight = double.tryParse(_lengthHeightController.text);
    if (lengthHeight == null || lengthHeight <= 0) {
      _showErrorDialog("Please enter a valid length/height.");
      return;
    }

    final ageInDays = calculateAgeInDays();
    if (ageInDays < 0) {
      _showErrorDialog("Please enter a valid age.");
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      final lmsData = await GrowthDataService.getLMSValues(_selectedSex!, ageInDays, 'lhfa');
      
      if (lmsData == null) {
        _showErrorDialog("No growth standard data found for the given age.");
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      final zScore = GrowthDataService.calculateZScore(
        lengthHeight, 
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
          'ageInDays': ageInDays,
          'lengthHeight': lengthHeight,
          'ageUsed': lmsData.day, // The actual age from the data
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
      _yearsController.clear();
      _monthsController.clear();
      _daysController.clear();
      _lengthHeightController.clear();
      _selectedSex = null;
      _results = null;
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
                      label: 'Length/Height',
                      keyboardType: TextInputType.number,
                      suffixText: 'cm',
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _yearsController,
                      label: 'Age (years)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _monthsController,
                      label: 'Age (months)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _daysController,
                      label: 'Age (days)',
                      keyboardType: TextInputType.number,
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
              '*If the child\'s age is less than the respective value, please leave the field empty or set it to zero. Length is measured lying down (< 2 years), height is measured standing (≥ 2 years).',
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
                  if (results['ageUsed'] != results['ageInDays']) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Note: Used closest available data for ${results['ageUsed']} days',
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
              'Length/Height for Age Interpretation:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• <2nd percentile: Stunted growth (Height-for-age)', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• 2nd-98th percentile: Normal height', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• ≥98th percentile: Tall stature', style: TextStyle(fontSize: 14)),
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
            const Text('Height-for-age reflects cumulative linear growth and chronic nutritional status. Stunting indicates chronic malnutrition. Based on WHO Child Growth Standards.', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
