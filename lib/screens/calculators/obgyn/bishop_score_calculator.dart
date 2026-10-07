import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class BishopScoreCalculator extends StatefulWidget {
  const BishopScoreCalculator({super.key});

  @override
  State<BishopScoreCalculator> createState() => _BishopScoreCalculatorState();
}

class _BishopScoreCalculatorState extends State<BishopScoreCalculator> {
  // 5 components of the modified Bishop Score
  int dilatation = 0;
  int effacement = 0;
  int station = 0;
  int consistency = 0;
  int position = 0;

  int calculateTotal() {
    return dilatation + effacement + station + consistency + position;
  }

  String getInterpretation(int score) {
    if (score >= 8) {
      return 'Favorable Cervix (High probability of successful vaginal delivery with induction)';
    } else if (score >= 6) {
      return 'Moderately Favorable Cervix (Ripening may be considered, monitor response closely)';
    } else {
      return 'Unfavorable Cervix (Cervical ripening indicated before oxytocin induction)';
    }
  }

  Color getScoreColor(int score) {
    if (score >= 8) return AppTheme.successColor;
    if (score >= 6) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  void _reset() {
    setState(() {
      dilatation = 0;
      effacement = 0;
      station = 0;
      consistency = 0;
      position = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final totalScore = calculateTotal();
    final scoreColor = getScoreColor(totalScore);

    return GlassScaffold(
      backgroundColor: cs.surface,
      appBar: GlassAppBar(
        title: const Text('Bishop Score (Induction)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _reset,
            tooltip: 'Reset to 0',
          ),
        ],
      ),
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceMd,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                children: [
                  // ── Hero Header ──────────────────────────────────────
                  Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    color: isDark ? cs.surfaceContainer : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      side: BorderSide(
                        color: cs.outlineVariant.withValues(
                          alpha: isDark ? 0.3 : 0.6,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppTheme.obgynColor.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusLg,
                              ),
                            ),
                            child: const Icon(
                              Icons.assignment_rounded,
                              color: AppTheme.obgynColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Bishop Score',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.2,
                                              decoration: TextDecoration.none,
                                            ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF0284C7,
                                        ).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusSm,
                                        ),
                                      ),
                                      child: const Text(
                                        'ACOG / WHO',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0284C7),
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Cervical Ripening & Induction Readiness',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  // ── Assessment Parameters Card ────────────────────────
                  Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    color: isDark ? cs.surfaceContainer : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      side: BorderSide(
                        color: cs.outlineVariant.withValues(
                          alpha: isDark ? 0.3 : 0.6,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cervical Assessment Parameters',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const Divider(height: AppTheme.spaceXl),
                          _buildSectionHeader('1. Cervical Dilatation'),
                          CalculatorOptionButton(
                            placeholder: 'Dilatation',
                            selectedValue: dilatation.toString(),
                            options: [
                              CalculatorOption(
                                label: 'Closed (0 points)',
                                value: '0',
                              ),
                              CalculatorOption(
                                label: '1–2 cm (1 point)',
                                value: '1',
                              ),
                              CalculatorOption(
                                label: '3–4 cm (2 points)',
                                value: '2',
                              ),
                              CalculatorOption(
                                label: '≥ 5 cm (3 points)',
                                value: '3',
                              ),
                            ],
                            onSelected: (v) =>
                                setState(() => dilatation = int.parse(v)),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildSectionHeader(
                            '2. Cervical Effacement (Length)',
                          ),
                          CalculatorOptionButton(
                            placeholder: 'Effacement',
                            selectedValue: effacement.toString(),
                            options: [
                              CalculatorOption(
                                label: '0–30% / length > 3 cm (0 points)',
                                value: '0',
                              ),
                              CalculatorOption(
                                label: '40–50% / length 2–3 cm (1 point)',
                                value: '1',
                              ),
                              CalculatorOption(
                                label: '60–70% / length 1–2 cm (2 points)',
                                value: '2',
                              ),
                              CalculatorOption(
                                label: '≥ 80% / length < 1 cm (3 points)',
                                value: '3',
                              ),
                            ],
                            onSelected: (v) =>
                                setState(() => effacement = int.parse(v)),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildSectionHeader(
                            '3. Fetal Station (Relative to Ischial Spines)',
                          ),
                          CalculatorOptionButton(
                            placeholder: 'Station',
                            selectedValue: station.toString(),
                            options: [
                              CalculatorOption(
                                label: '-3 (0 points)',
                                value: '0',
                              ),
                              CalculatorOption(
                                label: '-2 (1 point)',
                                value: '1',
                              ),
                              CalculatorOption(
                                label:
                                    '-1 or 0 (engaged) (2 points)',
                                value: '2',
                              ),
                              CalculatorOption(
                                label: '+1, +2 or below (3 points)',
                                value: '3',
                              ),
                            ],
                            onSelected: (v) =>
                                setState(() => station = int.parse(v)),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildSectionHeader('4. Cervical Consistency'),
                          CalculatorOptionButton(
                            placeholder: 'Consistency',
                            selectedValue: consistency.toString(),
                            options: [
                              CalculatorOption(
                                label:
                                    'Firm (like tip of nose) (0 points)',
                                value: '0',
                              ),
                              CalculatorOption(
                                label: 'Medium (like chin) (1 point)',
                                value: '1',
                              ),
                              CalculatorOption(
                                label: 'Soft (like lips) (2 points)',
                                value: '2',
                              ),
                            ],
                            onSelected: (v) =>
                                setState(() => consistency = int.parse(v)),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildSectionHeader('5. Cervical Position'),
                          CalculatorOptionButton(
                            placeholder: 'Position',
                            selectedValue: position.toString(),
                            options: [
                              CalculatorOption(
                                label: 'Posterior (0 points)',
                                value: '0',
                              ),
                              CalculatorOption(
                                label: 'Mid-position (1 point)',
                                value: '1',
                              ),
                              CalculatorOption(
                                label: 'Anterior (2 points)',
                                value: '2',
                              ),
                            ],
                            onSelected: (v) =>
                                setState(() => position = int.parse(v)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  // ── Result & Recommendation Card ────────────────────
                  Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    color: isDark ? cs.surfaceContainer : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                      side: BorderSide(
                        color: cs.outlineVariant.withValues(
                          alpha: isDark ? 0.3 : 0.6,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMd),
                            decoration: BoxDecoration(
                              color: scoreColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              border: Border.all(
                                color: scoreColor.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.assignment_turned_in_rounded,
                                  color: scoreColor,
                                  size: 28,
                                ),
                                const SizedBox(width: AppTheme.spaceMd),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bishop Score: $totalScore / 13',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: scoreColor,
                                              decoration: TextDecoration.none,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        getInterpretation(totalScore),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: scoreColor,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildInductionRecommendation(
                            context,
                            totalScore,
                            cs,
                            isDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }

  Widget _buildInductionRecommendation(
    BuildContext context,
    int score,
    ColorScheme cs,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final isFavorable = score >= 8;
    final isIntermediate = score >= 6 && score <= 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.medical_information_rounded,
              size: 20,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: AppTheme.spaceSm),
            Expanded(
              child: Text(
                'Ethiopian STG Clinical Action Guide',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: theme.colorScheme.primary,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isFavorable) ...[
                const Text(
                  'Favorable Cervix (Score ≥ 8):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                    fontSize: 13.5,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                const Text(
                  '• Cervical ripening is NOT required.\n'
                  '• Proceed directly with Oxytocin infusion protocol or Amniotomy (artificial rupture of membranes).\n'
                  '• Oxytocin regimen: 5 IU in 500 mL Normal Saline or Ringer\'s Lactate (10 mU/mL). Start at 1–2 mU/min (2–4 drops/min); double rate every 30 minutes until 3–4 contractions per 10 minutes lasting 40–50 seconds.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    decoration: TextDecoration.none,
                  ),
                ),
              ] else if (isIntermediate) ...[
                const Text(
                  'Moderately Favorable Cervix (Score 6–7):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warningColor,
                    fontSize: 13.5,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                const Text(
                  '• Re-evaluate parity (multiparous women may succeed directly with oxytocin; nulliparous may benefit from ripening).\n'
                  '• If proceeding with induction, monitor progress closely with partograph once active labor is reached.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    decoration: TextDecoration.none,
                  ),
                ),
              ] else ...[
                const Text(
                  'Unfavorable Cervix (Score ≤ 5) — Ripening Required:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.errorColor,
                    fontSize: 13.5,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                const Text(
                  '• Cervical ripening is mandatory prior to oxytocin to prevent induction failure and uterine rupture.\n'
                  '• Option 1 (Pharmacological): Misoprostol 25 mcg (one-quarter of 100 mcg tablet) vaginally every 4–6 hours (max 4 doses), OR oral misoprostol 25 mcg solution q2h. Contraindicated in previous cesarean section!\n'
                  '• Option 2 (Mechanical): Foley catheter (size 16–18 Fr) balloon inflated with 30–50 mL sterile water beyond internal os, taped under gentle traction to inner thigh (preferred if previous uterine scar).\n'
                  '• Note: Wait at least 4 hours after last misoprostol dose before starting oxytocin infusion!',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
