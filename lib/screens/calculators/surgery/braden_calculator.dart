import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class BradenScoreCalculator extends StatefulWidget {
  const BradenScoreCalculator({super.key});

  @override
  State<BradenScoreCalculator> createState() => _BradenScoreCalculatorState();
}

class _BradenScoreCalculatorState extends State<BradenScoreCalculator> {
  String? sensoryPerception;
  String? moisture;
  String? activity;
  String? mobility;
  String? nutrition;
  String? frictionShear;

  final List<CalculatorOption> sensoryOptions = [
    CalculatorOption(label: "Completely limited (1 point)", value: "1"),
    CalculatorOption(label: "Very limited (2 points)", value: "2"),
    CalculatorOption(label: "Slightly limited (3 points)", value: "3"),
    CalculatorOption(label: "No limitation (4 points)", value: "4"),
  ];

  final List<CalculatorOption> moistureOptions = [
    CalculatorOption(label: "Constantly moist (1 point)", value: "1"),
    CalculatorOption(label: "Moist (2 points)", value: "2"),
    CalculatorOption(label: "Occasionally moist (3 points)", value: "3"),
    CalculatorOption(label: "Rarely moist (4 points)", value: "4"),
  ];

  final List<CalculatorOption> activityOptions = [
    CalculatorOption(label: "Bedfast (1 point)", value: "1"),
    CalculatorOption(label: "Chairfast (2 points)", value: "2"),
    CalculatorOption(label: "Slight limitation (3 points)", value: "3"),
    CalculatorOption(label: "No limitation (4 points)", value: "4"),
  ];

  final List<CalculatorOption> mobilityOptions = [
    CalculatorOption(label: "Immobile (1 point)", value: "1"),
    CalculatorOption(label: "Quite limited (2 points)", value: "2"),
    CalculatorOption(label: "Slight limitation (3 points)", value: "3"),
    CalculatorOption(label: "Normal mobility (4 points)", value: "4"),
  ];

  final List<CalculatorOption> nutritionOptions = [
    CalculatorOption(label: "Very poor (1 point)", value: "1"),
    CalculatorOption(label: "Inadequate (2 points)", value: "2"),
    CalculatorOption(label: "Adequate (3 points)", value: "3"),
    CalculatorOption(label: "Excellent (4 points)", value: "4"),
  ];

  final List<CalculatorOption> frictionShearOptions = [
    CalculatorOption(label: "Significant problem (1 point)", value: "1"),
    CalculatorOption(label: "Potential problem (2 points)", value: "2"),
    CalculatorOption(label: "No apparent problem (3 points)", value: "3"),
  ];

  int calculateScore() {
    int score = 0;

    if (sensoryPerception != null) score += int.parse(sensoryPerception!);
    if (moisture != null) score += int.parse(moisture!);
    if (activity != null) score += int.parse(activity!);
    if (mobility != null) score += int.parse(mobility!);
    if (nutrition != null) score += int.parse(nutrition!);
    if (frictionShear != null) score += int.parse(frictionShear!);

    return score;
  }

  String getRiskLevel(int score) {
    if (score <= 9) return "Very High Risk";
    if (score <= 12) return "High Risk";
    if (score <= 14) return "Moderate Risk";
    if (score <= 18) return "Mild Risk";
    return "No Risk";
  }

  Color getRiskColor(int score) {
    if (score <= 9) return AppTheme.errorColor.withValues(alpha: 0.9);
    if (score <= 12) return AppTheme.errorColor;
    if (score <= 14) return AppTheme.warningColor;
    if (score <= 18) return AppTheme.warningColor.withValues(alpha: 0.9);
    return AppTheme.successColor;
  }

  bool get allFieldsSelected =>
      sensoryPerception != null &&
      moisture != null &&
      activity != null &&
      mobility != null &&
      nutrition != null &&
      frictionShear != null;

  void _clearAll() {
    setState(() {
      sensoryPerception = null;
      moisture = null;
      activity = null;
      mobility = null;
      nutrition = null;
      frictionShear = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final score = calculateScore();
    final riskLevel = getRiskLevel(score);
    final theme = Theme.of(context);
    final surgeryColor = AppTheme.surgeryColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.surgeryColor,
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
                    tooltip: 'Reset checklist',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Braden Scale',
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
                                color: surgeryColor.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🔪 Surgery • Wound Care',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Pressure Ulcer Risk Assessment',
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
                      Column(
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
                                  Icons.assessment,
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Text(
                                'Risk Factors Assessment',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          CalculatorOptionButton(
                            selectedValue: sensoryPerception,
                            placeholder: "Select Sensory Perception",
                            options: sensoryOptions,
                            onSelected: (value) =>
                                setState(() => sensoryPerception = value),
                          ),
                          CalculatorOptionButton(
                            selectedValue: moisture,
                            placeholder: "Select Moisture",
                            options: moistureOptions,
                            onSelected: (value) =>
                                setState(() => moisture = value),
                          ),
                          CalculatorOptionButton(
                            selectedValue: activity,
                            placeholder: "Select Activity",
                            options: activityOptions,
                            onSelected: (value) =>
                                setState(() => activity = value),
                          ),
                          CalculatorOptionButton(
                            selectedValue: mobility,
                            placeholder: "Select Mobility",
                            options: mobilityOptions,
                            onSelected: (value) =>
                                setState(() => mobility = value),
                          ),
                          CalculatorOptionButton(
                            selectedValue: nutrition,
                            placeholder: "Select Nutrition",
                            options: nutritionOptions,
                            onSelected: (value) =>
                                setState(() => nutrition = value),
                          ),
                          CalculatorOptionButton(
                            selectedValue: frictionShear,
                            placeholder: "Select Friction & Shear",
                            options: frictionShearOptions,
                            onSelected: (value) =>
                                setState(() => frictionShear = value),
                          ),
                          if (allFieldsSelected) ...[
                            const SizedBox(height: AppTheme.spaceLg),
                            HibirGlassActionButton(
                              label: 'Clear all Braden assessment inputs',
                              tooltip: 'Clear All',
                              onPressed: _clearAll,
                              width: double.infinity,
                              height: 52,
                              icon: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.refresh_rounded),
                                  SizedBox(width: AppTheme.spaceSm),
                                  Text('Clear All'),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (allFieldsSelected) ...[
                        const SizedBox(height: AppTheme.spaceLg),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            color: getRiskColor(score).withValues(alpha: 0.1),
                            border: Border.all(
                              color: getRiskColor(score).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(AppTheme.spaceSm),
                                    decoration: BoxDecoration(
                                      color: getRiskColor(score),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                    ),
                                    child: Icon(
                                      score <= 12
                                          ? Icons.warning
                                          : Icons.check_circle,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: AppTheme.spaceMd),
                                  Text(
                                    'Risk Assessment Results',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: getRiskColor(score),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spaceLg),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Braden Score',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$score / 23',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: getRiskColor(score),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: AppTheme.spaceXl),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Risk Level',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    riskLevel,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: getRiskColor(score),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildInterpretationCard(),
                      ],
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

  Widget _buildInterpretationCard() {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Risk Level Interpretation:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          const Text('• ≤9: Very High Risk', style: TextStyle(fontSize: 14)),
          const SizedBox(height: AppTheme.spaceXs),
          const Text('• 10-12: High Risk', style: TextStyle(fontSize: 14)),
          const SizedBox(height: AppTheme.spaceXs),
          const Text(
            '• 13-14: Moderate Risk',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          const Text('• 15-18: Mild Risk', style: TextStyle(fontSize: 14)),
          const SizedBox(height: AppTheme.spaceXs),
          const Text('• 19-23: No Risk', style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
