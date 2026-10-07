import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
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

  final TextEditingController _gestWeeksController = TextEditingController();
  final TextEditingController _gestDaysController = TextEditingController();

  final TextEditingController _postnatalDaysController =
      TextEditingController();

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

  int get gestationalAgeInDays {
    final weeks = _parseInt(_gestWeeksController);
    final days = _parseInt(_gestDaysController);
    return weeks * 7 + days;
  }

  int get chronologicalAgeInDays => _parseInt(_postnatalDaysController);

  int get correctedAgeInDays {
    const fullTermDays = 40 * 7;
    final ga = gestationalAgeInDays;
    final chron = chronologicalAgeInDays;
    if (ga >= fullTermDays) return chron;
    final correction = fullTermDays - ga;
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _clear,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Neonate Growth Calculator',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceMd,
                                  vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.baby_changing_station, size: 16, color: color),
                                  const SizedBox(width: AppTheme.spaceXs),
                                  Text(
                                    'Pediatrics • Neonatology',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'WHO-based growth standards with corrected age for preterm infants',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        _inputCard(theme, cs),
                        if (_results != null) ...[
                          const SizedBox(height: AppTheme.spaceLg),
                          _resultsCard(theme, cs),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputCard(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSm),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.child_care,
                    color: cs.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Text(
                  'Measurement Data',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceXl),
            Text(
              'Gestational Age at Birth',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Row(
              children: [
                Expanded(
                  child: CalculatorInputField(
                    controller: _gestWeeksController,
                    label: 'Weeks',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: CalculatorInputField(
                    controller: _gestDaysController,
                    label: 'Days',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'Postnatal Age',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            CalculatorInputField(
              controller: _postnatalDaysController,
              label: 'Postnatal age (days)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'Current Measurements',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            CalculatorInputField(
              controller: _birthWeightController,
              label: 'Birth weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: AppTheme.spaceMd),
            CalculatorInputField(
              controller: _currentWeightController,
              label: 'Current weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: AppTheme.spaceMd),
            CalculatorInputField(
              controller: _lengthController,
              label: 'Length',
              keyboardType: TextInputType.number,
              suffixText: 'cm',
            ),
            const SizedBox(height: AppTheme.spaceMd),
            CalculatorInputField(
              controller: _headCircumferenceController,
              label: 'Head circumference',
              keyboardType: TextInputType.number,
              suffixText: 'cm',
            ),
            const SizedBox(height: AppTheme.spaceLg),
            CalculatorOptionButton(
              selectedValue: _selectedSex,
              placeholder: 'Select Sex',
              options: sexOptions,
              onSelected: (v) => setState(() => _selectedSex = v),
            ),
            const SizedBox(height: AppTheme.spaceXl),
            CalculatorActionRow(
              onCalculate: _calculate,
              onReset: _clear,
              isBusy: _isCalculating,
            ),
          ],
        );
  }

  Widget _resultsCard(ThemeData theme, ColorScheme cs) {
    if (_results == null) return const SizedBox();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSm),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.analytics,
                    color: cs.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Text(
                    'Growth Assessment Results',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              _ageUsedLabel(),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            if (_results!.containsKey('BWGA') &&
                _results!['BWGA']?['valid'] == true) ...[
              _bwgaSummary(theme, cs, _results!['BWGA'] as Map<String, dynamic>),
              const SizedBox(height: AppTheme.spaceLg),
            ],
            ..._results!.entries
                .where((e) => e.key != 'BWGA')
                .map((e) => _parameterCard(theme, cs, e.key, e.value)),
          ],
        ),
      );
  }

  Widget _bwgaSummary(ThemeData theme, ColorScheme cs, Map<String, dynamic> data) {
    final percentile = (data['percentile'] as double);
    final classification = (data['classification'] as String?) ?? '';
    Color color = percentile < 10 || percentile > 90
        ? AppTheme.errorColor
        : AppTheme.successColor;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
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
          const SizedBox(height: AppTheme.spaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Birthweight', style: TextStyle(color: cs.onSurfaceVariant)),
              Text('${data['value']} ${data['unit']}', style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Percentile', style: TextStyle(color: cs.onSurfaceVariant)),
              Text('${percentile.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _parameterCard(ThemeData theme, ColorScheme cs, String parameter, Map<String, dynamic> data) {
    if (data['valid'] != true) {
      return Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Text(data['error'] ?? 'Data not available', style: TextStyle(color: cs.onSurfaceVariant)),
      );
    }

    final percentile = (data['percentile'] as double);
    Color color = percentile < 3 || percentile > 97
        ? AppTheme.errorColor
        : percentile < 10 || percentile > 90
        ? AppTheme.warningColor
        : AppTheme.successColor;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            parameter,
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('Value', style: TextStyle(color: cs.onSurfaceVariant)), Text('${data['value']} ${data['unit']}', style: const TextStyle(fontWeight: FontWeight.w500))],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Z-score', style: TextStyle(color: cs.onSurfaceVariant)),
              Text((data['zScore'] as double).toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Percentile', style: TextStyle(color: cs.onSurfaceVariant)),
              Text('${(data['percentile'] as double).toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            'Interpretation: ${data['interpretation']}',
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
