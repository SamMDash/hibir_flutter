import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class TriageCalculator extends StatefulWidget {
  const TriageCalculator({super.key});

  @override
  State<TriageCalculator> createState() => _TriageCalculatorState();
}

class _TriageCalculatorState extends State<TriageCalculator> {
  int? mobility;
  int? rrScore;
  int? hrScore;
  int? sbpScore;
  int? tempScore;
  int? avpuScore;
  bool isTrauma = false;

  bool hasRedDiscriminator = false;
  bool hasOrangeDiscriminator = false;

  bool get isTewsComplete =>
      mobility != null &&
      rrScore != null &&
      hrScore != null &&
      sbpScore != null &&
      tempScore != null &&
      avpuScore != null;

  bool get hasAssessment =>
      hasRedDiscriminator || hasOrangeDiscriminator || isTewsComplete;

  int? get tewsScore {
    if (!isTewsComplete) return null;
    int score =
        mobility! + rrScore! + hrScore! + sbpScore! + tempScore! + avpuScore!;
    if (isTrauma) score += 1;
    return score;
  }

  String get triageColorCategory {
    if (hasRedDiscriminator || (tewsScore != null && tewsScore! >= 7)) {
      return 'RED (Immediate Priority)';
    }
    if (hasOrangeDiscriminator || (tewsScore != null && tewsScore! >= 5)) {
      return 'ORANGE (Very Urgent)';
    }
    if (tewsScore != null && tewsScore! >= 3) return 'YELLOW (Urgent)';
    return 'GREEN (Non-Urgent / Delayed)';
  }

  Color getTriageColor(ColorScheme cs, int? score) {
    if (hasRedDiscriminator || (score != null && score >= 7)) {
      return AppTheme.errorColor;
    }
    if (hasOrangeDiscriminator || (score != null && score >= 5)) {
      return AppTheme.warningColor;
    }
    if (score != null && score >= 3) return cs.tertiary;
    return AppTheme.successColor;
  }

  String get targetWaitingTime {
    if (hasRedDiscriminator || (tewsScore != null && tewsScore! >= 7)) {
      return 'IMMEDIATE (0 minutes) — Resuscitation Room';
    }
    if (hasOrangeDiscriminator || (tewsScore != null && tewsScore! >= 5)) {
      return 'Target: < 15 minutes — Procedure Room';
    }
    if (tewsScore != null && tewsScore! >= 3) {
      return 'Target: < 60 minutes — Waiting Area Monitoring';
    }
    return 'Target: < 240 minutes — Triage to Routine OPD';
  }

  void _reset() {
    setState(() {
      mobility = null;
      rrScore = null;
      hrScore = null;
      sbpScore = null;
      tempScore = null;
      avpuScore = null;
      isTrauma = false;
      hasRedDiscriminator = false;
      hasOrangeDiscriminator = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final score = tewsScore;
    final categoryText = triageColorCategory;
    final color = getTriageColor(cs, score);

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
                    onPressed: _reset,
                    tooltip: 'Reset triage assessment',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Emergency Triage',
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
                        padding: const EdgeInsets.fromLTRB(60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceMd,
                                vertical: AppTheme.spaceXs,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surgeryColor.withAlpha(30),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🔪 Surgery • Emergency & Triage',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'EHMI / SATS Ethiopian Triage & TEWS Score',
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
              ResponsiveSliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step 1: Emergency High-Risk Discriminators',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceXs),
                          Text(
                            'Select any primary clinical danger signs present:',
                            style: theme.textTheme.bodySmall,
                          ),
                          const Divider(height: AppTheme.spaceLg),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'RED Flag Sign Present (Immediate Life Threat)',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.errorColor),
                            ),
                            subtitle: const Text(
                              'Obstructed airway/stridor, severe respiratory failure, ongoing convulsion, unresponsive (P or U on AVPU), cardiac arrest, severe burn ≥ 20%, massive hemorrhage',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            value: hasRedDiscriminator,
                            activeThumbColor: AppTheme.errorColor,
                            onChanged: (v) => setState(() => hasRedDiscriminator = v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'ORANGE Flag Sign Present (High Urgency)',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.warningColor),
                            ),
                            subtitle: const Text(
                              'Severe acute pain (score ≥ 7/10), acute poison ingestion, eye trauma, moderate burns, uncontrolled bleeding, fever with neutropenia',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            value: hasOrangeDiscriminator,
                            activeThumbColor: AppTheme.warningColor,
                            onChanged: (v) => setState(() => hasOrangeDiscriminator = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceXl),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step 2: Triage Early Warning Score (TEWS)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: AppTheme.spaceLg),
                        const Text('1. Patient Mobility:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'Mobility',
                          selectedValue: mobility?.toString(),
                          options: [
                            CalculatorOption(label: 'Walking (0 points)', value: '0'),
                            CalculatorOption(label: 'With help (1 point)', value: '1'),
                            CalculatorOption(label: 'Stretcher / Immobile (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => mobility = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        const Text('2. Respiratory Rate (breaths/min):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'Respiratory Rate',
                          selectedValue: rrScore?.toString(),
                          options: [
                            CalculatorOption(label: '9–14 /min (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '15–20 /min (Mild elevation) (1 point)', value: '1'),
                            CalculatorOption(label: '21–29 /min OR ≤ 8 /min (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 30 /min (Severe tachypnea) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => rrScore = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        const Text('3. Heart Rate (beats/min):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'Heart Rate',
                          selectedValue: hrScore?.toString(),
                          options: [
                            CalculatorOption(label: '51–100 bpm (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '41–50 bpm OR 101–110 bpm (1 point)', value: '1'),
                            CalculatorOption(label: '≤ 40 bpm OR 111–129 bpm (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 130 bpm (Severe tachycardia) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => hrScore = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        const Text('4. Systolic Blood Pressure (mmHg):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'Systolic BP',
                          selectedValue: sbpScore?.toString(),
                          options: [
                            CalculatorOption(label: '101–199 mmHg (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '81–100 mmHg (1 point)', value: '1'),
                            CalculatorOption(label: '71–80 mmHg OR ≥ 200 mmHg (2 points)', value: '2'),
                            CalculatorOption(label: '≤ 70 mmHg (Severe hypotension / shock) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => sbpScore = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        const Text('5. Temperature (°C):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'Temperature',
                          selectedValue: tempScore?.toString(),
                          options: [
                            CalculatorOption(label: '35.0°C – 38.4°C (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '< 35.0°C (Hypothermia) OR ≥ 38.5°C (High fever) (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => tempScore = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        const Text('6. Neurological (AVPU):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: AppTheme.spaceXs),
                        CalculatorOptionButton(
                          placeholder: 'AVPU',
                          selectedValue: avpuScore?.toString(),
                          options: [
                            CalculatorOption(label: 'Alert (A) (0 points)', value: '0'),
                            CalculatorOption(label: 'Voice response (V) (1 point)', value: '1'),
                            CalculatorOption(label: 'Pain response (P) (2 points)', value: '2'),
                            CalculatorOption(label: 'Unresponsive (U) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => avpuScore = int.parse(v)),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Trauma Patient? (+1 point to TEWS)'),
                          value: isTrauma,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => isTrauma = v ?? false),
                        ),
                      ],
                    ),
                    if (hasAssessment) ...[
                      const SizedBox(height: AppTheme.spaceLg),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          color: color.withValues(alpha: 0.1),
                          border: Border.all(color: color.withValues(alpha: 0.35)),
                        ),
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppTheme.spaceSm),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.flash_on, color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: AppTheme.spaceMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        categoryText,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: color,
                                        ),
                                      ),
                                      Text(
                                        score != null ? 'TEWS Score: $score' : 'Discriminator Assessment',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spaceMd),
                            Container(
                              padding: const EdgeInsets.all(AppTheme.spaceSm),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule, size: 18),
                                  const SizedBox(width: AppTheme.spaceSm),
                                  Expanded(
                                    child: Text(
                                      targetWaitingTime,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: AppTheme.spaceXl),
                            const Text(
                              'Ethiopian Hospital Protocol:',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              hasRedDiscriminator || (score != null && score >= 7)
                                  ? '• Transfer immediately to Resuscitation Room.\n'
                                    '• Call emergency physician / senior medical officer immediately.\n'
                                    '• Establish airway, oxygen, 2 wide-bore IV lines, and monitor cardiac rhythm.\n'
                                    '• Continuous nursing observation.'
                                  : (hasOrangeDiscriminator || (score != null && score >= 5)
                                      ? '• Place patient in Major Treatment / Procedure area.\n'
                                      : '• Re-triage patient every 30–60 minutes in waiting area. If physiological parameters deteriorate, upgrade triage tier immediately.'),
                              style: const TextStyle(fontSize: 12.5, height: 1.4),
                            ),
                          ],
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
      ),
);
}
}
