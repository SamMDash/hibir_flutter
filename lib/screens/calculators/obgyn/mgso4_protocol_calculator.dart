import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class MgSO4ProtocolCalculator extends StatefulWidget {
  const MgSO4ProtocolCalculator({super.key});

  @override
  State<MgSO4ProtocolCalculator> createState() => _MgSO4ProtocolCalculatorState();
}

class _MgSO4ProtocolCalculatorState extends State<MgSO4ProtocolCalculator> {
  // Regimen selection: 0 = Pritchard (Standard in Ethiopia), 1 = Zuspan (IV Infusion)
  int selectedRegimen = 0;

  // Toxicity safety checklist
  bool reflexPresent = true;
  bool respiratoryRateOk = true;
  bool urineOutputOk = true;

  bool get isSafeToAdminister => reflexPresent && respiratoryRateOk && urineOutputOk;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GlassScaffold(
      backgroundColor: cs.surface,
      appBar: GlassAppBar(
        title: const Text('MgSO₄ Protocol (Eclampsia)'),
        adaptiveBrightness: true,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_outlined, color: AppTheme.obgynColor, size: 28),
                        const SizedBox(width: AppTheme.spaceMd),
                        Expanded(
                          child: Text(
                            'Severe Pre-eclampsia & Eclampsia MgSO₄ Protocols',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.obgynColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceLg),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment<int>(
                          value: 0,
                          label: Text('Pritchard (IM/IV - STG Standard)'),
                          icon: Icon(Icons.vaccines, size: 16),
                        ),
                        ButtonSegment<int>(
                          value: 1,
                          label: Text('Zuspan (IV Infusion)'),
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
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, 0, AppTheme.spaceLg, AppTheme.spaceLg),
            child: Column(
              children: [
                // Safety Checklist
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isSafeToAdminister ? Icons.check_circle : Icons.warning_amber,
                              color: isSafeToAdminister ? AppTheme.successColor : AppTheme.errorColor,
                              size: 22,
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            Text(
                              'Pre-Administration Safety Checks',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          'Required BEFORE each maintenance dose is administered:',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: AppTheme.spaceLg),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('1. Patellar (Knee-jerk) Reflex Present?'),
                          subtitle: const Text('Absent reflex is the first sign of toxicity'),
                          value: reflexPresent,
                          activeThumbColor: AppTheme.successColor,
                          onChanged: (val) => setState(() => reflexPresent = val),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('2. Respiratory Rate ≥ 16 breaths/min?'),
                          subtitle: const Text('Rate < 16 indicates respiratory depression'),
                          value: respiratoryRateOk,
                          activeThumbColor: AppTheme.successColor,
                          onChanged: (val) => setState(() => respiratoryRateOk = val),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('3. Urine Output ≥ 30 mL/hr (or ≥ 100 mL/4hr)?'),
                          subtitle: const Text('MgSO4 is exclusively renally excreted'),
                          value: urineOutputOk,
                          activeThumbColor: AppTheme.successColor,
                          onChanged: (val) => setState(() => urineOutputOk = val),
                        ),
                        const SizedBox(height: AppTheme.spaceMd),
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spaceMd),
                          decoration: BoxDecoration(
                            color: isSafeToAdminister
                                ? AppTheme.successColor.withValues(alpha: 0.12)
                                : AppTheme.errorColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(
                              color: isSafeToAdminister ? AppTheme.successColor : AppTheme.errorColor,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSafeToAdminister ? Icons.check_circle_outline : Icons.cancel_outlined,
                                color: isSafeToAdminister ? AppTheme.successColor : AppTheme.errorColor,
                              ),
                              const SizedBox(width: AppTheme.spaceMd),
                              Expanded(
                                child: Text(
                                  isSafeToAdminister
                                      ? 'SAFE TO ADMINISTER DOSE: All clinical safety thresholds met.'
                                      : 'DO NOT ADMINISTER MGSO4: One or more safety criteria failed! Hold dose, give oxygen, and prepare Calcium Gluconate.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: isSafeToAdminister ? AppTheme.successColor : AppTheme.errorColor,
                                  ),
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
                // Regimen Details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: selectedRegimen == 0
                        ? _buildPritchardDetails(context)
                        : _buildZuspanDetails(context),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceLg),
                // Antidote and Antihypertensive Protocols
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.emergency, color: AppTheme.errorColor, size: 22),
                            const SizedBox(width: AppTheme.spaceSm),
                            Text(
                              'Emergency Toxicity Antidote (Calcium Gluconate)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.errorColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceSm),
                        const Text(
                          'If respiratory depression (RR < 12), loss of reflexes with weakness, or cardiac arrhythmia occur:\n'
                          '1. STOP Magnesium Sulfate immediately.\n'
                          '2. Administer Calcium Gluconate 10%: 1 g (10 mL of 10% solution) IV push slowly over 5–10 minutes.\n'
                          '3. Administer high-flow Oxygen via face mask (10 L/min).\n'
                          '4. Assist ventilation if patient is in respiratory failure.',
                          style: TextStyle(fontSize: 12.5, height: 1.45),
                        ),
                        const Divider(height: AppTheme.spaceXl),
                        Row(
                          children: [
                            const Icon(Icons.favorite, color: AppTheme.accentBlue, size: 20),
                            const SizedBox(width: AppTheme.spaceSm),
                            Text(
                              'Severe BP Control (BP ≥ 160/110 mmHg)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.accentBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceSm),
                        const Text(
                          'Goal: Reduce BP to 140–150 / 90–100 mmHg (avoid precipitous drop which compromises placental perfusion):\n'
                          '• Hydralazine (1st line IV): 5 mg IV slowly over 3–5 min. Recheck BP after 20 min. If still ≥ 160/110, give 5–10 mg IV every 20–30 min (max cumulative dose 20 mg).\n'
                          '• Labetalol: 20 mg IV over 2 min. If still severe after 10 min, give 40 mg, then 80 mg every 10 min (max 220 mg).\n'
                          '• Nifedipine (1st line Oral): 10–20 mg PO tablet swallowed (do NOT puncture/give sublingual). Repeat in 30 min if needed.',
                          style: TextStyle(fontSize: 12.5, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPritchardDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pritchard Regimen (Ethiopian Standard of Care)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.obgynColor),
        ),
        const SizedBox(height: AppTheme.spaceXs),
        const Text(
          'Preferred in Ethiopian health centers and hospitals due to safety without infusion pumps.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const Divider(height: AppTheme.spaceLg),
        const Text(
          'A. Loading Dose (Total 14 g MgSO₄):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        const Text(
          '1. IV Component (4 g):\n'
          '   • Take 8 mL of 50% MgSO4 solution (4 g).\n'
          '   • Dilute with 12 mL of sterile water or normal saline to create 20 mL of 20% solution.\n'
          '   • Administer IV slowly over 10–15 minutes (never push rapid bolus!).\n\n'
          '2. IM Component (10 g):\n'
          '   • Administer 5 g (10 mL of 50% solution) deep IM into upper outer quadrant of LEFT buttock.\n'
          '   • Administer 5 g (10 mL of 50% solution) deep IM into upper outer quadrant of RIGHT buttock.\n'
          '   • Add 1 mL of 2% Lidocaine in the same syringe to minimize injection pain.',
          style: TextStyle(fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: AppTheme.spaceLg),
        const Text(
          'B. Maintenance Dose (Every 4 Hours):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        const Text(
          '• Administer 5 g (10 mL of 50% solution) deep IM into alternating buttocks every 4 hours.\n'
          '• Mix with 1 mL of 2% Lidocaine.\n'
          '• Continue for 24 hours after delivery OR 24 hours after the last seizure (whichever is later).',
          style: TextStyle(fontSize: 12.5, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildZuspanDetails(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Zuspan Regimen (Continuous IV Infusion)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.accentBlue),
        ),
        SizedBox(height: AppTheme.spaceXs),
        Text(
          'Used in tertiary/specialized centers with infusion pumps or micro-drip chambers.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        Divider(height: AppTheme.spaceLg),
        Text(
          'A. Loading Dose (4 g IV):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        SizedBox(height: AppTheme.spaceSm),
        Text(
          '• 4 g (8 mL of 50% solution) diluted in 100 mL Normal Saline or Ringer\'s Lactate.\n'
          '• Infuse IV piggyback over 15–20 minutes.',
          style: TextStyle(fontSize: 12.5, height: 1.4),
        ),
        SizedBox(height: AppTheme.spaceLg),
        Text(
          'B. Maintenance Infusion (1–2 g/hour):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        SizedBox(height: AppTheme.spaceSm),
        Text(
          '• Mix 10 g of MgSO4 (20 mL of 50% solution) into 500 mL Normal Saline or Ringer\'s Lactate (concentration = 20 mg/mL).\n'
          '• Infusion rate: 1 g/hr = 50 mL/hr (or 2 g/hr = 100 mL/hr if seizures recur).\n'
          '• Continue for 24 hours postpartum or 24 hours after last convulsion.',
          style: TextStyle(fontSize: 12.5, height: 1.4),
        ),
      ],
    );
  }
}
