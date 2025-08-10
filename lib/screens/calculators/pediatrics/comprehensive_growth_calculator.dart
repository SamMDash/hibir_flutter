import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class ComprehensiveGrowthCalculator extends StatefulWidget {
  const ComprehensiveGrowthCalculator({super.key});

  @override
  State<ComprehensiveGrowthCalculator> createState() => _ComprehensiveGrowthCalculatorState();
}

class _ComprehensiveGrowthCalculatorState extends State<ComprehensiveGrowthCalculator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Age controllers
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  
  // Measurement controllers
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _headCircumferenceController = TextEditingController();
  
  String? _selectedSex;
  Map<String, Map<String, dynamic>>? _results;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: "Male", value: "Male"),
    CalculatorOption(label: "Female", value: "Female"),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _yearsController.dispose();
    _monthsController.dispose();
    _daysController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _headCircumferenceController.dispose();
    super.dispose();
  }

  int calculateAgeInDays() {
    final years = int.tryParse(_yearsController.text) ?? 0;
    final months = int.tryParse(_monthsController.text) ?? 0;
    final days = int.tryParse(_daysController.text) ?? 0;
    return years * 365 + months * 30 + days; // Approximate month as 30 days
  }

  String getInterpretation(String type, double percentile) {
    switch (type) {
      case 'HCFA':
        if (percentile < 2) return "Microcephaly";
        if (percentile >= 98) return "Macrocephaly";
        return "Normal head circumference";
      case 'LHFA':
        if (percentile < 2) return "Stunted growth";
        if (percentile >= 98) return "Tall stature";
        return "Normal height";
      case 'WFA':
        if (percentile < 2) return "Underweight";
        if (percentile >= 98) return "Overweight";
        return "Normal weight";
      case 'WFH':
        if (percentile < 2) return "Underweight (Wasting)";
        if (percentile >= 98) return "Overweight";
        return "Normal weight";
      default:
        return "";
    }
  }

  Color getResultColor(double percentile) {
    if (percentile < 2) return Colors.red;
    if (percentile >= 98) return Colors.orange;
    return Colors.green;
  }

  String getParameterName(String type) {
    switch (type) {
      case 'HCFA':
        return 'Head Circumference for Age';
      case 'LHFA':
        return 'Length/Height for Age';
      case 'WFA':
        return 'Weight for Age';
      case 'WFH':
        return 'Weight for Height';
      default:
        return type;
    }
  }

  IconData getParameterIcon(String type) {
    switch (type) {
      case 'HCFA':
        return Icons.psychology;
      case 'LHFA':
        return Icons.height;
      case 'WFA':
        return Icons.monitor_weight;
      case 'WFH':
        return Icons.balance;
      default:
        return Icons.calculate;
    }
  }

  Future<void> _calculateAll() async {
    if (_selectedSex == null) {
      _showErrorDialog("Please select sex.");
      return;
    }

    // Validate required inputs
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    final headCircumference = double.tryParse(_headCircumferenceController.text);
    final ageInDays = calculateAgeInDays();

    if (weight == null || weight <= 0) {
      _showErrorDialog("Please enter a valid weight.");
      return;
    }

    if (height == null || height <= 0) {
      _showErrorDialog("Please enter a valid height/length.");
      return;
    }

    if (headCircumference == null || headCircumference <= 0) {
      _showErrorDialog("Please enter a valid head circumference.");
      return;
    }

    if (ageInDays <= 0) {
      _showErrorDialog("Please enter a valid age.");
      return;
    }

    setState(() {
      _isCalculating = true;
      _results = null;
    });

    try {
      final results = <String, Map<String, dynamic>>{};

      // Calculate HCFA (Head Circumference for Age)
      try {
        final hcfaData = await GrowthDataService.getLMSValues(_selectedSex!, ageInDays, 'hcfa');
        if (hcfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            headCircumference, hcfaData.l, hcfaData.m, hcfaData.s);
          final percentile = GrowthDataService.zToPercentile(zScore);
          results['HCFA'] = {
            'zScore': zScore,
            'percentile': percentile,
            'interpretation': getInterpretation('HCFA', percentile),
            'value': headCircumference,
            'unit': 'cm',
            'valid': true,
          };
        }
      } catch (e) {
        results['HCFA'] = {
          'valid': false,
          'error': 'Data not available for this age',
        };
      }

      // Calculate LHFA (Length/Height for Age)
      try {
        final lhfaData = await GrowthDataService.getLMSValues(_selectedSex!, ageInDays, 'lhfa');
        if (lhfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            height, lhfaData.l, lhfaData.m, lhfaData.s);
          final percentile = GrowthDataService.zToPercentile(zScore);
          results['LHFA'] = {
            'zScore': zScore,
            'percentile': percentile,
            'interpretation': getInterpretation('LHFA', percentile),
            'value': height,
            'unit': 'cm',
            'valid': true,
          };
        }
      } catch (e) {
        results['LHFA'] = {
          'valid': false,
          'error': 'Data not available for this age',
        };
      }

      // Calculate WFA (Weight for Age)
      try {
        final wfaData = await GrowthDataService.getLMSValues(_selectedSex!, ageInDays, 'wfa');
        if (wfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            weight, wfaData.l, wfaData.m, wfaData.s);
          final percentile = GrowthDataService.zToPercentile(zScore);
          results['WFA'] = {
            'zScore': zScore,
            'percentile': percentile,
            'interpretation': getInterpretation('WFA', percentile),
            'value': weight,
            'unit': 'kg',
            'valid': true,
          };
        }
      } catch (e) {
        results['WFA'] = {
          'valid': false,
          'error': 'Data not available for this age',
        };
      }

      // Calculate WFH (Weight for Height)
      try {
        final heightInCm = height.round();
        final wfhData = await GrowthDataService.getLMSValues(_selectedSex!, heightInCm, 'wfh');
        if (wfhData != null) {
          final zScore = GrowthDataService.calculateZScore(
            weight, wfhData.l, wfhData.m, wfhData.s);
          final percentile = GrowthDataService.zToPercentile(zScore);
          results['WFH'] = {
            'zScore': zScore,
            'percentile': percentile,
            'interpretation': getInterpretation('WFH', percentile),
            'value': weight,
            'unit': 'kg',
            'valid': true,
          };
        }
      } catch (e) {
        results['WFH'] = {
          'valid': false,
          'error': 'Data not available for this height',
        };
      }

      setState(() {
        _results = results;
        _isCalculating = false;
      });

    } catch (e) {
      _showErrorDialog("Error calculating growth parameters: $e");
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
      _heightController.clear();
      _headCircumferenceController.clear();
      _selectedSex = null;
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comprehensive Growth Assessment'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.teal.shade600,
                Colors.teal.shade400,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.shade50,
              Colors.white,
            ],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 20),
                _buildInputCard(),
                if (_results != null) ...[
                  const SizedBox(height: 20),
                  _buildResultsSection(),
                ],
                const SizedBox(height: 20),
                _buildInfoCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 8,
      shadowColor: Colors.teal.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.teal.shade600, Colors.teal.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.assessment,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Complete Growth Assessment',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Calculate all WHO growth parameters at once: HCFA, LHFA, WFA, and WFH',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Child Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            // Sex Selection
            CalculatorOptionButton(
              selectedValue: _selectedSex,
              placeholder: "Select Sex",
              options: sexOptions,
              onSelected: (value) => setState(() => _selectedSex = value),
            ),
            const SizedBox(height: 16),
            
            // Age Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Age',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CalculatorInputField(
                          controller: _yearsController,
                          label: 'Years',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CalculatorInputField(
                          controller: _monthsController,
                          label: 'Months',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CalculatorInputField(
                          controller: _daysController,
                          label: 'Days',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Measurements Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Measurements',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CalculatorInputField(
                    controller: _weightController,
                    label: 'Weight',
                    keyboardType: TextInputType.number,
                    suffixText: 'kg',
                  ),
                  const SizedBox(height: 12),
                  CalculatorInputField(
                    controller: _heightController,
                    label: 'Height/Length',
                    keyboardType: TextInputType.number,
                    suffixText: 'cm',
                  ),
                  const SizedBox(height: 12),
                  CalculatorInputField(
                    controller: _headCircumferenceController,
                    label: 'Head Circumference',
                    keyboardType: TextInputType.number,
                    suffixText: 'cm',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isCalculating ? null : _calculateAll,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                    child: _isCalculating 
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text('Calculating...'),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calculate, size: 20),
                              const SizedBox(width: 8),
                              const Text('Calculate All Parameters'),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _clearAll,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Colors.teal.shade600),
                    foregroundColor: Colors.teal.shade600,
                  ),
                  child: const Icon(Icons.clear_all),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsSection() {
    if (_results == null || _results!.isEmpty) return const SizedBox();

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assessment, color: Colors.teal.shade700, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Growth Assessment Results',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ..._results!.entries.map((entry) => _buildParameterResult(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildParameterResult(String type, Map<String, dynamic> result) {
    if (!result['valid']) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(getParameterIcon(type), color: Colors.grey.shade600, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getParameterName(type),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result['error'] ?? 'Data not available',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final percentile = result['percentile'] as double;
    final color = getResultColor(percentile);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(getParameterIcon(type), color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  getParameterName(type),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Measurement: ${result['value'].toStringAsFixed(1)} ${result['unit']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Z-Score: ${result['zScore'].toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Percentile: ${percentile.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              result['interpretation'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Growth Parameters Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoItem('HCFA', 'Head Circumference for Age - Monitors brain growth and development'),
            _buildInfoItem('LHFA', 'Length/Height for Age - Assesses linear growth and chronic nutritional status'),
            _buildInfoItem('WFA', 'Weight for Age - General indicator of overall growth and nutrition'),
            _buildInfoItem('WFH', 'Weight for Height - Detects acute malnutrition and wasting'),
            const SizedBox(height: 8),
            Text(
              'Note: Results are based on WHO Child Growth Standards. Values below 2nd percentile or above 98th percentile may require clinical evaluation.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String abbreviation, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Text(
              '$abbreviation:',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
