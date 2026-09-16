import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class SAMCalculator extends StatefulWidget {
  const SAMCalculator({super.key});

  @override
  State<SAMCalculator> createState() => _SAMCalculatorState();
}

class _SAMCalculatorState extends State<SAMCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _muacController = TextEditingController();

  int edemaGrade = 0; // 0: None, 1: + (feet), 2: ++ (legs/hands), 3: +++ (generalized)
  bool passedAppetiteTest = true;
  bool hasMedicalComplications = false;
  int feedSchedule = 8; // 8 feeds/day (q3h) vs 12 feeds/day (q2h)

  double? get weight => double.tryParse(_weightController.text.trim());
  double? get muac => double.tryParse(_muacController.text.trim());

  bool get isInpatientCandidate {
    return edemaGrade == 3 || !passedAppetiteTest || hasMedicalComplications;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _muacController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentWeight = weight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAM Protocol & Feeding'),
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
                  AppTheme.accentTeal.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.pediatricsColor, AppTheme.accentTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.child_care, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Severe Acute Malnutrition (SAM) Inpatient & OTP Protocol',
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
                          'Triage & Clinical Criteria',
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
                                  hintText: 'e.g., 7.5',
                                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _muacController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'MUAC (cm)',
                                  hintText: 'e.g., 10.8',
                                  prefixIcon: Icon(Icons.straighten),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Bilateral Pitting Edema Grade:',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                        ),
                        const SizedBox(height: 6),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('None')),
                            ButtonSegment(value: 1, label: Text('+ (Feet)')),
                            ButtonSegment(value: 2, label: Text('++ (Legs)')),
                            ButtonSegment(value: 3, label: Text('+++ (Severe)')),
                          ],
                          selected: {edemaGrade},
                          onSelectionChanged: (s) => setState(() => edemaGrade = s.first),
                        ),
                        const Divider(height: 24),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Passed Appetite Test (RUTF)?'),
                          subtitle: const Text('Child eats at least 1/3 packet of RUTF calmly'),
                          value: passedAppetiteTest,
                          activeThumbColor: AppTheme.successColor,
                          onChanged: (v) => setState(() => passedAppetiteTest = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Major Medical Complications?'),
                          subtitle: const Text('High fever, hypothermia, severe vomiting, lethargy, pneumonia, hypoglycemia'),
                          value: hasMedicalComplications,
                          activeThumbColor: AppTheme.errorColor,
                          onChanged: (v) => setState(() => hasMedicalComplications = v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Disposition banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isInpatientCandidate
                        ? AppTheme.errorColor.withValues(alpha: 0.12)
                        : AppTheme.successColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isInpatientCandidate ? AppTheme.errorColor : AppTheme.successColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isInpatientCandidate ? Icons.hotel : Icons.home_outlined,
                        color: isInpatientCandidate ? AppTheme.errorColor : AppTheme.successColor,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isInpatientCandidate
                                  ? 'MANAGEMENT: INPATIENT STABILIZATION (SC / TFU)'
                                  : 'MANAGEMENT: OUTPATIENT THERAPEUTIC PROGRAM (OTP)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: isInpatientCandidate ? AppTheme.errorColor : AppTheme.successColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isInpatientCandidate
                                  ? 'Criteria: Severe edema (+++), failed appetite test, or medical complications require admission for Phase 1 F-75 stabilization.'
                                  : 'Criteria: Good appetite, no severe complications, and mild/no edema allow safe community OTP management with RUTF.',
                              style: const TextStyle(fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (currentWeight != null && currentWeight > 0) ...[
                  if (isInpatientCandidate)
                    _buildInpatientCalculations(context, currentWeight)
                  else
                    _buildOTPCalculations(context, currentWeight),
                ] else ...[
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Enter patient weight above to view exact feeding and fluid volumes.'),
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

  Widget _buildInpatientCalculations(BuildContext context, double w) {
    final theme = Theme.of(context);
    // F-75 standard: 130 mL/kg/day
    final totalF75Day = 130 * w;
    final f75PerFeed = totalF75Day / feedSchedule;

    // ReSoMal initial 2 hours: 5 mL/kg q30m x 2h (4 doses = 20 mL/kg total)
    final resomalPerDose = 5 * w;
    final resomal2HrTotal = 20 * w;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.restaurant_outlined, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Phase 1 Inpatient Feeding (F-75 Formula)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('Schedule: ', style: TextStyle(fontWeight: FontWeight.w600)),
                ChoiceChip(
                  label: const Text('8 feeds/day (q3h)'),
                  selected: feedSchedule == 8,
                  onSelected: (v) => setState(() => feedSchedule = 8),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('12 feeds/day (q2h)'),
                  selected: feedSchedule == 12,
                  onSelected: (v) => setState(() => feedSchedule = 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('F-75 Feed Volume:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${f75PerFeed.toStringAsFixed(0)} mL / feed',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                      ),
                      Text('(${totalF75Day.toStringAsFixed(0)} mL total daily)', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Frequency:', style: TextStyle(fontSize: 12)),
                      Text(
                        feedSchedule == 8 ? 'Every 3 Hours' : 'Every 2 Hours',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Rehydration in SAM (ReSoMal Protocol):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppTheme.errorColor),
            ),
            const SizedBox(height: 4),
            Text(
              '• DANGER: Never give standard full-strength ORS to children with SAM! High sodium content precipitates fatal acute heart failure.\n'
              '• ReSoMal dose: ${resomalPerDose.toStringAsFixed(0)} mL every 30 minutes for the first 2 hours (${resomal2HrTotal.toStringAsFixed(0)} mL total over 2 hours).\n'
              '• Then: 5–10 mL/kg/hour alternating with F-75 formula up to 10 hours until rehydrated.\n'
              '• Stop if puffiness develops, pulse rate increases by > 25 bpm, or respiratory rate increases by > 5 breaths/min.',
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
            const Divider(height: 24),
            const Text(
              'Routine Inpatient Medications (Ethiopian STG):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              '• Ampicillin: ${(50 * w).toStringAsFixed(0)} mg IV/IM q6h for 2 days, then Amoxicillin PO for 5 days.\n'
              '• Gentamicin: ${(7.5 * w).toStringAsFixed(1)} mg IV/IM once daily for 7 days.\n'
              '• Folic Acid: 5 mg single dose on day 1, then 1 mg daily.\n'
              '• Vitamin A: 100,000 IU (6–11 mo) or 200,000 IU (≥12 mo) on day 1 (DO NOT give if bilateral pitting edema is present until edema resolves).',
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOTPCalculations(BuildContext context, double w) {
    final theme = Theme.of(context);

    // RUTF calculation (Plumpy'nut sachets)
    double sachetsPerDay;
    double sachetsPerWeek;
    if (w < 5.0) {
      sachetsPerDay = 2.0;
      sachetsPerWeek = 14.0;
    } else if (w < 7.0) {
      sachetsPerDay = 2.5;
      sachetsPerWeek = 17.5;
    } else if (w < 8.5) {
      sachetsPerDay = 3.0;
      sachetsPerWeek = 21.0;
    } else if (w < 9.5) {
      sachetsPerDay = 3.5;
      sachetsPerWeek = 24.5;
    } else if (w < 10.5) {
      sachetsPerDay = 4.0;
      sachetsPerWeek = 28.0;
    } else if (w < 12.0) {
      sachetsPerDay = 4.5;
      sachetsPerWeek = 31.5;
    } else {
      sachetsPerDay = 5.0;
      sachetsPerWeek = 35.0;
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.home_work_outlined, color: AppTheme.successColor),
                const SizedBox(width: 8),
                Text(
                  'OTP Prescription (RUTF / Plumpy\'nut)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Daily Ration:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${sachetsPerDay.toStringAsFixed(1)} sachets / day',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.successColor),
                      ),
                      const Text('(500 kcal per 92g packet)', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Weekly Dispensing:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${sachetsPerWeek.ceil()} sachets / week',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Routine OTP Medical Care (Ethiopian National Protocol):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              '• Amoxicillin: ${(45 * w).toStringAsFixed(0)} mg PO BID for 7 consecutive days.\n'
              '• Deworming: Albendazole 200 mg single dose (12–23 mo) or 400 mg (≥24 mo) at Week 2.\n'
              '• Measles Vaccine: Administer at admission if child is ≥ 9 months and unvaccinated.\n'
              '• Discharge Criteria: Edema-free for 2 weeks AND W/H ≥ -2 Z-score (or MUAC ≥ 12.5 cm) for 2 consecutive visits.',
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
