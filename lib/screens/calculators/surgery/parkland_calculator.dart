import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../widgets/calculator_widgets.dart';
import '../../../constants/theme.dart';

class ParklandCalculator extends StatefulWidget {
  const ParklandCalculator({super.key});

  @override
  State<ParklandCalculator> createState() => _ParklandCalculatorState();
}

class _ParklandCalculatorState extends State<ParklandCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _burnAreaController = TextEditingController();

  double? totalCrystalloid;
  double? rateFirst8Hours;
  double? rateNext16Hours;

  bool _showRuleOfNines = false;

  void calculateFluidResuscitation() {
    final weightValue = double.tryParse(_weightController.text);
    final burnAreaValue = double.tryParse(_burnAreaController.text);

    if (weightValue == null ||
        burnAreaValue == null ||
        weightValue <= 0 ||
        burnAreaValue <= 0) {
      setState(() {
        totalCrystalloid = null;
        rateFirst8Hours = null;
        rateNext16Hours = null;
      });
      return;
    }

    setState(() {
      totalCrystalloid = 4 * weightValue * burnAreaValue;
      rateFirst8Hours = (totalCrystalloid! * 0.5) / 8;
      rateNext16Hours = (totalCrystalloid! * 0.5) / 16;
    });
  }

  void _clearAll() {
    setState(() {
      _weightController.clear();
      _burnAreaController.clear();
      totalCrystalloid = null;
      rateFirst8Hours = null;
      rateNext16Hours = null;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _burnAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final weightVal = double.tryParse(_weightController.text) ?? 0;
    final isPediatric = weightVal > 0 && weightVal < 30;
    final surgeryColor = AppTheme.surgeryColor;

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
                    'Parkland Formula',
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
                          surgeryColor.withAlpha(30),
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
                                color: surgeryColor.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🔪 Surgery • Burns & Trauma',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Parkland Burn Resuscitation & Fluid Titration',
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
                      Card(
                        color: cs.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Patient Information',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        const SizedBox(height: AppTheme.spaceMd),
                        TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Patient Weight (kg)',
                            hintText: 'e.g., 65',
                            prefixIcon: Icon(Icons.monitor_weight_outlined),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        TextField(
                          controller: _burnAreaController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                'Burn Area % TBSA (2nd & 3rd degree only)',
                            hintText: 'e.g., 25',
                            prefixIcon: const Icon(Icons.percent),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showRuleOfNines
                                    ? Icons.visibility_off
                                    : Icons.help_outline,
                              ),
                              tooltip: 'Rule of Nines Reference',
                              onPressed: () {
                                setState(() {
                                  _showRuleOfNines = !_showRuleOfNines;
                                });
                              },
                            ),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        if (_showRuleOfNines) ...[
                          const SizedBox(height: AppTheme.spaceMd),
                          _buildRuleOfNinesGuide(context),
                        ],
                        const SizedBox(height: AppTheme.spaceLg),
                        CalculatorActionRow(
                          onCalculate: calculateFluidResuscitation,
                          onReset: _clearAll,
                        ),
                      ],
                    ),
                  ),
                ),
                if (totalCrystalloid != null) ...[
                  const SizedBox(height: AppTheme.spaceLg),
                  Card(
                    color: cs.surfaceContainerLow,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        color: cs.primary.withValues(alpha: 0.06),
                      ),
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.water_drop,
                                color: cs.primary,
                                size: 26,
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Text(
                                'Resuscitation Fluid (Ringer\'s Lactate)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildFluidMetric(
                            title: 'Total 24-Hour Fluid (Parkland)',
                            value: '${totalCrystalloid!.toStringAsFixed(0)} mL',
                            subtitle:
                                '4 mL × ${weightVal.toStringAsFixed(1)} kg × ${_burnAreaController.text}% TBSA',
                            isPrimary: true,
                          ),
                          const Divider(height: AppTheme.spaceXl),
                          Row(
                            children: [
                              Expanded(
                                child: _buildFluidRateCard(
                                  title: 'First 8 Hours',
                                  totalMl: totalCrystalloid! * 0.5,
                                  ratePerHour: rateFirst8Hours!,
                                  color: AppTheme.errorColor,
                                  subtitle: '50% of total from burn time',
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Expanded(
                                child: _buildFluidRateCard(
                                  title: 'Next 16 Hours',
                                  totalMl: totalCrystalloid! * 0.5,
                                  ratePerHour: rateNext16Hours!,
                                  color: AppTheme.infoColor,
                                  subtitle: 'Remaining 50%',
                                ),
                              ),
                            ],
                          ),
                          if (isPediatric) ...[
                            const SizedBox(height: AppTheme.spaceLg),
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spaceMd),
                              decoration: BoxDecoration(
                                color: AppTheme.pediatricsColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                border: Border.all(
                                  color: AppTheme.pediatricsColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.child_care,
                                        size: 18,
                                        color: AppTheme.pediatricsColor,
                                      ),
                                      const SizedBox(width: AppTheme.spaceXs),
                                      const Text(
                                        'Pediatric Patient Alert (< 30 kg)',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: AppTheme.pediatricsColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppTheme.spaceXs),
                                  const Text(
                                    'Children have smaller glycogen stores and risk hypoglycemia! In addition to Ringer\'s Lactate resuscitation, add maintenance fluid containing 5% Dextrose (e.g., D5W in 0.45% Saline) via Holliday-Segar formula.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Divider(height: AppTheme.spaceXl),
                          _buildClinicalTargetsSection(context, isPediatric),
                        ],
                      ),
                    ),
                  ),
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

  Widget _buildRuleOfNinesGuide(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rule of Nines (% TBSA for Adults):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          const Text(
            '• Head & Neck: 9% (4.5% anterior, 4.5% posterior)\n'
            '• Anterior Trunk (Chest & Abdomen): 18%\n'
            '• Posterior Trunk (Upper & Lower Back): 18%\n'
            '• Each Upper Extremity: 9% (4.5% front, 4.5% back)\n'
            '• Each Lower Extremity: 18% (9% anterior, 9% posterior)\n'
            '• Perineum / Genitalia: 1%\n'
            '• Patient\'s Palm (with fingers): ~1% TBSA (useful for scattered burns)',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            'Note: 1st degree burns (sunburn/superficial erythema without blisters) are NOT counted in TBSA.',
            style: TextStyle(
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFluidMetric({
    required String title,
    required String value,
    required String subtitle,
    bool isPrimary = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isPrimary ? 15 : 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXs),
        Text(
          value,
          style: TextStyle(
            fontSize: isPrimary ? 24 : 18,
            fontWeight: FontWeight.bold,
            color: cs.primary,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildFluidRateCard({
    required String title,
    required double totalMl,
    required double ratePerHour,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            '${ratePerHour.toStringAsFixed(0)} mL/hr',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            'Total: ${totalMl.toStringAsFixed(0)} mL',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildClinicalTargetsSection(BuildContext context, bool isPediatric) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.monitor_heart, size: 20, color: AppTheme.primaryColor),
            SizedBox(width: AppTheme.spaceSm),
            Text(
              'Resuscitation Endpoints & Monitoring',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          isPediatric
              ? '• Target Urine Output: 1.0 – 1.5 mL/kg/hr.\n'
                    '• Titration: Adjust fluid infusion rate up or down by 20–30% each hour based on hourly urine output.\n'
                    '• Timing: The 8-hour window is calculated from TIME OF BURN, not time of hospital arrival!\n'
                    '• Analgesia: IV Morphine (0.1 mg/kg) or Tramadol. Avoid IM injections in burns.\n'
                    '• Tetanus Prophylaxis: Tetanus Toxoid 0.5 mL IM + Tetanus Antitoxin (TAT 1500–3000 IU) if contaminated.'
              : '• Target Urine Output: 0.5 – 1.0 mL/kg/hr (approx. 30–50 mL/hr in an adult).\n'
                    '• In electrical burns with myoglobinuria: Aim for 1.5 – 2.0 mL/kg/hr (75–100 mL/hr) until urine clears.\n'
                    '• Titration: Adjust fluid infusion rate up or down by 20–30% each hour based on hourly urine output.\n'
                    '• Timing: The 8-hour window starts from TIME OF BURN INJURY, not hospital arrival!\n'
                    '• Avoid fluid creep: Over-resuscitation causes pulmonary edema and abdominal compartment syndrome.',
          style: const TextStyle(fontSize: 12, height: 1.4),
        ),
      ],
    );
  }
}
