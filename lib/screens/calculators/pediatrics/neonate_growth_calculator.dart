import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class NeonateGrowthCalculator extends StatefulWidget {
  const NeonateGrowthCalculator({super.key});

  @override
  State<NeonateGrowthCalculator> createState() =>
      _NeonateGrowthCalculatorState();
}

class _NeonateGrowthCalculatorState extends State<NeonateGrowthCalculator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Gestational age at birth
  final TextEditingController _gestWeeksController = TextEditingController();
  final TextEditingController _gestDaysController = TextEditingController();

  // Chronological/postnatal age
  final TextEditingController _postnatalDaysController =
      TextEditingController();

  // Measurements
  final TextEditingController _birthWeightController = TextEditingController();
  final TextEditingController _currentWeightController =
      TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _headCircumferenceController =
      TextEditingController();

  String? _selectedSex;
  Map<String, Map<String, dynamic>>? _results;
  bool _isCalculating = false;

  final List<CalculatorOption> sexOptions = [
    CalculatorOption(label: 'Male', value: 'Male'),
    CalculatorOption(label: 'Female', value: 'Female'),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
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
    _gestWeeksController.dispose();
    _gestDaysController.dispose();
    _postnatalDaysController.dispose();
    _birthWeightController.dispose();
    _currentWeightController.dispose();
    _lengthController.dispose();
    _headCircumferenceController.dispose();
    super.dispose();
  }

  int _parseInt(TextEditingController c) => int.tryParse(c.text) ?? 0;

  /// Gestational age at birth in days
  int get gestationalAgeInDays {
    final weeks = _parseInt(_gestWeeksController);
    final days = _parseInt(_gestDaysController);
    return weeks * 7 + days;
  }

  /// Chronological age (postnatal) in days
  int get chronologicalAgeInDays => _parseInt(_postnatalDaysController);

  /// Corrected age in days for preterm infants (if born < 40 weeks)
  int get correctedAgeInDays {
    const fullTermDays = 40 * 7; // 280 days
    final ga = gestationalAgeInDays;
    final chron = chronologicalAgeInDays;
    if (ga >= fullTermDays) return chron;
    final correction = fullTermDays - ga; // days to add to reach term
    final corrected = chron - correction;
    return corrected < 0 ? 0 : corrected;
  }

  String _ageUsedLabel() {
    final ga = gestationalAgeInDays;
    if (ga < 40 * 7) return 'Corrected age (days)';
    return 'Chronological age (days)';
  }

  Future<void> _calculate() async {
    if (_selectedSex == null) return _showErrorDialog('Please select sex.');

    final birthWeight = double.tryParse(_birthWeightController.text);
    final weight = double.tryParse(_currentWeightController.text);
    final length = double.tryParse(_lengthController.text);
    final head = double.tryParse(_headCircumferenceController.text);
    final chronAge = chronologicalAgeInDays;
    final useAge = gestationalAgeInDays < 40 * 7
        ? correctedAgeInDays
        : chronAge;

    if (chronAge <= 0) {
      return _showErrorDialog('Please enter postnatal age in days.');
    }
    if (weight == null || weight <= 0) {
      return _showErrorDialog('Please enter current weight (kg).');
    }
    if (length == null || length <= 0) {
      return _showErrorDialog('Please enter length (cm).');
    }
    if (head == null || head <= 0) {
      return _showErrorDialog('Please enter head circumference (cm).');
    }

    setState(() {
      _isCalculating = true;
      _results = null;
    });

    try {
      final results = <String, Map<String, dynamic>>{};

      // Birthweight-for-gestational-age classification (BWGA)
      try {
        final birthW = birthWeight;
        if (birthW != null && birthW > 0) {
          final bwAssessment = await GrowthDataService.assessGrowth(
            _selectedSex!,
            gestationalAgeInDays,
            'bwga',
            birthW,
          );
          if (bwAssessment != null) {
            final p = bwAssessment.percentile;
            String classification;
            if (p < 3) {
              classification = 'Severe SGA';
            } else if (p < 10) {
              classification = 'SGA';
            } else if (p >= 97) {
              classification = 'Very LGA';
            } else if (p >= 90) {
              classification = 'LGA';
            } else {
              classification = 'AGA (Appropriate for GA)';
            }

            results['BWGA'] = {
              'zScore': bwAssessment.zScore,
              'percentile': bwAssessment.percentile,
              'interpretation': bwAssessment.interpretation,
              'classification': classification,
              'value': birthW,
              'unit': 'kg',
              'valid': true,
            };
          }
        }
      } catch (e) {
        results['BWGA'] = {'valid': false, 'error': 'BWGA data not available'};
      }

      // Weight for age
      try {
        final wfaAssessment = await GrowthDataService.assessGrowth(
          _selectedSex!,
          useAge,
          'wfa',
          weight,
        );
        if (wfaAssessment != null) {
          results['WFA'] = {
            'zScore': wfaAssessment.zScore,
            'percentile': wfaAssessment.percentile,
            'interpretation': wfaAssessment.interpretation,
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

      // Length/height for age
      try {
        final lhfaAssessment = await GrowthDataService.assessGrowth(
          _selectedSex!,
          useAge,
          'lhfa',
          length,
        );
        if (lhfaAssessment != null) {
          results['LHFA'] = {
            'zScore': lhfaAssessment.zScore,
            'percentile': lhfaAssessment.percentile,
            'interpretation': lhfaAssessment.interpretation,
            'value': length,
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

      // Head circumference for age
      try {
        final hcfaAssessment = await GrowthDataService.assessGrowth(
          _selectedSex!,
          useAge,
          'hcfa',
          head,
        );
        if (hcfaAssessment != null) {
          results['HCFA'] = {
            'zScore': hcfaAssessment.zScore,
            'percentile': hcfaAssessment.percentile,
            'interpretation': hcfaAssessment.interpretation,
            'value': head,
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

      // Weight for length (use length rounded to int as height key)
      try {
        final lenCm = length.round();
        final wfhAssessment = await GrowthDataService.assessGrowth(
          _selectedSex!,
          lenCm,
          'wfh',
          weight,
        );
        if (wfhAssessment != null) {
          results['WFH'] = {
            'zScore': wfhAssessment.zScore,
            'percentile': wfhAssessment.percentile,
            'interpretation': wfhAssessment.interpretation,
            'value': weight,
            'unit': 'kg',
            'valid': true,
          };
        }
      } catch (e) {
        results['WFH'] = {
          'valid': false,
          'error': 'Data not available for this length',
        };
      }

      setState(() {
        _results = results;
        _isCalculating = false;
      });
    } catch (e) {
      _showErrorDialog('Error calculating neonatal growth: $e');
      setState(() => _isCalculating = false);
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

  void _clear() {
    setState(() {
      _gestWeeksController.clear();
      _gestDaysController.clear();
      _postnatalDaysController.clear();
      _birthWeightController.clear();
      _currentWeightController.clear();
      _lengthController.clear();
      _headCircumferenceController.clear();
      _selectedSex = null;
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Neonate Growth Calculator'),
        elevation: 0,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Gradient header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor.withValues(alpha: 0.1),
                      AppTheme.primaryColor.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: Column(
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
                        Icons.baby_changing_station,
                        size: 32,
                        color: AppTheme.cardLight,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Neonate Growth Assessment',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'WHO-based growth standards with corrected age for preterm infants',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _inputCard(),
                    const SizedBox(height: 16),
                    if (_results != null) _resultsCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.child_care,
                    color: AppTheme.primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Measurement Data',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Gestational Age at Birth',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: CalculatorInputField(
                    controller: _gestWeeksController,
                    label: 'Weeks',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CalculatorInputField(
                    controller: _gestDaysController,
                    label: 'Days',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Postnatal Age',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            CalculatorInputField(
              controller: _postnatalDaysController,
              label: 'Postnatal age (days)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text(
              'Current Measurements',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            CalculatorInputField(
              controller: _birthWeightController,
              label: 'Birth weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: 12),
            CalculatorInputField(
              controller: _currentWeightController,
              label: 'Current weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: 12),
            CalculatorInputField(
              controller: _lengthController,
              label: 'Length',
              keyboardType: TextInputType.number,
              suffixText: 'cm',
            ),
            const SizedBox(height: 12),
            CalculatorInputField(
              controller: _headCircumferenceController,
              label: 'Head circumference',
              keyboardType: TextInputType.number,
              suffixText: 'cm',
            ),
            const SizedBox(height: 16),
            CalculatorOptionButton(
              selectedValue: _selectedSex,
              placeholder: 'Select Sex',
              options: sexOptions,
              onSelected: (v) => setState(() => _selectedSex = v),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isCalculating ? null : _calculate,
                    icon: _isCalculating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.cardLight,
                              ),
                            ),
                          )
                        : const Icon(Icons.calculate),
                    label: const Text('Calculate'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _clear,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Clear'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultsCard() {
    if (_results == null) return const SizedBox();
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.05),
              AppTheme.cardLight,
            ],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryColor,
                        AppTheme.primaryColor.withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.analytics,
                    color: AppTheme.cardLight,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Growth Assessment Results',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _ageUsedLabel(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (_results!.containsKey('BWGA') &&
                _results!['BWGA']?['valid'] == true) ...[
              _bwgaSummary(_results!['BWGA'] as Map<String, dynamic>),
              const SizedBox(height: 16),
            ],
            ..._results!.entries
                .where((e) => e.key != 'BWGA')
                .map((e) => _parameterCard(e.key, e.value)),
          ],
        ),
      ),
    );
  }

  Widget _bwgaSummary(Map<String, dynamic> data) {
    final percentile = (data['percentile'] as double);
    final classification = (data['classification'] as String?) ?? '';
    Color color = percentile < 10 || percentile > 90
        ? AppTheme.errorColor
        : AppTheme.successColor;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Birthweight for GA',
                style: TextStyle(fontWeight: FontWeight.w700, color: color),
              ),
              Text(
                classification,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Birthweight'),
              Text('${data['value']} ${data['unit']}'),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Percentile'),
              Text('${percentile.toStringAsFixed(1)}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _parameterCard(String parameter, Map<String, dynamic> data) {
    if (data['valid'] != true) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(data['error'] ?? 'Data not available'),
      );
    }

    final percentile = (data['percentile'] as double);
    Color color = percentile < 3 || percentile > 97
        ? AppTheme.errorColor
        : percentile < 10 || percentile > 90
        ? AppTheme.warningColor
        : AppTheme.successColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            parameter,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('Value'), Text('${data['value']} ${data['unit']}')],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Z-score'),
              Text((data['zScore'] as double).toStringAsFixed(2)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Percentile'),
              Text('${(data['percentile'] as double).toStringAsFixed(1)}%'),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Interpretation: ${data['interpretation']}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
