import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class DehydrationFluidCalculator extends StatefulWidget {
  const DehydrationFluidCalculator({super.key});

  @override
  State<DehydrationFluidCalculator> createState() =>
      _DehydrationFluidCalculatorState();
}

class _DehydrationFluidCalculatorState
    extends State<DehydrationFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();

  String? _selectedDehydration;
  String? _selectedDehydrationSeverity;

  Map<String, dynamic>? _result;

  final List<CalculatorOption> dehydrationOptions = [
    CalculatorOption(label: "No Dehydration (Plan A)", value: "A"),
    CalculatorOption(
      label: "Some Dehydration (Plan B)",
      value: "B",
    ),
    CalculatorOption(
      label: "Severe Dehydration (Plan C)",
      value: "C",
    ),
  ];

  final List<CalculatorOption> severeOptions = [
    CalculatorOption(label: "Infants (< 12 months)", value: "infant"),
    CalculatorOption(label: "Children (≥ 12 months)", value: "child"),
  ];

  String getDehydrationPlan() {
    switch (_selectedDehydration) {
      case "A":
        return "Plan A - Home Treatment";
      case "B":
        return "Plan B - Rehydration Therapy";
      case "C":
        return "Plan C - Rapid IV Rehydration";
      default:
        return "";
    }
  }

  Color getPlanColor() {
    switch (_selectedDehydration) {
      case "A":
        return AppTheme.successColor;
      case "B":
        return AppTheme.warningColor;
      case "C":
        return AppTheme.errorColor;
      default:
        return AppTheme.warningColor;
    }
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text);

    if (weight == null || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight')),
      );
      return;
    }

    if (_selectedDehydration == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select dehydration level')),
      );
      return;
    }

    if (_selectedDehydration == "C" && _selectedDehydrationSeverity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select age group for Plan C')),
      );
      return;
    }

    setState(() {
      _result = _buildPlanResult(weight);
    });
  }

  Map<String, dynamic> _buildPlanResult(double weight) {
    switch (_selectedDehydration) {
      case "A":
        return {
          "plan": "Plan A",
          "color": AppTheme.successColor,
          "treatment": "Home Treatment - No Dehydration",
          "recommendations": [
            {"title": "ORS Solution", "text": "Give 75 mL/kg ORS over 4 hours"},
            {
              "title": "Zinc Supplementation",
              "text":
                  "20 mg/day for 10-14 days (10 mg/day for infants < 6 months)",
            },
            {"title": "Continue Breastfeeding", "text": "As frequently as desired"},
            {
              "title": "Continue Regular Diet",
              "text": "Avoid highly sugary or osmotically concentrated foods",
            },
            {
              "title": "Reassess",
              "text": "If not improving or worsens, reassess within 24 hours",
            },
          ],
        };
      case "B":
        return {
          "plan": "Plan B",
          "color": AppTheme.warningColor,
          "treatment": "Rehydration Therapy - Some Dehydration",
          "ors_total": (75 * weight).roundToDouble(),
          "ors_rate": (75 * weight / 4).roundToDouble(),
          "duration_hours": 4,
          "sips_frequency": "1-2 teaspoons every 1-2 minutes",
          "recommendations": [
            {
              "title": "Total ORS Volume",
              "text":
                  "${(75 * weight).toStringAsFixed(0)} mL over 4 hours (75 mL/kg)",
            },
            {
              "title": "Administration",
              "text": "1-2 teaspoons (5-10 mL) every 1-2 minutes",
            },
            {
              "title": "For Infants",
              "text":
                  "Continue breastfeeding; give ORS between feeds via syringe or cup/spoon",
            },
            {
              "title": "Reassessment",
              "text":
                  "Every 1-2 hours; if vomiting, give smaller amounts more frequently",
            },
            {
              "title": "After 4 Hours",
              "text":
                  "Reassess hydration status; switch to Plan A if improved; Plan C if worsened",
            },
          ],
        };
      case "C":
        final isInfant = _selectedDehydrationSeverity == "infant";
        return {
          "plan": "Plan C",
          "color": AppTheme.errorColor,
          "treatment": "Rapid IV Rehydration - Severe Dehydration",
          "phase1_volume": (30 * weight).roundToDouble(),
          "phase1_duration_min": isInfant ? 60 : 30,
          "phase2_volume": (70 * weight).roundToDouble(),
          "phase2_duration_hr": isInfant ? 5 : 2.5,
          "total_volume": (100 * weight).roundToDouble(),
          "total_duration_hr": isInfant ? 6 : 3,
          "age_group": isInfant ? "Infants (< 12 months)" : "Children (≥ 12 months)",
          "fluid_type": "Ringer's Lactate (RL) or Normal Saline (NS)",
          "resomal_5ml_kg": 5 * weight,
          "recommendations": [
            {
              "title": "Phase 1 (${isInfant ? "1 hour" : "30 minutes"})",
              "text":
                  "IV ${(30 * weight).toStringAsFixed(0)} mL (30 mL/kg) RL/NS\n${isInfant ? "1 Hour" : "30 minutes"}",
            },
            {
              "title": "Phase 2 (${isInfant ? "5 hours" : "2.5 hours"})",
              "text":
                  "IV ${(70 * weight).toStringAsFixed(0)} mL (70 mL/kg) RL/NS\n${isInfant ? "5 Hours" : "2.5 Hours"}",
            },
            {
              "title": "ReSoMal",
              "text":
                  "Give ReSoMal at 5 mL/kg/hour (${(5 * weight).toStringAsFixed(0)} mL/hr) when child can drink",
            },
            {
              "title": "Total IV Volume",
              "text":
                  "${(100 * weight).toStringAsFixed(0)} mL (100 mL/kg) over ${isInfant ? "6 hours" : "3 hours"}",
            },
            {
              "title": "Monitoring",
              "text":
                  "Check pulse, respiration, skin turgor, mental status every 15-30 minutes",
            },
            {
              "title": "Referral / Emergency",
              "text":
                  "Monitor closely for shock; if no IV access, give ORS or refer immediately",
            },
          ],
        };
      default:
        return {};
    }
  }

  void _clearAll() {
    setState(() {
      _weightController.clear();
      _selectedDehydration = null;
      _selectedDehydrationSeverity = null;
      _result = null;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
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
                    'Dehydration & Fluids',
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
                                '👶 Pediatrics • Fluids & Emergency',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'IMNCI Dehydration Assessment & Rehydration Protocols',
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
                        child: _buildNoteCard(theme, cs),
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Card(
                        color: cs.surfaceContainerLow,
                        child: _buildInputCard(theme, cs),
                      ),
                      if (_result != null) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        Card(
                          color: cs.surfaceContainerLow,
                          child: _buildResultsCard(theme, cs),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        Card(
                          color: cs.surfaceContainerLow,
                          child: Padding(
                            padding: const EdgeInsets.all(AppTheme.spaceLg),
                            child: _buildInfoCard(cs),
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

  Widget _buildNoteCard(ThemeData theme, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceXl),
      child: Container(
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
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Text(
                  'Clinical Note',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warningColor.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Text(
              'Based on Integrated Management of Neonatal and Childhood Illness (IMNCI) guidelines. Assess hydration status by checking general condition, eyes, tears, mouth/tongue, and skin pinch.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(ThemeData theme, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  Icons.water_drop,
                  color: cs.primary.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Text(
                'Assessment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Enter child weight and dehydration classification',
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

          CalculatorOptionButton(
            selectedValue: _selectedDehydration,
            placeholder: "Select Dehydration Plan",
            options: dehydrationOptions,
            onSelected: (value) => setState(() {
              _selectedDehydration = value;
              if (value != "C") _selectedDehydrationSeverity = null;
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),

          if (_selectedDehydration == "C")
            Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spaceLg),
              child: CalculatorOptionButton(
                selectedValue: _selectedDehydrationSeverity,
                placeholder: "Select Age Group for Plan C",
                options: severeOptions,
                onSelected: (value) => setState(() {
                  _selectedDehydrationSeverity = value;
                }),
              ),
            ),

          CalculatorActionRow(onCalculate: _calculate, onReset: _clearAll),
        ],
      ),
    );
  }

  Widget _buildResultsCard(ThemeData theme, ColorScheme cs) {
    final r = _result!;
    final color = r['color'] as Color;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceXxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: const Icon(
                  Icons.local_hospital,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spaceLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r['treatment'] as String,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      r['plan'] as String,
                      style: theme.textTheme.bodyMedium?.copyWith(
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

          if (r['ors_total'] != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceLg,
                AppTheme.spaceXl,
                AppTheme.spaceLg,
                AppTheme.spaceXl,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                border: Border.all(color: color, width: 2),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              ),
              child: Column(
                children: [
                  Text(
                    'ORS Rehydration Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXl),
                  _buildHighlightedStat(
                    context,
                    'Total Volume',
                    '${(r['ors_total'] as double).toStringAsFixed(0)} mL',
                    '75 mL/kg × weight',
                    color,
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  _buildHighlightedStat(
                    context,
                    'Administration Rate',
                    '${(r['ors_rate'] as double).toStringAsFixed(0)} mL/hr',
                    'over ${r['duration_hours']} hours',
                    color,
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.timelapse, color: color),
                        const SizedBox(width: AppTheme.spaceSm),
                        Expanded(
                          child: Text(
                            r['sips_frequency'] as String,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          if (r['phase1_volume'] != null) ...[
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: cs.primary.withValues(alpha: 0.2),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'IV FLUID SUMMARY',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                  Text(
                    r['age_group'] as String,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    r['fluid_type'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Row(
              children: [
                Expanded(
                  child: _buildPhaseBox(
                    context,
                    'PHASE 1',
                    r['phase1_duration_min'] is int
                        ? '${r['phase1_duration_min']} min'
                        : '${r['phase1_duration_min']}',
                    '${(r['phase1_volume'] as double).toStringAsFixed(0)} mL',
                    AppTheme.errorColor,
                    '30 mL/kg',
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: _buildPhaseBox(
                    context,
                    'PHASE 2',
                    r['phase2_duration_hr'] is double
                        ? '${r['phase2_duration_hr']} hrs'
                        : '${r['phase2_duration_hr']}',
                    '${(r['phase2_volume'] as double).toStringAsFixed(0)} mL',
                    AppTheme.warningColor,
                    '70 mL/kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: AppTheme.successColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.water_drop,
                        color: AppTheme.successColor,
                      ),
                      const SizedBox(width: AppTheme.spaceSm),
                      Text(
                        'TOTAL: ${(r['total_volume'] as double).toStringAsFixed(0)} mL',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppTheme.successColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    '100 mL/kg over ${r['total_duration_hr']} hours | ReSoMal: ${(r['resomal_5ml_kg'] as double).toStringAsFixed(0)} mL/hr',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: AppTheme.spaceLg),
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: color.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.menu_book, color: color),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      'Detailed Recommendations',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                ...(r['recommendations'] as List<Map<String, dynamic>>).map(
                  (rec) => Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spaceXs,
                    ),
                    child: _buildRecommendationItem(rec['title'], rec['text']),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(String title, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: AppTheme.spaceXs),
          padding: const EdgeInsets.all(AppTheme.spaceXs),
          decoration: BoxDecoration(
            color: Colors.grey.shade400.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.chevron_right,
            size: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightedStat(
    BuildContext context,
    String label,
    String value,
    String subtext,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: AppTheme.spaceXs),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 26,
            color: color,
          ),
        ),
        Text(
          subtext,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildPhaseBox(
    BuildContext context,
    String title,
    String time,
    String volume,
    Color color,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceSm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: cs.surface,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            volume,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(ColorScheme cs) {
    return Container(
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
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: cs.primary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'IMNCI Dehydration Guide',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.primary.withValues(alpha: 0.9),
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _buildInfoRow("Plan A", "No dehydration - Home care with ORS + Zinc"),
          _buildInfoRow(
            "Plan B",
            "Some dehydration - 75 mL/kg ORS over 4 hours in facility",
          ),
          _buildInfoRow(
            "Plan C",
            "Severe dehydration - 100 mL/kg IV RL/NS (Phase 1 + 2)",
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'IMPORTANT: Always confirm IV access, monitor vital signs, and reassess frequently. For Plan C, infants receive 30 mL/kg over 60 min then 70 mL/kg over 5 hours; children receive 30 mL/kg over 30 min then 70 mL/kg over 2.5 hours.',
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

  Widget _buildInfoRow(String plan, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(
              plan,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(desc, style: const TextStyle(fontSize: 13, height: 1.3)),
          ),
        ],
      ),
    );
  }
}
