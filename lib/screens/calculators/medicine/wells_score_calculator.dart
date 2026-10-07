import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class WellsScoreCalculator extends StatefulWidget {
  const WellsScoreCalculator({super.key});

  @override
  State<WellsScoreCalculator> createState() => _WellsScoreCalculatorState();
}

class _WellsScoreCalculatorState extends State<WellsScoreCalculator> {
  final Map<String, bool> checked = {
    'paralysis': false,
    'bedridden': false,
    'tenderness': false,
    'swellingLeg': false,
    'calfSwelling': false,
    'pittingEdema': false,
    'collateralVeins': false,
    'activeCancer': false,
    'alternativeDiagnosis': false,
  };

  int calculateScore() {
    int score = 0;

    if (checked['paralysis']!) score += 1;
    if (checked['bedridden']!) score += 1;
    if (checked['tenderness']!) score += 1;
    if (checked['swellingLeg']!) score += 1;
    if (checked['calfSwelling']!) score += 1;
    if (checked['pittingEdema']!) score += 1;
    if (checked['collateralVeins']!) score += 1;
    if (checked['activeCancer']!) score += 1;
    if (checked['alternativeDiagnosis']!) score -= 2;

    return score;
  }

  String getRiskLevel(int score) {
    if (score >= 3) return "High Probability (Three-Tier: ~75% DVT risk)";
    if (score >= 1) return "Moderate Probability (Three-Tier: ~17% DVT risk)";
    return "Low Probability (Three-Tier: ~3% DVT risk)";
  }

  String getTwoTierClassification(int score) {
    if (score >= 2) {
      return "DVT LIKELY (Score ≥ 2, ~28% prevalence)";
    } else {
      return "DVT UNLIKELY (Score < 2, ~6% prevalence)";
    }
  }

  Color getRiskColor(int score) {
    if (score >= 3) return AppTheme.errorColor;
    if (score >= 1) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  String getCheckboxLabel(String key) {
    const labels = {
      'paralysis': "Paralysis, paresis, or recent orthopedic casting of lower extremity (+1)",
      'bedridden': "Recently bedridden (> 3 days) or major surgery within past 12 weeks (+1)",
      'tenderness': "Localized tenderness along deep venous system distribution (+1)",
      'swellingLeg': "Entire leg swollen (+1)",
      'calfSwelling': "Calf swelling > 3 cm compared to asymptomatic leg (measured 10cm below tibial tuberosity) (+1)",
      'pittingEdema': "Pitting edema confined to the symptomatic leg (+1)",
      'collateralVeins': "Collateral superficial non-varicose veins (+1)",
      'activeCancer': "Active cancer (treatment ongoing, or within past 6 months, or palliative) (+1)",
      'alternativeDiagnosis': "Alternative diagnosis at least as likely as DVT (e.g. cellulitis, Baker cyst, muscle tear) (-2)",
    };

    return labels[key] ?? "";
  }

  void _reset() {
    setState(() {
      checked.updateAll((key, value) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.medicineColor;
    final score = calculateScore();
    final riskColor = getRiskColor(score);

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
                    onPressed: _reset,
                    tooltip: 'Reset form',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Wells Score for DVT',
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
                                '🩺 Internal Medicine • Vascular',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Deep Vein Thrombosis (DVT) Probability & Ethiopian STG Protocol',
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
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clinical Features Checklist',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          'Check all criteria that apply to the patient:',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: AppTheme.spaceXl),
                        ...checked.keys.map((key) {
                          final isNegative = key == 'alternativeDiagnosis';
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              getCheckboxLabel(key),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: checked[key]! ? FontWeight.w600 : FontWeight.normal,
                                color: isNegative && checked[key]!
                                    ? AppTheme.successColor
                                    : null,
                              ),
                            ),
                            value: checked[key],
                            activeColor: isNegative ? AppTheme.successColor : AppTheme.primaryColor,
                            onChanged: (bool? val) {
                              setState(() {
                                checked[key] = val ?? false;
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceLg),
                Card(
                  elevation: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                      gradient: LinearGradient(
                        colors: [
                          riskColor.withValues(alpha: 0.12),
                          riskColor.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.assessment, color: riskColor, size: 26),
                            const SizedBox(width: AppTheme.spaceMd),
                            Expanded(
                              child: Text(
                                'Wells DVT Score: $score',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: riskColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceMd),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
                          decoration: BoxDecoration(
                            color: riskColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          ),
                          child: Text(
                            getTwoTierClassification(score),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: riskColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceSm),
                        Text(
                          getRiskLevel(score),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        const Divider(height: AppTheme.spaceXl),
                        _buildDVTManagementCard(context, score),
                      ],
                    ),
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
    );
  }

  Widget _buildDVTManagementCard(BuildContext context, int currentScore) {
    final theme = Theme.of(context);
    final isLikely = currentScore >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.local_pharmacy_outlined, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              'Ethiopian STG Diagnostic & Treatment Protocol',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isLikely
                    ? 'Recommended Diagnostic Step: Immediate Compression Ultrasonography (CUS)'
                    : 'Recommended Diagnostic Step: High-Sensitivity D-dimer (or Ultrasound if D-dimer unavailable)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Text(
                isLikely
                    ? '• Perform proximal venous compression ultrasound of symptomatic leg.\n• If ultrasound cannot be performed within 4 hours, initiate empiric therapeutic anticoagulation unless major bleeding contraindications exist.'
                    : '• If D-dimer is negative (< 500 ng/mL): DVT is safely ruled out; anticoagulation is NOT needed.\n• If D-dimer is positive or unavailable (common in Primary Hospitals): Proceed to venous ultrasound.',
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
              const Divider(height: AppTheme.spaceLg),
              const Text(
                'Anticoagulation Regimens (Ethiopian STG 4th Ed):',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.accentTeal),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              const Text(
                '1. Low Molecular Weight Heparin (LMWH - 1st Line):',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
              const Text(
                '• Enoxaparin: 1 mg/kg SC q12h OR 1.5 mg/kg SC once daily (preferred in pregnancy and malignancy).',
                style: TextStyle(fontSize: 12, height: 1.3),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              const Text(
                '2. Direct Oral Anticoagulant (DOAC - 1st Line):',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
              const Text(
                '• Rivaroxaban: 15 mg PO BID with food for 21 days, followed by 20 mg PO once daily.',
                style: TextStyle(fontSize: 12, height: 1.3),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              const Text(
                '3. Warfarin with Heparin Bridge:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
              const Text(
                '• Warfarin 5 mg PO daily started day 1, overlap with LMWH or UFH for minimum 5 days AND until INR is 2.0–3.0 for 2 consecutive days.',
                style: TextStyle(fontSize: 12, height: 1.3),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              const Text(
                '4. Unfractionated Heparin (if CrCl < 30 mL/min):',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
              ),
              const Text(
                '• 80 units/kg IV bolus, then 18 units/kg/hr infusion, titrated to aPTT 1.5–2.5x control.',
                style: TextStyle(fontSize: 12, height: 1.3),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              const Text(
                'Treatment Duration: Provoked (e.g. trauma, surgery) = 3 months. Unprovoked or recurrent = minimum 6 months to indefinite.',
                style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: AppTheme.greyDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
