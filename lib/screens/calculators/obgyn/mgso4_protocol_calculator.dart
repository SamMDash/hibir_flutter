import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class MgSO4ProtocolCalculator extends StatefulWidget {
  const MgSO4ProtocolCalculator({super.key});

  @override
  State<MgSO4ProtocolCalculator> createState() =>
      _MgSO4ProtocolCalculatorState();
}

class _MgSO4ProtocolCalculatorState extends State<MgSO4ProtocolCalculator> {
  // Regimen selection: 0 = Pritchard (Standard in Ethiopia), 1 = Zuspan (IV Infusion)
  int selectedRegimen = 0;

  // Toxicity safety checklist
  bool reflexPresent = true;
  bool respiratoryRateOk = true;
  bool urineOutputOk = true;

  bool get isSafeToAdminister =>
      reflexPresent && respiratoryRateOk && urineOutputOk;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GlassScaffold(
      backgroundColor: cs.surface,
      appBar: GlassAppBar(
        title: const Text('MgSO₄ Protocol (Eclampsia)'),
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
                  // ── Hero Header & Regimen Selection ─────────────────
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
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFDC2626,
                                  ).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusLg,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.medical_services_rounded,
                                  color: Color(0xFFDC2626),
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          'MgSO₄ Protocol',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: -0.2,
                                                decoration: TextDecoration.none,
                                              ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFFDC2626,
                                            ).withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusSm,
                                            ),
                                          ),
                                          child: const Text(
                                            'High Alert',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFDC2626),
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Severe Pre-eclampsia & Eclampsia Seizure Prophylaxis',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: cs.onSurfaceVariant,
                                            decoration: TextDecoration.none,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          Text(
                            'Select Regimen Protocol',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                              letterSpacing: 0.3,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceSm),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<int>(
                              segments: const [
                                ButtonSegment<int>(
                                  value: 0,
                                  label: Text(
                                    'Pritchard (IM/IV - STG)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: Icon(Icons.vaccines, size: 16),
                                ),
                                ButtonSegment<int>(
                                  value: 1,
                                  label: Text(
                                    'Zuspan (IV Infusion)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  icon: Icon(Icons.water_drop, size: 16),
                                ),
                              ],
                              selected: {selectedRegimen},
                              onSelectionChanged: (newVal) {
                                setState(() {
                                  selectedRegimen = newVal.first;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  // ── Pre-Administration Safety Checklist ─────────────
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
                          Row(
                            children: [
                              Icon(
                                isSafeToAdminister
                                    ? Icons.verified_user_rounded
                                    : Icons.warning_amber_rounded,
                                color: isSafeToAdminister
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                                size: 22,
                              ),
                              const SizedBox(width: AppTheme.spaceSm),
                              Expanded(
                                child: Text(
                                  'Pre-Administration Safety Checks',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Must confirm ALL 3 criteria BEFORE each loading or maintenance dose:',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              decoration: TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),

                          // Safety Status Banner
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMd),
                            decoration: BoxDecoration(
                              color: isSafeToAdminister
                                  ? AppTheme.successColor.withValues(alpha: 0.1)
                                  : AppTheme.errorColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              border: Border.all(
                                color: (isSafeToAdminister
                                        ? AppTheme.successColor
                                        : AppTheme.errorColor)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSafeToAdminister
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                  color: isSafeToAdminister
                                      ? AppTheme.successColor
                                      : AppTheme.errorColor,
                                  size: 24,
                                ),
                                const SizedBox(width: AppTheme.spaceMd),
                                Expanded(
                                  child: Text(
                                    isSafeToAdminister
                                        ? 'SAFE TO ADMINISTER DOSE: All clinical safety criteria met.'
                                        : 'DO NOT ADMINISTER MGSO4: One or more safety criteria failed! Hold dose, give high-flow oxygen, and prepare Calcium Gluconate.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                      color: isSafeToAdminister
                                          ? AppTheme.successColor
                                          : AppTheme.errorColor,
                                      height: 1.35,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppTheme.spaceMd),
                          const Divider(height: 1),
                          const SizedBox(height: AppTheme.spaceSm),

                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            title: const Text(
                              '1. Patellar (Knee-jerk) Reflex Present?',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              'Loss of deep tendon reflexes is the earliest sign of toxicity (8-10 mEq/L)',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            value: reflexPresent,
                            activeThumbColor: AppTheme.successColor,
                            onChanged: (val) =>
                                setState(() => reflexPresent = val),
                          ),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            title: const Text(
                              '2. Respiratory Rate ≥ 16 breaths/min?',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              'Rate < 16 indicates impending respiratory depression (10-12 mEq/L)',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            value: respiratoryRateOk,
                            activeThumbColor: AppTheme.successColor,
                            onChanged: (val) =>
                                setState(() => respiratoryRateOk = val),
                          ),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            title: const Text(
                              '3. Urine Output ≥ 30 mL/hr (or ≥ 100 mL/4hr)?',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              'MgSO₄ is renally excreted; oliguria leads to rapid toxic accumulation',
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            value: urineOutputOk,
                            activeThumbColor: AppTheme.successColor,
                            onChanged: (val) =>
                                setState(() => urineOutputOk = val),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  // ── Regimen Details Card ────────────────────────────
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
                      child: selectedRegimen == 0
                          ? _buildPritchardDetails(context, cs, isDark)
                          : _buildZuspanDetails(context, cs, isDark),
                    ),
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  // ── Antidote & Antihypertensive Protocols ───────────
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
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.errorColor.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSm,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.emergency_rounded,
                                  color: AppTheme.errorColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceSm),
                              Expanded(
                                child: Text(
                                  'Emergency Toxicity Antidote',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.errorColor,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceSm),
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMd),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              border: Border.all(
                                color: AppTheme.errorColor.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CALCIUM GLUCONATE 10% PROTOCOL',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: AppTheme.errorColor,
                                    letterSpacing: 0.5,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'If respiratory depression (RR < 12), loss of reflexes with muscle weakness, or cardiac arrhythmia occur:\n'
                                  '1. STOP Magnesium Sulfate immediately.\n'
                                  '2. Administer Calcium Gluconate 10%: 1 g (10 mL of 10% solution) IV push slowly over 5–10 minutes.\n'
                                  '3. Administer high-flow Oxygen via face mask (10 L/min).\n'
                                  '4. Assist ventilation if patient is in respiratory arrest.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceXl),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentBlue.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSm,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: AppTheme.accentBlue,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spaceSm),
                              Expanded(
                                child: Text(
                                  'Severe BP Control (BP ≥ 160/110 mmHg)',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentBlue,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceSm),
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spaceMd),
                            decoration: BoxDecoration(
                              color: AppTheme.accentBlue.withValues(
                                alpha: 0.06,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              border: Border.all(
                                color: AppTheme.accentBlue.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'GOAL: Target BP 140–150 / 90–100 mmHg (avoid precipitous drop which compromises uteroplacental perfusion):',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: AppTheme.accentBlue,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  '• Hydralazine (1st line IV): 5 mg IV slowly over 3–5 min. Recheck BP after 20 min. If still ≥ 160/110, give 5–10 mg IV every 20–30 min (max cumulative dose 20 mg).\n'
                                  '• Labetalol: 20 mg IV over 2 min. If still severe after 10 min, give 40 mg, then 80 mg every 10 min (max 220 mg).\n'
                                  '• Nifedipine (1st line Oral): 10–20 mg PO tablet swallowed (do NOT bite, puncture, or give sublingually). Repeat in 30 min if needed.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPritchardDetails(
    BuildContext context,
    ColorScheme cs,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pritchard Regimen',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.obgynColor,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.obgynColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'Ethiopian STG Standard',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.obgynColor,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Preferred across health centers and general hospitals due to proven safety margin without electrical infusion pumps.',
          style: TextStyle(
            fontSize: 12,
            color: cs.onSurfaceVariant,
            decoration: TextDecoration.none,
          ),
        ),
        const Divider(height: AppTheme.spaceLg),
        const Text(
          'A. Loading Dose (Total 14 g MgSO₄):',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. IV Component (4 g):',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppTheme.obgynColor,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '• Draw 8 mL of 50% MgSO₄ solution (4 g).\n'
                '• Dilute with 12 mL sterile water or normal saline to make 20 mL of 20% solution.\n'
                '• Administer IV slowly over 10–15 minutes (never push rapid bolus!).',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '2. IM Component (10 g):',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppTheme.obgynColor,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '• Administer 5 g (10 mL of 50% solution) deep IM into upper outer quadrant of LEFT buttock.\n'
                '• Administer 5 g (10 mL of 50% solution) deep IM into upper outer quadrant of RIGHT buttock.\n'
                '• Add 1 mL of 2% Lidocaine in the same syringe to minimize severe injection pain.',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),
        const Text(
          'B. Maintenance Dose (Every 4 Hours):',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
            ),
          ),
          child: const Text(
            '• Administer 5 g (10 mL of 50% solution) deep IM into alternating buttocks every 4 hours.\n'
            '• Add 1 mL of 2% Lidocaine with each injection.\n'
            '• Continue for 24 hours after delivery OR 24 hours after the last convulsion (whichever is later).',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildZuspanDetails(
    BuildContext context,
    ColorScheme cs,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Zuspan Regimen',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppTheme.accentBlue,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'Continuous IV Infusion',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentBlue,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Used in tertiary and specialized referral centers with dedicated infusion pumps or precision micro-drip chambers.',
          style: TextStyle(
            fontSize: 12,
            color: cs.onSurfaceVariant,
            decoration: TextDecoration.none,
          ),
        ),
        const Divider(height: AppTheme.spaceLg),
        const Text(
          'A. Loading Dose (4 g IV):',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
            ),
          ),
          child: const Text(
            '• 4 g (8 mL of 50% solution) diluted in 100 mL Normal Saline or Ringer\'s Lactate.\n'
            '• Infuse IV piggyback over 15–20 minutes.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              decoration: TextDecoration.none,
            ),
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),
        const Text(
          'B. Maintenance Infusion (1–2 g/hour):',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            decoration: TextDecoration.none,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHigh : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
            ),
          ),
          child: const Text(
            '• Mix 10 g MgSO₄ (20 mL of 50% solution) into 500 mL Normal Saline or Ringer\'s Lactate (concentration = 20 mg/mL).\n'
            '• Infusion rate: 1 g/hr = 50 mL/hr (or 2 g/hr = 100 mL/hr if convulsions recur).\n'
            '• Continue for 24 hours postpartum or 24 hours after the last convulsion.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }
}
