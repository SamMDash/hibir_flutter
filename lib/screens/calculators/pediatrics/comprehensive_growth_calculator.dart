import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../services/growth_data_service.dart';
import '../../../widgets/calculator_widgets.dart';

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

  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _monthsController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();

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
    return years * 365 + months * 30 + days;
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
                    onPressed: _clearAll,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Comprehensive Growth',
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
                              child: Text(
                                '👶 Pediatrics • Growth Assessment',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Complete WHO Anthropometric & Nutritional Assessment',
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
                        _buildInputCard(theme, cs),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildNoteCard(theme, cs),
                        if (_results != null) ...[
                          const SizedBox(height: AppTheme.spaceXl),
                          _buildResultsCard(theme, cs),
                        ],
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildInfoCard(cs),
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

  Widget _buildInputCard(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppTheme.spaceMd,
            runSpacing: AppTheme.spaceSm,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  Icons.child_care,
                  color: cs.primary.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Text(
                'Child Measurements',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Enter complete measurements for comprehensive growth assessment',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceXl),

          Text(
            'Age',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalculatorInputField(
                  controller: _yearsController,
                  label: 'Years',
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: AppTheme.spaceSm),
              CalculatorInputField(
                  controller: _monthsController,
                  label: 'Months',
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: AppTheme.spaceSm),
              CalculatorInputField(
                  controller: _daysController,
                  label: 'Days',
                  keyboardType: TextInputType.number,
                ),
            ],
          ),

          const SizedBox(height: AppTheme.spaceLg),

          Text(
            'Physical Measurements',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),

          CalculatorInputField(
            controller: _weightController,
            label: 'Weight',
            keyboardType: TextInputType.number,
            suffixText: 'kg',
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorInputField(
            controller: _heightController,
            label: 'Height/Length',
            keyboardType: TextInputType.number,
            suffixText: 'cm',
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorInputField(
            controller: _headCircumferenceController,
            label: 'Head Circumference',
            keyboardType: TextInputType.number,
            suffixText: 'cm',
          ),

          const SizedBox(height: AppTheme.spaceLg),
          CalculatorOptionButton(
            selectedValue: _selectedSex,
            placeholder: "Select Sex",
            options: sexOptions,
            onSelected: (value) => setState(() => _selectedSex = value),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          CalculatorActionRow(
            onCalculate: _calculateAll,
            onReset: _clearAll,
            isBusy: _isCalculating,
          ),
        ],
      );
  }

  Widget _buildNoteCard(ThemeData theme, ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.warningColor.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.warningColor.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Comprehensive Assessment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            'This calculator provides a complete growth assessment including weight-for-age, height-for-age, weight-for-height, and head circumference-for-age percentiles according to WHO standards.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard(ThemeData theme, ColorScheme cs) {
    if (_results == null || _results!.isEmpty) return const SizedBox();

    final orderedKeys = ['WFA', 'LHFA', 'HCFA', 'WFH'];
    final presentKeys = orderedKeys.where((k) => _results!.containsKey(k)).toList();
    for (final k in _results!.keys) {
      if (!presentKeys.contains(k)) presentKeys.add(k);
    }

    final rows = presentKeys.map((key) {
      final data = _results![key]!;
      final isValid = data['valid'] == true;
      final p = isValid ? (data['percentile'] as num).toDouble() : null;
      final color = p != null ? _getParameterColor(p) : cs.onSurfaceVariant;
      final icon = getParameterIcon(key);
      final title = _getParameterTitle(key);
      final measured = isValid ? '${data['value']} ${data['unit']}' : '-';
      final zScore = isValid
          ? '${(data['zScore'] as double) >= 0 ? '+' : ''}${(data['zScore'] as double).toStringAsFixed(2)}'
          : '-';
      final percentile = p != null ? '${p.toStringAsFixed(1)}%' : '-';
      final interpretation = isValid ? (data['interpretation'] as String) : (data['error'] ?? 'N/A');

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
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      key,
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          DataCell(
            Text(
              measured,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          DataCell(
            Text(
              zScore,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color),
            ),
          ),
          DataCell(
            Text(
              percentile,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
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
                      'Comprehensive Growth Assessment Results',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'WHO Child Growth Standards (0–5 Years)',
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
                      DataColumn(label: Text('Interpretation', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: rows,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _buildGrowthLegend(theme, cs),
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
                    'Complete growth assessment based on WHO Child Growth Standards. Values < 2nd percentile or > 98th percentile require comprehensive clinical evaluation.',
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

  Widget _buildGrowthLegend(ThemeData theme, ColorScheme cs) {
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
              _legendDot(AppTheme.successColor, 'Normal (3rd–97th %ile / -2 to +2 SD)'),
              _legendDot(AppTheme.warningColor, 'Borderline (2nd–3rd / 97th–98th %ile)'),
              _legendDot(AppTheme.errorColor, 'Alert (<2nd or >98th %ile)'),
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

  Widget _buildInfoCard(ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.1),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.medical_information,
                color: cs.primary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Growth Parameters Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.primary.withValues(alpha: 0.9),
                  fontFamilyFallback: AppTheme.fontFallback,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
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
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Note: Results are based on WHO Child Growth Standards. Values below 2nd percentile or above 98th percentile may require clinical evaluation.',
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String abbreviation, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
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
