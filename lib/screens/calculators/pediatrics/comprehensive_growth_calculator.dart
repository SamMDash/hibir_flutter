import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class ComprehensiveGrowthCalculator extends StatefulWidget {
  const ComprehensiveGrowthCalculator({super.key});

  @override
  State<ComprehensiveGrowthCalculator> createState() =>
      _ComprehensiveGrowthCalculatorState();
}

class _ComprehensiveGrowthCalculatorState
    extends State<ComprehensiveGrowthCalculator>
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
  final TextEditingController _headCircumferenceController =
      TextEditingController();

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
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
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
    if (percentile < 2) return AppTheme.errorColor;
    if (percentile >= 98) return AppTheme.warningColor;
    return AppTheme.successColor;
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
    final headCircumference = double.tryParse(
      _headCircumferenceController.text,
    );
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
        final hcfaData = await GrowthDataService.getLMSValues(
          _selectedSex!,
          ageInDays,
          'hcfa',
        );
        if (hcfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            headCircumference,
            hcfaData.l,
            hcfaData.m,
            hcfaData.s,
          );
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
        final lhfaData = await GrowthDataService.getLMSValues(
          _selectedSex!,
          ageInDays,
          'lhfa',
        );
        if (lhfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            height,
            lhfaData.l,
            lhfaData.m,
            lhfaData.s,
          );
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
        final wfaData = await GrowthDataService.getLMSValues(
          _selectedSex!,
          ageInDays,
          'wfa',
        );
        if (wfaData != null) {
          final zScore = GrowthDataService.calculateZScore(
            weight,
            wfaData.l,
            wfaData.m,
            wfaData.s,
          );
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
        final wfhData = await GrowthDataService.getLMSValues(
          _selectedSex!,
          heightInCm,
          'wfh',
        );
        if (wfhData != null) {
          final zScore = GrowthDataService.calculateZScore(
            weight,
            wfhData.l,
            wfhData.m,
            wfhData.s,
          );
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
      appBar: AppBar(title: const Text('Comprehensive Growth'), elevation: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.03),
              AppTheme.cardLight,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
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
                                    AppTheme.primaryColor.withValues(
                                      alpha: 0.8,
                                    ),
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
                                Icons.analytics,
                                size: 32,
                                color: AppTheme.cardLight,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Comprehensive Growth',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Complete WHO Growth Assessment',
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
                'Child Measurements',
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
            'Enter complete measurements for comprehensive growth assessment',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'Nyala',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Age inputs
          Text(
            'Age',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 8),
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

          const SizedBox(height: 20),

          // Physical measurements
          Text(
            'Physical Measurements',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 8),

          CalculatorInputField(
            controller: _weightController,
            label: 'Weight',
            keyboardType: TextInputType.number,
            suffixText: 'kg',
          ),
          const SizedBox(height: 16),

          CalculatorInputField(
            controller: _heightController,
            label: 'Height/Length',
            keyboardType: TextInputType.number,
            suffixText: 'cm',
          ),
          const SizedBox(height: 16),

          CalculatorInputField(
            controller: _headCircumferenceController,
            label: 'Head Circumference',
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
                  onPressed: _isCalculating ? null : _calculateAll,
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
                      : const Icon(Icons.analytics),
                  label: const Text('Calculate All'),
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
                  'Comprehensive Assessment',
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
              'This calculator provides a complete growth assessment including weight-for-age, height-for-age, weight-for-height, and head circumference-for-age percentiles according to WHO standards.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    if (_results == null || _results!.isEmpty) return const SizedBox();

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
                        Icons.analytics,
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
                  'Comprehensive Growth Assessment',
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
                ..._results!.entries.map(
                  (entry) => _buildParameterCard(entry.key, entry.value),
                ),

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
                            'Clinical Summary',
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
                        'Complete growth assessment based on WHO Child Growth Standards. Review all parameters for comprehensive evaluation of child\'s growth status.',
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

  Widget _buildParameterCard(String parameter, Map<String, dynamic> data) {
    if (data['valid'] != true) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: AppTheme.borderColorLight.withValues(alpha: 0.8)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getParameterTitle(parameter),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data['error'] ?? 'Data not available',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getParameterColor(data['percentile']).withValues(alpha: 0.1),
        border: Border.all(color: _getParameterColor(data['percentile'])),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getParameterTitle(parameter),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: _getParameterColor(data['percentile']),
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 8),
          _buildResultRow('Value', '${data['value']} ${data['unit']}'),
          _buildResultRow('Z-Score', data['zScore'].toStringAsFixed(2)),
          _buildResultRow(
            'Percentile',
            '${data['percentile'].toStringAsFixed(1)}%',
          ),
          _buildResultRow('Interpretation', data['interpretation']),
        ],
      ),
    );
  }

  String _getParameterTitle(String parameter) {
    switch (parameter) {
      case 'HCFA':
        return 'Head Circumference for Age';
      case 'LHFA':
        return 'Length/Height for Age';
      case 'WFA':
        return 'Weight for Age';
      case 'WFH':
        return 'Weight for Height';
      default:
        return parameter;
    }
  }

  Color _getParameterColor(double percentile) {
    if (percentile < 3 || percentile > 97) return AppTheme.errorColor;
    if (percentile < 10 || percentile > 90) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
                fontFamily: 'Nyala',
              ),
              textAlign: TextAlign.end,
            ),
          ),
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
                'Growth Parameters Information',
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
          _buildInfoItem(
            'HCFA',
            'Head Circumference for Age - Monitors brain growth and development',
          ),
          _buildInfoItem(
            'LHFA',
            'Length/Height for Age - Assesses linear growth and chronic nutritional status',
          ),
          _buildInfoItem(
            'WFA',
            'Weight for Age - General indicator of overall growth and nutrition',
          ),
          _buildInfoItem(
            'WFH',
            'Weight for Height - Detects acute malnutrition and wasting',
          ),
          const SizedBox(height: 8),
          Text(
            'Note: Results are based on WHO Child Growth Standards. Values below 2nd percentile or above 98th percentile may require clinical evaluation.',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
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
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(description, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
