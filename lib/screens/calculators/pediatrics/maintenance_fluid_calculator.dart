import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class MaintenanceFluidCalculator extends StatefulWidget {
  const MaintenanceFluidCalculator({super.key});

  @override
  State<MaintenanceFluidCalculator> createState() =>
      _MaintenanceFluidCalculatorState();
}

class _MaintenanceFluidCalculatorState
    extends State<MaintenanceFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _highConcController = TextEditingController();
  final TextEditingController _lowConcController = TextEditingController();
  final TextEditingController _desiredConcController = TextEditingController();

  String _selectedMethod = 'holliday-segar';
  String _selectedWeightUnit = 'kg';
  Map<String, dynamic>? _results;

  @override
  void initState() {
    super.initState();
    _highConcController.text = '40';
    _lowConcController.text = '0';
    _desiredConcController.text = '10';
  }

  double calculateHollidaySegarFluid(double weightKg) {
    double totalFluid = 0.0;

    if (weightKg <= 10) {
      totalFluid = weightKg * 100;
    } else if (weightKg <= 20) {
      totalFluid = 1000 + (weightKg - 10) * 50;
    } else {
      totalFluid = 1500 + (weightKg - 20) * 20;
    }

    if (weightKg > 50 && totalFluid > 2400) {
      totalFluid = 2400;
    }

    return totalFluid;
  }

  double calculateSurfaceAreaBasedFluid(double weightKg) {
    double estimatedBSA =
        0.024265 * (weightKg * 0.5378);
    if (weightKg < 40) {
      estimatedBSA = 0.05 * weightKg + 0.05;
    }

    return estimatedBSA * 1500;
  }

  double convertWeight(double weight, String unit) {
    if (unit == 'kg') return weight;
    if (unit == 'lbs') return weight * 0.453592;
    return weight;
  }

  String? validateInputs(
    double? weight,
    double? highConc,
    double? lowConc,
    double? desiredConc,
  ) {
    if (weight == null || weight <= 0) {
      return "Please enter a valid weight greater than 0.";
    }

    if (weight < 0.5 || weight > 300) {
      return "Weight should be between 0.5 kg and 300 kg for safety.";
    }

    if (highConc != null && (highConc < 0 || highConc > 70)) {
      return "Highest concentration should be between 0% and 70% for safety.";
    }

    if (lowConc != null && (lowConc < 0 || lowConc > 50)) {
      return "Lowest concentration should be between 0% and 50%.";
    }

    if (desiredConc != null && (desiredConc < 0 || desiredConc > 50)) {
      return "Desired concentration should be between 0% and 50% for safety.";
    }

    if (lowConc != null && desiredConc != null && lowConc > desiredConc) {
      return "Lowest concentration must be less than or equal to desired concentration.";
    }

    if (highConc != null && desiredConc != null && desiredConc > highConc) {
      return "Desired concentration cannot exceed the highest concentration.";
    }

    if (highConc != null &&
        lowConc != null &&
        highConc == lowConc &&
        highConc > 0) {
      return "Cannot mix two identical concentrations. Use direct administration or choose different concentrations.";
    }

    return null;
  }

  Map<String, dynamic> calculateDextroseMixing(
    double totalVolume,
    double highConc,
    double lowConc,
    double desiredConc,
  ) {
    double highConcVolume = 0;
    double lowConcVolume = 0;
    String mixingInstructions = "";
    bool isPossible = true;

    if (highConc == lowConc) {
      if (highConc == desiredConc) {
        highConcVolume = totalVolume;
        lowConcVolume = 0;
        mixingInstructions =
            "Use ${totalVolume.toStringAsFixed(0)} ml of ${_formatConcentration(highConc)} directly (no mixing required).";
      } else {
        isPossible = false;
        mixingInstructions =
            "Cannot achieve desired concentration with identical stock solutions.";
      }
    } else {
      if (desiredConc >= lowConc && desiredConc <= highConc) {
        highConcVolume =
            ((desiredConc - lowConc) * totalVolume) / (highConc - lowConc);
        lowConcVolume = totalVolume - highConcVolume;

        if (highConcVolume >= 0 && lowConcVolume >= 0) {
          mixingInstructions =
              "Mix ${highConcVolume.toStringAsFixed(1)} ml of ${_formatConcentration(highConc)} "
              "with ${lowConcVolume.toStringAsFixed(1)} ml of ${_formatConcentration(lowConc)} "
              "to make ${totalVolume.toStringAsFixed(0)} ml of ${_formatConcentration(desiredConc)}.";
        } else {
          isPossible = false;
          mixingInstructions =
              "Invalid mixing calculation - negative volumes result.";
        }
      } else {
        isPossible = false;
        mixingInstructions =
            "Desired concentration ($desiredConc%) is outside the range of available concentrations ($lowConc% - $highConc%).";
      }
    }

    return {
      'highConcVolume': highConcVolume,
      'lowConcVolume': lowConcVolume,
      'mixingInstructions': mixingInstructions,
      'isPossible': isPossible,
    };
  }

  String _formatConcentration(double conc) {
    if (conc == 0) return "Normal Saline (0.9% NaCl)";
    if (conc == 5) return "D5% (5% Dextrose)";
    if (conc == 10) return "D10% (10% Dextrose)";
    if (conc == 25) return "D25% (25% Dextrose)";
    if (conc == 40) return "D40% (40% Dextrose)";
    if (conc == 50) return "D50% (50% Dextrose)";
    return "D${conc.toInt()}% (${conc.toStringAsFixed(1)}% Dextrose)";
  }

  List<Map<String, dynamic>> getCommonPreparations() {
    return [
      {
        'name': 'D5 from D40 + NS',
        'desired': 5.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D5% from D40% and Normal Saline',
      },
      {
        'name': 'D10 from D40 + NS',
        'desired': 10.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D10% from D40% and Normal Saline',
      },
      {
        'name': 'D15 from D40 + NS',
        'desired': 15.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D15% from D40% and Normal Saline',
      },
      {
        'name': 'D20 from D40 + NS',
        'desired': 20.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D20% from D40% and Normal Saline',
      },
      {
        'name': 'D25 from D40 + D10',
        'desired': 25.0,
        'high': 40.0,
        'low': 10.0,
        'description': 'Prepare D25% from D40% and D10%',
      },
      {
        'name': 'D5 from D10 + NS',
        'desired': 5.0,
        'high': 10.0,
        'low': 0.0,
        'description': 'Prepare D5% from D10% and Normal Saline',
      },
      {
        'name': 'D5 from D50 + NS',
        'desired': 5.0,
        'high': 50.0,
        'low': 0.0,
        'description': 'Prepare D5% from D50% and Normal Saline',
      },
      {
        'name': 'D10 from D50 + NS',
        'desired': 10.0,
        'high': 50.0,
        'low': 0.0,
        'description': 'Prepare D10% from D50% and Normal Saline',
      },
      {
        'name': 'D12.5 from D25 + NS',
        'desired': 12.5,
        'high': 25.0,
        'low': 0.0,
        'description': 'Prepare D12.5% from D25% and Normal Saline',
      },
      {
        'name': 'Custom',
        'desired': 0.0,
        'high': 0.0,
        'low': 0.0,
        'description': 'Enter custom concentrations',
      },
    ];
  }

  Map<String, double> calculateElectrolytes(double weightKg) {
    return {
      'sodium': weightKg * 2.0,
      'potassium': weightKg * 1.5,
      'chloride': weightKg * 2.0,
    };
  }

  void _calculate() {
    final weightInput = double.tryParse(_weightController.text);
    final highConc = double.tryParse(_highConcController.text) ?? 40;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;
    final desiredConc = double.tryParse(_desiredConcController.text) ?? 10;

    final weight = weightInput != null
        ? convertWeight(weightInput, _selectedWeightUnit)
        : null;

    final validationError = validateInputs(
      weight,
      highConc,
      lowConc,
      desiredConc,
    );
    if (validationError != null) {
      _showErrorDialog(validationError);
      return;
    }

    final weightKg = weight!;

    double totalMF;
    if (_selectedMethod == 'holliday-segar') {
      totalMF = calculateHollidaySegarFluid(weightKg);
    } else {
      totalMF = calculateSurfaceAreaBasedFluid(weightKg);
    }

    final hourlyRate = totalMF / 24;

    final volume4hrs = hourlyRate * 4;
    final volume8hrs = hourlyRate * 8;
    final volume12hrs = hourlyRate * 12;

    final maintenanceSaline = totalMF * 0.3;
    final dextroseVolume = totalMF * 0.7;

    final eightHourDextroseVolume = dextroseVolume / 3;
    final dextroseMixing = calculateDextroseMixing(
      eightHourDextroseVolume,
      highConc,
      lowConc,
      desiredConc,
    );

    final mlPerMinute = volume8hrs / (8 * 60);
    final dropsPerMinute20 = mlPerMinute * 20;

    final electrolytes = calculateElectrolytes(weightKg);

    String highConcLabel = _formatConcentration(highConc);
    String lowConcLabel = _formatConcentration(lowConc);
    String desiredConcLabel = _formatConcentration(desiredConc);

    List<String> warnings = [];
    if (weightKg < 1) {
      warnings.add("⚠️ Very low weight - consider NICU protocols");
    }
    if (weightKg > 100) {
      warnings.add("⚠️ Adult weight - consider adult fluid protocols");
    }
    if (desiredConc > 12.5) {
      warnings.add("⚠️ High dextrose concentration - monitor glucose levels");
    }
    if (totalMF > 3000) {
      warnings.add("⚠️ High fluid volume - monitor for fluid overload");
    }
    if (desiredConc < 5 && weightKg < 10) {
      warnings.add("⚠️ Low dextrose concentration for pediatric patient");
    }
    if (!dextroseMixing['isPossible']) {
      warnings.add(
        "⚠️ Dextrose mixing calculation issue - check concentrations",
      );
    }

    List<String> recommendations = [];
    if (weightKg < 10) {
      recommendations.add(
        "💡 Consider D10% for maintenance in pediatric patients",
      );
    }
    if (weightKg > 20) {
      recommendations.add("💡 Consider D5% for maintenance in larger patients");
    }
    if (desiredConc == 5.0) {
      recommendations.add("💡 D5% is commonly used for maintenance fluid");
    }
    if (desiredConc == 10.0) {
      recommendations.add(
        "💡 D10% provides adequate caloric support for pediatric patients",
      );
    }

    setState(() {
      _results = {
        'weight': weightKg,
        'method': _selectedMethod,
        'totalMF': totalMF,
        'hourlyRate': hourlyRate,
        'volume4hrs': volume4hrs,
        'volume8hrs': volume8hrs,
        'volume12hrs': volume12hrs,
        'maintenanceSaline': maintenanceSaline,
        'dextroseVolume': dextroseVolume,
        'highConcVolume': dextroseMixing['highConcVolume'],
        'lowConcVolume': dextroseMixing['lowConcVolume'],
        'mixingInstructions': dextroseMixing['mixingInstructions'],
        'mixingPossible': dextroseMixing['isPossible'],
        'dropsPerMinute20': dropsPerMinute20,
        'highConcLabel': highConcLabel,
        'lowConcLabel': lowConcLabel,
        'desiredConcLabel': desiredConcLabel,
        'desiredConc': desiredConc,
        'electrolytes': electrolytes,
        'warnings': warnings,
        'recommendations': recommendations,
        'calculatedAt': DateTime.now(),
      };
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => HibirGlassDialog(
        title: const Text('Input Error'),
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
      _results = null;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _highConcController.dispose();
    _lowConcController.dispose();
    _desiredConcController.dispose();
    super.dispose();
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
                    'Maintenance Fluid',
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
                                '👶 Pediatrics • Fluids & Electrolytes',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Holliday-Segar 100/50/20 & Dextrose Mixing Calculator',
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
                      if (_results != null) ...[
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildSimpleResultsCard(context, theme, cs),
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

  Widget _buildInputCard(BuildContext context, ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
            Text(
              'Patient Information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Wrap(
              spacing: AppTheme.spaceMd,
              runSpacing: AppTheme.spaceMd,
              children: [
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Patient Weight',
                      isDense: true,
                      prefixIcon: Icon(Icons.monitor_weight),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                SizedBox(
                  width: 100,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedWeightUnit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'kg', child: Text('kg')),
                      DropdownMenuItem(value: 'lbs', child: Text('lbs')),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedWeightUnit = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _selectedMethod,
              decoration: const InputDecoration(
                labelText: 'Method',
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'holliday-segar',
                  child: Text('Holliday-Segar'),
                ),
                DropdownMenuItem(
                  value: 'surface-area',
                  child: Text('Body Surface Area'),
                ),
              ],
              onChanged: (value) => setState(() => _selectedMethod = value!),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            const Divider(),
            const SizedBox(height: AppTheme.spaceMd),
            Text(
              'Dextrose Preparation',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Wrap(
              spacing: AppTheme.spaceMd,
              runSpacing: AppTheme.spaceMd,
              children: [
                SizedBox(
                  width: 145,
                  child: TextField(
                    controller: _highConcController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock A (%)',
                      hintText: 'e.g., 40',
                      isDense: true,
                      suffixText: '%',
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                SizedBox(
                  width: 145,
                  child: TextField(
                    controller: _lowConcController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock B (%)',
                      hintText: 'e.g., 0',
                      isDense: true,
                      suffixText: '%',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            TextField(
              controller: _desiredConcController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Desired Concentration (%)',
                hintText: 'e.g., 10',
                isDense: true,
                suffixText: '%',
                prefixIcon: Icon(Icons.medical_services),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Example: D10 from D40 (Stock A=40, Stock B=0, Desired=10)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            CalculatorActionRow(onCalculate: _calculate, onReset: _clearAll),
          ],
        );
  }

  Widget _buildSimpleResultsCard(BuildContext context, ThemeData theme, ColorScheme cs) {
    final results = _results!;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fluid Requirements (8-Hour Shift)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            _buildFluidRow(
              context,
              cs,
              '8-Hour Volume',
              '${results['volume8hrs'].toStringAsFixed(0)} ml',
              isHighlight: true,
            ),
            const SizedBox(height: AppTheme.spaceLg),
            if (lowConc == 0) ...[
              _buildFluidRow(
                context,
                cs,
                '${results['highConcLabel']} (Stock A)',
                '${(results['highConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: AppTheme.spaceSm),
              _buildFluidRow(
                context,
                cs,
                'Normal Saline (NS)',
                '${((results['lowConcVolume'] + results['maintenanceSaline']) / 3).toStringAsFixed(0)} ml',
              ),
            ] else ...[
              _buildFluidRow(
                context,
                cs,
                '${results['highConcLabel']} (Stock A)',
                '${(results['highConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: AppTheme.spaceSm),
              _buildFluidRow(
                context,
                cs,
                '${results['lowConcLabel']} (Stock B)',
                '${(results['lowConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: AppTheme.spaceSm),
              _buildFluidRow(
                context,
                cs,
                'Normal Saline',
                '${(results['maintenanceSaline'] / 3).toStringAsFixed(0)} ml',
              ),
            ],
            const SizedBox(height: AppTheme.spaceMd),
            const SizedBox(height: AppTheme.spaceLg),
            _buildFluidRow(
              context,
              cs,
              'Drip Rate (20 drops/ml)',
              '${results['dropsPerMinute20'].toStringAsFixed(0)} drops/min',
            ),
            const SizedBox(height: AppTheme.spaceMd),
            if (results['mixingPossible'] == true) ...[
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.infoColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Text(
                  results['mixingInstructions'],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
  }

  Widget _buildFluidRow(
    BuildContext context,
    ColorScheme cs,
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
            color: isHighlight ? cs.primary : cs.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: FontWeight.bold,
            color: isHighlight ? cs.primary : cs.onSurface,
          ),
        ),
      ],
    );
  }
}
