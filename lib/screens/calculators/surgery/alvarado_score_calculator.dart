import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class AlvaradoScoreCalculator extends StatefulWidget {
  const AlvaradoScoreCalculator({super.key});

  @override
  State<AlvaradoScoreCalculator> createState() => _AlvaradoScoreCalculatorState();
}

class _AlvaradoScoreCalculatorState extends State<AlvaradoScoreCalculator> {
  bool migration = false;
  bool anorexia = false;
  bool nauseaVomiting = false;

  bool rlqTenderness = false;
  bool reboundTenderness = false;
  bool elevatedTemp = false;

  bool leukocytosis = false;
  bool shiftToLeft = false;

  int calculateTotal() {
    int total = 0;
    if (migration) total += 1;
    if (anorexia) total += 1;
    if (nauseaVomiting) total += 1;
    if (rlqTenderness) total += 2;
    if (reboundTenderness) total += 1;
    if (elevatedTemp) total += 1;
    if (leukocytosis) total += 2;
    if (shiftToLeft) total += 1;
    return total;
  }

  String getRiskLevel(int score) {
    if (score >= 7) return 'High Probability of Acute Appendicitis (Score 7–10)';
    if (score >= 5) return 'Intermediate Probability / Compatible (Score 5–6)';
    return 'Low Probability of Appendicitis (Score 1–4)';
  }

  Color getScoreColor(int score) {
    if (score >= 7) return AppTheme.errorColor;
    if (score >= 5) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  void _reset() {
    setState(() {
      migration = false;
      anorexia = false;
      nauseaVomiting = false;
      rlqTenderness = false;
      reboundTenderness = false;
      elevatedTemp = false;
      leukocytosis = false;
      shiftToLeft = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final total = calculateTotal();
    final color = getScoreColor(total);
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
                    onPressed: _reset,
                    tooltip: 'Reset checklist',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Alvarado Score',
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
                                '🔪 Surgery • Acute Abdomen',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'MANTRELS Acute Appendicitis Decision Aid',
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Symptoms',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: AppTheme.spaceLg),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Migration of pain to Right Lower Quadrant (RLQ) (+1)'),
                            value: migration,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => migration = v ?? false),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Anorexia or acetone in urine (+1)'),
                            value: anorexia,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => anorexia = v ?? false),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Nausea or Vomiting (+1)'),
                            value: nauseaVomiting,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => nauseaVomiting = v ?? false),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Text(
                            'Physical Signs',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: AppTheme.spaceLg),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Tenderness in Right Lower Quadrant (RLQ) (+2)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            value: rlqTenderness,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => rlqTenderness = v ?? false),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Rebound tenderness in RLQ (+1)'),
                            value: reboundTenderness,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => reboundTenderness = v ?? false),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Elevated temperature (≥ 37.3°C / 99.1°F) (+1)'),
                            value: elevatedTemp,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => elevatedTemp = v ?? false),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Text(
                            'Laboratory Findings',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: AppTheme.spaceLg),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Leukocytosis (WBC > 10,000 /µL) (+2)',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            value: leukocytosis,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => leukocytosis = v ?? false),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Shift of neutrophils to left (> 75%) (+1)'),
                            value: shiftToLeft,
                            activeColor: AppTheme.surgeryColor,
                            onChanged: (v) => setState(() => shiftToLeft = v ?? false),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          color: color.withValues(alpha: 0.1),
                          border: Border.all(
                            color: color.withValues(alpha: 0.3),
                          ),
                        ),
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppTheme.spaceMd,
                              runSpacing: AppTheme.spaceSm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Icon(Icons.assessment, color: color, size: 26),
                                const SizedBox(width: AppTheme.spaceMd),
                                Text(
                                  'Alvarado Score: $total / 10',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppTheme.spaceSm),
                            Text(
                              getRiskLevel(total),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                            const Divider(height: AppTheme.spaceXl),
                            _buildSurgicalGuidance(context, total),
                          ],
                        ),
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
);
}

  Widget _buildSurgicalGuidance(BuildContext context, int score) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    String recommendation;
    if (score >= 7) {
      recommendation =
          '• High probability of acute appendicitis (~75–95%).\n'
          '• Immediate Surgical Consultation (Surgeon or IESO).\n'
          '• Keep NPO (nil per os) and initiate IV hydration (Ringer\'s Lactate or Normal Saline).\n'
          '• Pre-operative IV Antibiotic Prophylaxis (Ethiopian STG): Ceftriaxone 1–2 g IV + Metronidazole 500 mg IV (or Ampicillin + Gentamicin + Metronidazole).\n'
          '• Proceed with emergency appendectomy.';
    } else if (score >= 5) {
      recommendation =
          '• Intermediate / Equivocal probability (~30–50%).\n'
          '• Hospital admission for active observation and serial physical examinations every 4–6 hours.\n'
          '• Abdominal ultrasound (graded compression) to visualize non-compressible blind-ended tubular structure > 6 mm diameter.\n'
          '• Avoid analgesics that mask peritoneal signs until surgical assessment is complete.';
    } else {
      recommendation =
          '• Low probability of acute appendicitis (< 5%).\n'
          '• Appendicitis is unlikely. Look for alternative causes (mesenteric lymphadenitis, UTI, PID, gastroenteritis).\n'
          '• Can be safely discharged with clear warning signs to return if pain worsens, shifts to RLQ, or vomiting occurs.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppTheme.spaceSm,
          runSpacing: AppTheme.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(Icons.medical_services, size: 18, color: cs.primary),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              'Ethiopian STG Surgical Recommendations:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: cs.primary),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Text(
            recommendation,
            style: const TextStyle(fontSize: 12.5, height: 1.45),
          ),
        ),
      ],
    );
  }
}
