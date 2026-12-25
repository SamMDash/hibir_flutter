import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../services/growth_data_service.dart';
import '../../../widgets/calculator_widgets.dart';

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
          'heightUsed': lmsData.day,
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
      _weightController.clear();
      _heightController.clear();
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
                    'Weight for Height',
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
                                '👶 Pediatrics • Growth Standards',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'WHO Growth Standards Calculator (WFH)',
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
                  child: Column(
                    children: [
                      _buildInputCard(context, theme, cs),
                      const SizedBox(height: AppTheme.spaceLg),
                      _buildNoteCard(context, theme, cs),
                      if (_results != null) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        _buildResultsCard(context, theme, cs),
                      ],
                      const SizedBox(height: AppTheme.spaceLg),
                      _buildInfoCard(context, theme, cs),
                    ],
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

  Widget _buildInputCard(BuildContext context, ThemeData theme, ColorScheme cs) {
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
                  'Patient Information',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Enter child details to calculate weight for height percentile',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceXl),
            CalculatorInputField(
              controller: _weightController,
              label: 'Weight',
              keyboardType: TextInputType.number,
              suffixText: 'kg',
            ),
            const SizedBox(height: AppTheme.spaceLg),
            CalculatorInputField(
              controller: _heightController,
              label: 'Height',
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
              onCalculate: _calculate,
              onReset: _clearAll,
              isBusy: _isCalculating,
            ),
          ],
        );
  }

  Widget _buildNoteCard(BuildContext context, ThemeData theme, ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.warningColor.withValues(alpha: 0.25),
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
                color: AppTheme.warningColor,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Important Note',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warningColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            'Weight-for-height is used to assess acute malnutrition or wasting. Height range is typically 45-120 cm for available WHO standards.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard(BuildContext context, ThemeData theme, ColorScheme cs) {
    final results = _results!;
    final percentile = results['percentile'] as double;

    final resColor = percentile < 2
        ? AppTheme.errorColor
        : (percentile >= 85 ? AppTheme.warningColor : AppTheme.successColor);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: resColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: resColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceSm),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Icon(
                    Icons.straighten,
                    color: cs.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Text(
                  'Results',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Weight for Height Assessment',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceMd),
            _buildResultRow(
              'Z-Score (WHZ)',
              results['zScore'].toStringAsFixed(1),
              theme,
              cs,
            ),
            _buildResultRow(
              'Percentile',
              '${percentile.toStringAsFixed(1)}%',
              theme,
              cs,
            ),
            _buildResultRow(
              'Classification',
              '${results['interpretation']}',
              theme,
              cs,
            ),
            _buildResultRow('Weight', '${results['weight']} kg', theme, cs),
            _buildResultRow('Height', '${results['height']} cm', theme, cs),
            if (results['heightUsed'] != results['height'].round()) ...[
              const SizedBox(height: AppTheme.spaceSm),
              _buildResultRow(
                'Height Used',
                '${results['heightUsed']} cm (closest available)',
                theme,
                cs,
              ),
            ],
            const SizedBox(height: AppTheme.spaceLg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.3),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.25),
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
                        color: cs.primary,
                        size: 18,
                      ),
                      const SizedBox(width: AppTheme.spaceSm),
                      Text(
                        'Clinical Significance',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    _getWFHInterpretation(percentile),
                    style: theme.textTheme.bodySmall?.copyWith(
                      height: 1.4,
                      color: cs.onSurface,
                    ),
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
    String value,
    ThemeData theme,
    ColorScheme cs,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: cs.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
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

  Widget _buildInfoCard(BuildContext context, ThemeData theme, ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.2),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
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
                color: cs.primary,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Weight for Height Reference',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            '• <2nd percentile: Underweight (Weight-for-height)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            '• 2nd-98th percentile: Normal weight',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            '• ≥98th percentile: Overweight',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.medical_information,
                color: AppTheme.warningColor,
                size: 16,
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Clinical Significance',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warningColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Weight-for-height reflects current nutritional status and is used to identify acute malnutrition (wasting). More sensitive to short-term changes than weight-for-age. Based on WHO Child Growth Standards.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
