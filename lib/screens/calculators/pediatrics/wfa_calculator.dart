import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../services/growth_data_service.dart';

class WFACalculator extends StatefulWidget {
  const WFACalculator({super.key});

  @override
  State<WFACalculator> createState() => _WFACalculatorState();
}

class _WFACalculatorState extends State<WFACalculator> {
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
    return years * 365 + months * 30 + days;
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
          'ageUsed': lmsData.day,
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
                    onPressed: _clearAll,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Weight for Age',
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
                              child: Text(
                                '👶 Pediatrics • Growth Standards',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'WHO Growth Standard Assessment (WFA)',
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
                  child: Column(
                    children: [
                      _buildNoteCard(theme, cs),
                      const SizedBox(height: AppTheme.spaceLg),
                      _buildInputCard(theme, cs),
                      if (_results != null) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        Card(
                          color: cs.surfaceContainerLow,
                          child: _buildResultsCard(theme, cs),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildInfoCard(theme, cs),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.warningColor.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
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
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Important Note',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            '*If the child\'s age is less than the respective value, please leave the field empty or set it to zero.',
            style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(ThemeData theme, ColorScheme cs) {
    return Card(
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSm),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.child_care,
                    color: AppTheme.successColor.withValues(alpha: 0.9),
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Text(
                  'Patient Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Enter child details to calculate weight percentile',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceLg),
            CalculatorInputField(
              controller: _weightController,
              label: 'Weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Row(
              children: [
                Expanded(
                  child: CalculatorInputField(
                    controller: _yearsController,
                    label: 'Years',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: CalculatorInputField(
                    controller: _monthsController,
                    label: 'Months',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: CalculatorInputField(
                    controller: _daysController,
                    label: 'Days',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            CalculatorOptionButton(
              selectedValue: _selectedSex,
              placeholder: "Select Sex",
              options: sexOptions,
              onSelected: (value) => setState(() => _selectedSex = value),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            CalculatorActionRow(
              onCalculate: _calculate,
              onReset: _clearAll,
              isBusy: _isCalculating,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard(ThemeData theme, ColorScheme cs) {
    final results = _results!;
    final percentile = results['percentile'] as double;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: getResultColor(percentile).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: Icon(
                  Icons.monitor_weight,
                  color: getResultColor(percentile),
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spaceLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weight for Age Reference',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: getResultColor(percentile),
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Weight for Age Assessment',
                      style: TextStyle(
                        fontSize: 14,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spaceXxl),

          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: getResultColor(percentile).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(
                color: getResultColor(percentile).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  theme,
                  cs,
                  'Z-Score (WAZ)',
                  results['zScore'].toStringAsFixed(1),
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  theme,
                  cs,
                  'Percentile',
                  '${percentile.toStringAsFixed(1)}%',
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  theme,
                  cs,
                  'Interpretation',
                  results['interpretation'],
                  isHighlight: true,
                  textColor: getResultColor(percentile),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceXl),

          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Column(
              children: [
                _buildResultRow(theme, cs, 'Weight', '${results['weight']} kg'),
                _buildResultRow(theme, cs, 'Age (days)', '${results['ageInDays']} days'),
                if (results['ageUsed'] != results['ageInDays'])
                  _buildResultRow(
                    theme,
                    cs,
                    'Data Age Used',
                    '${results['ageUsed']} days',
                    subtitle: 'Closest available reference data',
                  ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceXl),

          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: cs.primary,
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      'Weight Categories:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  '• < 2nd percentile: Underweight\n'
                  '• 2nd - 85th percentile: Normal weight\n'
                  '• 85th - 97th percentile: Risk of overweight\n'
                  '• ≥ 97th percentile: Overweight/Obese',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(
    ThemeData theme,
    ColorScheme cs,
    String label,
    String value, {
    bool isHighlight = false,
    Color? textColor,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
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
                            ? cs.primary
                            : cs.onSurfaceVariant),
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
                            ? cs.primary
                            : cs.onSurface),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppTheme.spaceXs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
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

  Widget _buildInfoCard(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.2),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: cs.primary,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Clinical Significance',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            'Weight-for-age reflects past nutritional experience and is used to assess underweight but not overweight or obesity. Clinical evaluation recommended for children below the 2nd percentile or above the 97th percentile. Assessment based on WHO Child Growth Standards.',
            style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
