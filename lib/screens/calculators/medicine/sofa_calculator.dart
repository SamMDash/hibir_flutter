import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class SofaScoreCalculator extends StatefulWidget {
  const SofaScoreCalculator({super.key});

  @override
  State<SofaScoreCalculator> createState() => _SofaScoreCalculatorState();
}

class _SofaScoreCalculatorState extends State<SofaScoreCalculator> {
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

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
    if (percentile < 2) return "Underweight";
    if (percentile >= 2 && percentile < 85) return "Normal weight";
    if (percentile >= 85 && percentile < 97) return "Risk of overweight";
    if (percentile >= 97) return "Overweight";
    return "";
  }

  Color getResultColor(double percentile) {
    if (percentile < 2 || percentile >= 97) return AppTheme.errorColor;
    if (percentile >= 85) return AppTheme.warningColor;
    return AppTheme.successColor;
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
    if (ageInDays < 0) {
      _showErrorDialog("Please enter a valid age.");
      return;
    }

    setState(() {
      _isCalculating = true;
    });

    try {
      final lmsData = await GrowthDataService.getLMSValues(
        _selectedSex!,
        ageInDays,
        'wfa',
      );

      if (lmsData == null) {
        _showErrorDialog("No growth standard data found for the given age.");
        setState(() {
          _isCalculating = false;
        });
        return;
      }

      final zScore = GrowthDataService.calculateZScore(
        weight,
        lmsData.l,
        lmsData.m,
        lmsData.s,
      );

      final percentile = GrowthDataService.zToPercentile(zScore);
      final interpretation = getInterpretation(percentile);

      setState(() {
        _results = {
          'zScore': zScore,
          'percentile': percentile,
          'interpretation': interpretation,
          'ageInDays': ageInDays,
          'weight': weight,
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
      _weightController.clear();
      _selectedSex = null;
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weight for Age (SOFA)'), elevation: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.03),
              AppTheme.surfaceLight,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.monitor_weight,
                              size: 48,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Weight for Age',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                              fontFamily: 'Nyala',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          color: Colors.transparent,
                        ),
                        child: _buildNoteCard(),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          color: Colors.transparent,
                        ),
                        child: _buildInputCard(),
                      ),
                    ],
                  ),
                ),
                if (_results != null)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.cardLight,
                          AppTheme.accentBlue,
                          AppTheme.primaryLight,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentBlue.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: _buildResultsCard(),
                  ),
                if (_results != null)
                  Container(
                    width: double.infinity,
                    color: AppTheme.cardLight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildInfoCard(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withValues(alpha: 0.1),
          border: Border.all(
            color: AppTheme.warningColor.withValues(alpha: 0.25),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 8),
                Text(
                  'Important Note',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warningColor.withValues(alpha: 0.9),
                    fontFamily: 'Nyala',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '*If the child\'s age is less than the respective value, please leave the field empty or set it to zero. Head circumference should be measured at the largest occipital-frontal circumference.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title section
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.child_care,
                  color: AppTheme.primaryColor.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Patient Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Enter child details to calculate weight percentile',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'Nyala',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          CalculatorInputField(
            controller: _weightController,
            label: 'Weight',
            keyboardType: TextInputType.number,
            suffixText: 'kg',
          ),
          const SizedBox(height: 16),

          // Age input row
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
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _isCalculating ? null : _calculate,
                  icon: _isCalculating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.cardLight,
                            ),
                          ),
                        )
                      : const Icon(Icons.calculate),
                  label: const Text('Calculate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    foregroundColor: AppTheme.cardLight,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: _clearAll,
                icon: const Icon(Icons.refresh),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.greyMedium.withValues(alpha: 0.25),
                  foregroundColor: AppTheme.greyDark,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard() {
    final results = _results!;
    final percentile = results['percentile'] as double;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title - matching ObGyn style
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      getResultColor(percentile),
                      getResultColor(percentile).withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: getResultColor(percentile).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_weight,
                  color: AppTheme.cardLight,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weight for Age Reference',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: getResultColor(percentile),
                        letterSpacing: -0.5,
                        fontFamily: 'Nyala',
                      ),
                    ),
                    Text(
                      'Weight for Age Assessment',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Nyala',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Main Results
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: getResultColor(percentile).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: getResultColor(percentile).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Z-Score (WAZ)',
                  results['zScore'].toStringAsFixed(1),
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  'Percentile',
                  '${percentile.toStringAsFixed(1)}%',
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  'Interpretation',
                  results['interpretation'],
                  isHighlight: true,
                  textColor: getResultColor(percentile),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Additional Details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildResultRow('Weight', '${results['weight']} kg'),
                _buildResultRow('Age (days)', '${results['ageInDays']} days'),
                if (results['ageUsed'] != results['ageInDays'])
                  _buildResultRow(
                    'Data Age Used',
                    '${results['ageUsed']} days',
                    subtitle: 'Closest available reference data',
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Clinical Information
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.accentBlue.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Head Circumference Categories:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentBlue.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '• < 2nd percentile: Underweight\n'
                  '• 2nd - 85th percentile: Normal weight\n'
                  '• 85th - 97th percentile: Risk of overweight\n'
                  '• ≥ 97th percentile: Overweight/Obese',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(
    String label,
    String value, {
    bool isHighlight = false,
    Color? textColor,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isHighlight ? 15 : 14,
                    fontWeight: isHighlight
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color:
                        textColor ??
                        (isHighlight
                            ? AppTheme.accentBlue.withValues(alpha: 0.9)
                            : null),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: isHighlight ? 15 : 14,
                    fontWeight: FontWeight.bold,
                    color:
                        textColor ??
                        (isHighlight
                            ? AppTheme.accentBlue.withValues(alpha: 0.9)
                            : null),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.primaryColor.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: AppTheme.primaryColor.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Text(
                'Clinical Significance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor.withValues(alpha: 0.9),
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Weight-for-age reflects past nutritional experience and is used to assess underweight but not overweight or obesity. Clinical evaluation recommended for children below the 2nd percentile or above the 97th percentile. Assessment based on WHO Child Growth Standards.',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}
