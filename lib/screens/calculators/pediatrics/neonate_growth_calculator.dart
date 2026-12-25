import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../services/growth_data_service.dart';
import '../../../widgets/calculator_widgets.dart';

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
      builder: (context) => HibirGlassDialog(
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
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
        child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamilyFallback: AppTheme.fontFallback,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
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
                  background: HibirGlassSurface(
                    padding: EdgeInsets.zero,
                    radius: AppTheme.radiusXl,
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
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppTheme.spaceXs,
                                children: [
                                  Icon(Icons.baby_changing_station, size: 16, color: color),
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
              ResponsiveSliverPadding(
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
      ),
    );
  }

  Widget _inputCard(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
            Wrap(
              spacing: AppTheme.spaceMd,
              runSpacing: AppTheme.spaceSm,
              crossAxisAlignment: WrapCrossAlignment.center,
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
            Wrap(
              spacing: AppTheme.spaceSm,
              runSpacing: AppTheme.spaceSm,
              children: [
                SizedBox(
                  width: 150,
                  child: CalculatorInputField(
                    controller: _gestWeeksController,
                    label: 'Weeks',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                SizedBox(
                  width: 150,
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
    if (_results == null || _results!.isEmpty) return const SizedBox();

    final orderedKeys = ['BWGA', 'WFA', 'LHFA', 'HCFA', 'WFH'];
    final presentKeys = orderedKeys.where((k) => _results!.containsKey(k)).toList();
    for (final k in _results!.keys) {
      if (!presentKeys.contains(k)) presentKeys.add(k);
    }

    final rows = presentKeys.map((key) {
      final data = _results![key]!;
      final isValid = data['valid'] == true;
      final icon = _neonateParamIcon(key);
      final title = _neonateParamTitle(key);
      final sub = _neonateParamSub(key);

      if (!isValid) {
        return DataRow(
          cells: [
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: cs.onSurfaceVariant),
                  const SizedBox(width: AppTheme.spaceSm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      Text(sub, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const DataCell(Text('-', style: TextStyle(fontSize: 13))),
            const DataCell(Text('-', style: TextStyle(fontSize: 13))),
            const DataCell(Text('-', style: TextStyle(fontSize: 13))),
            DataCell(Text(data['error'] ?? 'N/A', style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant))),
          ],
        );
      }

      final percentile = (data['percentile'] as num).toDouble();
      final Color color;
      final String zScoreStr;
      final String interpretation;

      if (key == 'BWGA') {
        color = percentile < 10 || percentile > 90 ? AppTheme.errorColor : AppTheme.successColor;
        zScoreStr = '-';
        interpretation = (data['classification'] as String?) ?? 'AGA';
      } else {
        color = percentile < 3 || percentile > 97
            ? AppTheme.errorColor
            : percentile < 10 || percentile > 90
                ? AppTheme.warningColor
                : AppTheme.successColor;
        final zScoreVal = data['zScore'] as double?;
        zScoreStr = zScoreVal != null ? '${zScoreVal >= 0 ? '+' : ''}${zScoreVal.toStringAsFixed(2)}' : '-';
        interpretation = (data['interpretation'] as String?) ?? 'Normal';
      }

      final measured = '${data['value']} ${data['unit']}';
      final percentileStr = '${percentile.toStringAsFixed(1)}%';

      return DataRow(
        cells: [
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: AppTheme.spaceSm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(sub, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          DataCell(
            Text(measured, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          DataCell(
            Text(zScoreStr, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color)),
          ),
          DataCell(
            Text(percentileStr, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          DataCell(
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: color.withValues(alpha: 0.4)),
              ),
              child: Text(
                interpretation,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      );
    }).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.outlineVariant,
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
                  color: AppTheme.pediatricsColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: const Icon(
                  Icons.analytics_outlined,
                  color: AppTheme.pediatricsColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Neonatal Growth Assessment Results',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _ageUsedLabel(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: cs.outlineVariant),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 540),
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(
                      cs.surfaceContainerHighest.withValues(alpha: 0.35),
                    ),
                    headingRowHeight: 44,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 64,
                    horizontalMargin: AppTheme.spaceMd,
                    columnSpacing: AppTheme.spaceLg,
                    columns: const [
                      DataColumn(label: Text('Parameter', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Measured', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Z-Score', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Percentile', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Classification', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: rows,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _buildNeonateLegend(theme, cs),
          const SizedBox(height: AppTheme.spaceMd),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.08),
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.25),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: cs.primary,
                  size: 18,
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Neonatal metrics evaluated using Fenton Preterm (for birthweight) and WHO Child Growth Standards. Continue tracking weekly growth velocity.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.4,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeonateLegend(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clinical Reference Legend:',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Wrap(
            spacing: AppTheme.spaceLg,
            runSpacing: AppTheme.spaceXs,
            children: [
              _legendDot(AppTheme.successColor, 'Normal (10th–90th %ile / AGA)'),
              _legendDot(AppTheme.warningColor, 'Borderline (3rd–10th or 90th–97th %ile)'),
              _legendDot(AppTheme.errorColor, 'Alert (<3rd or >97th %ile / SGA / LGA)'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppTheme.spaceXs),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  String _neonateParamTitle(String key) {
    switch (key) {
      case 'BWGA':
        return 'Birthweight for GA';
      case 'WFA':
        return 'Weight for Age';
      case 'LHFA':
        return 'Length for Age';
      case 'HCFA':
        return 'Head Circumference';
      case 'WFH':
        return 'Weight for Length';
      default:
        return key;
    }
  }

  String _neonateParamSub(String key) {
    switch (key) {
      case 'BWGA':
        return 'Fenton Reference';
      case 'WFA':
        return 'WFA (WHO)';
      case 'LHFA':
        return 'LFA (WHO)';
      case 'HCFA':
        return 'HCFA (WHO)';
      case 'WFH':
        return 'WFL (WHO)';
      default:
        return key;
    }
  }

  IconData _neonateParamIcon(String key) {
    switch (key) {
      case 'BWGA':
        return Icons.child_care;
      case 'WFA':
        return Icons.monitor_weight_outlined;
      case 'LHFA':
        return Icons.height;
      case 'HCFA':
        return Icons.psychology_outlined;
      case 'WFH':
        return Icons.balance;
      default:
        return Icons.straighten;
    }
  }
}
