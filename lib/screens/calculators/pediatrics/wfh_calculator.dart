import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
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
    if (percentile < 2) return AppTheme.errorColor;
    if (percentile >= 98) return AppTheme.warningColor;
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
      final lmsData = await GrowthDataService.getLMSValues(
        _selectedSex!,
        height.round(),
        'wfh',
      );

      if (lmsData == null) {
        _showErrorDialog(
          "No growth standard data found for the given height. Height range is typically 45-120 cm.",
        );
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
      appBar: AppBar(title: const Text('Weight for Height'), elevation: 0),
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
                // Header section
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      // Icon and title
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryColor,
                                  AppTheme.primaryColor.withValues(alpha: 0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.straighten,
                              size: 32,
                              color: AppTheme.cardLight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Weight for Height',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'WHO Growth Standards Calculator',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Transparent input section
                Container(
                  color: Colors.transparent,
                  child: Column(
                    children: [_buildInputCard(), _buildNoteCard()],
                  ),
                ),

                // Results section
                if (_results != null) ...[
                  const SizedBox(height: 20),
                  _buildResultsCard(),
                ],
                const SizedBox(height: 16),
                _buildInfoCard(),
              ],
            ),
          ),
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
            'Enter child details to calculate weight for height percentile',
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
              'Weight-for-height is used to assess acute malnutrition or wasting. Height range is typically 45-120 cm for available WHO standards.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final results = _results!;
    final percentile = results['percentile'] as double;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardLight,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.15),
            offset: const Offset(0, -4),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with gradient
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryColor.withValues(alpha: 0.1),
                  AppTheme.primaryColor.withValues(alpha: 0.03),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.straighten,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Results',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                        fontFamily: 'Nyala',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Weight for Height Assessment',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Nyala',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Results content
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              children: [
                _buildResultRow(
                  'Z-Score (WHZ)',
                  results['zScore'].toStringAsFixed(1),
                ),
                _buildResultRow(
                  'Percentile',
                  '${percentile.toStringAsFixed(1)}%',
                ),
                _buildResultRow(
                  'Classification',
                  '${results['interpretation']}',
                ),
                _buildResultRow('Weight', '${results['weight']} kg'),
                _buildResultRow('Height', '${results['height']} cm'),

                if (results['heightUsed'] != results['height'].round()) ...[
                  const SizedBox(height: 8),
                  _buildResultRow(
                    'Height Used',
                    '${results['heightUsed']} cm (closest available)',
                  ),
                ],

                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppTheme.accentBlue.withValues(alpha: 0.25),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppTheme.accentBlue.withValues(alpha: 0.9),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Clinical Significance',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentBlue.withValues(alpha: 0.9),
                              fontSize: 14,
                              fontFamily: 'Nyala',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getWFHInterpretation(percentile),
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
              fontFamily: 'Nyala',
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontFamily: 'Nyala',
            ),
          ),
        ],
      ),
    );
  }

  String _getWFHInterpretation(double percentile) {
    if (percentile < 2) {
      return 'Wasted/Acute malnutrition: Weight is very low for height. Immediate nutritional intervention and medical evaluation recommended to identify underlying causes and initiate appropriate treatment.';
    } else if (percentile >= 2 && percentile < 85) {
      return 'Normal weight for height: Child has appropriate weight relative to height. Continue routine monitoring and healthy nutrition practices.';
    } else if (percentile >= 85 && percentile < 97) {
      return 'Risk of overweight: Weight is elevated for height. Consider dietary assessment and physical activity evaluation.';
    } else {
      return 'Overweight/Obese: Weight is significantly high for height. Comprehensive evaluation recommended including dietary assessment, physical activity, and screening for metabolic complications.';
    }
  }

  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.accentBlue.withValues(alpha: 0.1),
          border: Border.all(
            color: AppTheme.accentBlue.withValues(alpha: 0.25),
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
                  color: AppTheme.accentBlue.withValues(alpha: 0.9),
                ),
                const SizedBox(width: 8),
                Text(
                  'Weight for Height Reference',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentBlue.withValues(alpha: 0.9),
                    fontFamily: 'Nyala',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '• <2nd percentile: Underweight (Weight-for-height)',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 4),
            const Text(
              '• 2nd-98th percentile: Normal weight',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 4),
            const Text(
              '• ≥98th percentile: Overweight',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.medical_information,
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Clinical Significance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warningColor.withValues(alpha: 0.9),
                    fontFamily: 'Nyala',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Weight-for-height reflects current nutritional status and is used to identify acute malnutrition (wasting). More sensitive to short-term changes than weight-for-age. Based on WHO Child Growth Standards.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
