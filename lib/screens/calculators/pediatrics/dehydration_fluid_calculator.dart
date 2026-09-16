import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class DehydrationFluidCalculator extends StatefulWidget {
  const DehydrationFluidCalculator({super.key});

  @override
  State<DehydrationFluidCalculator> createState() => _DehydrationFluidCalculatorState();
}

class _DehydrationFluidCalculatorState extends State<DehydrationFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();

  int ageGroup = 1; // 0: < 12 months, 1: >= 12 months to 5 years
  int mentalStatus = 0; // 0: Well/alert, 1: Restless/irritable, 2: Lethargic/floppy/unconscious
  int eyes = 0; // 0: Normal, 1: Sunken
  int thirst = 0; // 0: Normal/not thirsty, 1: Thirsty/drinks eagerly, 2: Unable to drink/poorly
  int skinPinch = 0; // 0: Normal (immediate), 1: Slow (< 2 sec), 2: Very slow (> 2 sec)

  double? get weight => double.tryParse(_weightController.text.trim());

  int get classification {
    // 2: Severe Dehydration (Plan C)
    if (mentalStatus == 2 || thirst == 2 || skinPinch == 2) {
      int countSevere = 0;
      if (mentalStatus == 2) countSevere++;
      if (eyes == 1) countSevere++;
      if (thirst == 2) countSevere++;
      if (skinPinch == 2) countSevere++;
      if (countSevere >= 2) return 2;
    }

    // 1: Some Dehydration (Plan B)
    int countSome = 0;
    if (mentalStatus >= 1) countSome++;
    if (eyes == 1) countSome++;
    if (thirst >= 1) countSome++;
    if (skinPinch >= 1) countSome++;
    if (countSome >= 2) return 1;

    // 0: No Dehydration (Plan A)
    return 0;
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentWeight = weight;
    final plan = classification; // 0: A, 1: B, 2: C

    Color planColor;
    String planTitle;
    if (plan == 2) {
      planColor = AppTheme.errorColor;
      planTitle = 'SEVERE DEHYDRATION (PLAN C - EMERGENCY IV FLUIDS)';
    } else if (plan == 1) {
      planColor = AppTheme.warningColor;
      planTitle = 'SOME DEHYDRATION (PLAN B - ORAL REHYDRATION ORS)';
    } else {
      planColor = AppTheme.successColor;
      planTitle = 'NO DEHYDRATION (PLAN A - HOME MANAGEMENT & ZINC)';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dehydration & Fluid Planner'),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.pediatricsColor.withValues(alpha: 0.1),
                  AppTheme.accentBlue.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.accentBlue, AppTheme.accentTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.water_drop_outlined, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'WHO / IMNCI Diarrhea Dehydration Assessment & Fluid Planner',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Nyala',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step 1: Patient Characteristics',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _weightController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Weight (kg) *',
                                  hintText: 'e.g., 9.0',
                                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text('Age Group:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('< 12 Months (Infant)')),
                            ButtonSegment(value: 1, label: Text('≥ 12 Months to 5 Years')),
                          ],
                          selected: {ageGroup},
                          onSelectionChanged: (s) => setState(() => ageGroup = s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step 2: Clinical Signs of Dehydration',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 20),
                        const Text('1. General Condition & Sensorium:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Alert')),
                            ButtonSegment(value: 1, label: Text('Restless / Irritable')),
                            ButtonSegment(value: 2, label: Text('Lethargic / Floppy')),
                          ],
                          selected: {mentalStatus},
                          onSelectionChanged: (s) => setState(() => mentalStatus = s.first),
                        ),
                        const SizedBox(height: 14),
                        const Text('2. Eyes:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Normal')),
                            ButtonSegment(value: 1, label: Text('Sunken Eyes')),
                          ],
                          selected: {eyes},
                          onSelectionChanged: (s) => setState(() => eyes = s.first),
                        ),
                        const SizedBox(height: 14),
                        const Text('3. Thirst & Drinking:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Drinks Normally')),
                            ButtonSegment(value: 1, label: Text('Thirsty / Eager')),
                            ButtonSegment(value: 2, label: Text('Unable / Drinks Poorly')),
                          ],
                          selected: {thirst},
                          onSelectionChanged: (s) => setState(() => thirst = s.first),
                        ),
                        const SizedBox(height: 14),
                        const Text('4. Skin Pinch (Abdomen):', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 4),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Immediate')),
                            ButtonSegment(value: 1, label: Text('Slow (< 2 sec)')),
                            ButtonSegment(value: 2, label: Text('Very Slow (> 2 sec)')),
                          ],
                          selected: {skinPinch},
                          onSelectionChanged: (s) => setState(() => skinPinch = s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Classification card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: planColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: planColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(plan == 2 ? Icons.emergency : (plan == 1 ? Icons.warning_amber : Icons.check_circle), color: planColor, size: 26),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              planTitle,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: planColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (currentWeight != null && currentWeight > 0) ...[
                  if (plan == 2)
                    _buildPlanCCard(context, currentWeight)
                  else if (plan == 1)
                    _buildPlanBCard(context, currentWeight)
                  else
                    _buildPlanACard(context, currentWeight),
                ] else ...[
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Enter weight above to calculate exact fluid volume and infusion timeline.'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanACard(BuildContext context, double w) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan A: Treatment of Diarrhea at Home',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.successColor),
            ),
            const Divider(height: 20),
            const Text(
              '4 Core Rules of Home Treatment (IMNCI):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 6),
            const Text(
              '1. Give Extra Fluid: Breastfeed frequently. Offer ORS solution after each loose stool:\n'
              '   • Age < 2 years: 50–100 mL after each loose stool.\n'
              '   • Age ≥ 2 years: 100–200 mL after each loose stool.\n'
              '2. Give Zinc Supplementation: For 10–14 days:\n'
              '   • Age < 6 months: 10 mg daily (half 20mg tablet dissolved in breastmilk).\n'
              '   • Age ≥ 6 months: 20 mg daily (whole 20mg tablet).\n'
              '3. Continue Feeding: Frequent small nutrient-rich meals; increase feeding during recovery.\n'
              '4. When to Return Immediately (Danger Signs):\n'
              '   • Unable to drink or breastfeed, develops fever, blood in stool, or vomiting everything.',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanBCard(BuildContext context, double w) {
    // 75 mL/kg over 4 hours
    final totalOrs = 75 * w;
    final hourlyOrs = totalOrs / 4;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan B: Oral Rehydration Therapy (ORS)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.warningColor),
            ),
            const Divider(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warningColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total ORS Required (over 4 hours):', style: TextStyle(fontSize: 12)),
                  Text(
                    '${totalOrs.toStringAsFixed(0)} mL of low-osmolarity ORS',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.warningColor),
                  ),
                  Text('Approx. ${hourlyOrs.toStringAsFixed(0)} mL every hour for 4 hours (give small sips from cup/spoon)', style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Clinical Monitoring during Plan B:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            const Text(
              '• If child vomits: Wait 10 minutes, then resume giving ORS more slowly (one teaspoon every 1–2 minutes).\n'
              '• Breastfed infants: Continue breastfeeding whenever the child wants.\n'
              '• Re-assess after 4 hours: Re-evaluate using Step 2 above. If improved to No Dehydration $\\rightarrow$ switch to Plan A. If still Some Dehydration $\\rightarrow$ repeat Plan B for 4 more hours. If deteriorated to Severe $\\rightarrow$ immediately start Plan C.',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCCard(BuildContext context, double w) {
    // Total 100 mL/kg of IV fluid (Ringer's Lactate or Normal Saline)
    final totalFluid = 100 * w;
    final bolus30 = 30 * w;
    final maintenance70 = 70 * w;

    final isInfant = ageGroup == 0;
    final firstPhaseTime = isInfant ? '1 Hour' : '30 Minutes';
    final secondPhaseTime = isInfant ? '5 Hours' : '2.5 Hours';
    final totalTime = isInfant ? '6 Hours' : '3 Hours';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan C: Emergency IV Fluid Resuscitation',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.errorColor),
            ),
            const SizedBox(height: 4),
            const Text(
              'First-Choice IV Fluid: Ringer\'s Lactate (or 0.9% Normal Saline if RL unavailable)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.accentBlue),
            ),
            const Divider(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.errorColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Resuscitation Volume (100 mL/kg):', style: TextStyle(fontSize: 12)),
                  Text(
                    '${totalFluid.toStringAsFixed(0)} mL over $totalTime',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.errorColor),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phase 1 (30 mL/kg):', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              Text('${bolus30.toStringAsFixed(0)} mL', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.errorColor)),
                              Text('Give over $firstPhaseTime', style: const TextStyle(fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Phase 2 (70 mL/kg):', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              Text('${maintenance70.toStringAsFixed(0)} mL', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                              Text('Give over $secondPhaseTime', style: const TextStyle(fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Critical Monitoring in Severe Dehydration:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Check radial pulse and capillary refill every 15–30 minutes until strong.\n'
              '• If radial pulse is still weak or undetectable at end of Phase 1 (30 mL/kg), repeat Phase 1 once!\n'
              '• Start ORS (5 mL/kg/hr) as soon as child is able to drink, even while IV continues.\n'
              '• Re-assess after 6 hours (infants) or 3 hours (older children) to select Plan A, B, or continuation.',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
