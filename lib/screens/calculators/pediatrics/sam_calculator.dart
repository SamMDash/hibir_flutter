import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class SAMCalculator extends StatefulWidget {
  const SAMCalculator({super.key});

  @override
  State<SAMCalculator> createState() => _SAMCalculatorState();
}

class _SAMCalculatorState extends State<SAMCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _muacController = TextEditingController();

  int edemaGrade = 0;
  bool passedAppetiteTest = true;
  bool hasMedicalComplications = false;
  int feedSchedule = 8;

  double? get weight => double.tryParse(_weightController.text.trim());
  double? get muac => double.tryParse(_muacController.text.trim());

  bool get isInpatientCandidate {
    return edemaGrade == 3 || !passedAppetiteTest || hasMedicalComplications;
  }

  void _clearAll() {
    setState(() {
      _weightController.clear();
      _muacController.clear();
      edemaGrade = 0;
      passedAppetiteTest = true;
      hasMedicalComplications = false;
      feedSchedule = 8;
    });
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
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;
    final currentWeight = weight;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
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
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'SAM Protocol',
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
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '👶 Pediatrics • Nutrition',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Severe Acute Malnutrition Inpatient & OTP Protocol',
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
                                'Triage & Clinical Criteria',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceMd),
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
                            const SizedBox(width: AppTheme.spaceMd),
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
                        const SizedBox(height: AppTheme.spaceLg),
                        Text(
                          'Bilateral Pitting Edema Grade:',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        HibirGlassSurface(
                          padding: const EdgeInsets.all(4),
                          radius: 20,
                          child: SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('None')),
                            ButtonSegment(value: 1, label: Text('+ (Feet)')),
                            ButtonSegment(value: 2, label: Text('++ (Legs)')),
                            ButtonSegment(value: 3, label: Text('+++ (Severe)')),
                          ],
                          selected: {edemaGrade},
                          onSelectionChanged: (s) => setState(() => edemaGrade = s.first),
                          ),
                        ),
                        const Divider(height: AppTheme.spaceXl),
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
                    const SizedBox(height: AppTheme.spaceLg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppTheme.spaceLg),
                      decoration: BoxDecoration(
                        color: isInpatientCandidate
                            ? AppTheme.errorColor.withValues(alpha: 0.08)
                            : AppTheme.successColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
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
                          const SizedBox(width: AppTheme.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isInpatientCandidate
                                      ? 'MANAGEMENT: INPATIENT STABILIZATION (SC / TFU)'
                                      : 'MANAGEMENT: OUTPATIENT THERAPEUTIC PROGRAM (OTP)',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isInpatientCandidate ? AppTheme.errorColor : AppTheme.successColor,
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spaceXs),
                                Text(
                                  isInpatientCandidate
                                      ? 'Criteria: Severe edema (+++), failed appetite test, or medical complications require admission for Phase 1 F-75 stabilization.'
                                      : 'Criteria: Good appetite, no severe complications, and mild/no edema allow safe community OTP management with RUTF.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceLg),
                    if (currentWeight != null && currentWeight > 0) ...[
                      if (isInpatientCandidate)
                        _buildInpatientCalculations(context, currentWeight)
                      else
                        _buildOTPCalculations(context, currentWeight),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        ),
                        child: Text(
                          'Enter patient weight above to view exact feeding and fluid volumes.',
                          style: theme.textTheme.bodyMedium,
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

  Widget _buildInpatientCalculations(BuildContext context, double w) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final totalF75Day = 130 * w;
    final f75PerFeed = totalF75Day / feedSchedule;

    final resomalPerDose = 5 * w;
    final resomal2HrTotal = 20 * w;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.restaurant_outlined, color: cs.primary, size: 24),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Phase 1 Inpatient Feeding (F-75 Formula)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Wrap(
              spacing: AppTheme.spaceSm,
              runSpacing: AppTheme.spaceSm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Schedule: ', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                HibirGlassSurface(
                  padding: const EdgeInsets.all(4),
                  radius: 18,
                  child: ChoiceChip(
                    label: const Text('8 feeds/day (q3h)'),
                    selected: feedSchedule == 8,
                    onSelected: (v) => setState(() => feedSchedule = 8),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                HibirGlassSurface(
                  padding: const EdgeInsets.all(4),
                  radius: 18,
                  child: ChoiceChip(
                    label: const Text('12 feeds/day (q2h)'),
                    selected: feedSchedule == 12,
                    onSelected: (v) => setState(() => feedSchedule = 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('F-75 Feed Volume:', style: theme.textTheme.bodySmall),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        '${f75PerFeed.toStringAsFixed(0)} mL / feed',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cs.primary,
                        ),
                      ),
                      Text('(${totalF75Day.toStringAsFixed(0)} mL total daily)', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Frequency:', style: theme.textTheme.bodySmall),
                      Text(
                        feedSchedule == 8 ? 'Every 3 Hours' : 'Every 2 Hours',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: AppTheme.spaceXl),
            Text(
              'Rehydration in SAM (ReSoMal Protocol):',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              '• DANGER: Never give standard full-strength ORS to children with SAM! High sodium content precipitates fatal acute heart failure.\n'
              '• ReSoMal dose: ${resomalPerDose.toStringAsFixed(0)} mL every 30 minutes for the first 2 hours (${resomal2HrTotal.toStringAsFixed(0)} mL total over 2 hours).\n'
              '• Then: 5–10 mL/kg/hour alternating with F-75 formula up to 10 hours until rehydrated.\n'
              '• Stop if puffiness develops, pulse rate increases by > 25 bpm, or respiratory rate increases by > 5 breaths/min.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            ),
            const Divider(height: AppTheme.spaceXl),
            Text(
              'Routine Inpatient Medications (Ethiopian STG):',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              '• Ampicillin: ${(50 * w).toStringAsFixed(0)} mg IV/IM q6h for 2 days, then Amoxicillin PO for 5 days.\n'
              '• Gentamicin: ${(7.5 * w).toStringAsFixed(1)} mg IV/IM once daily for 7 days.\n'
              '• Folic Acid: 5 mg single dose on day 1, then 1 mg daily.\n'
              '• Vitamin A: 100,000 IU (6–11 mo) or 200,000 IU (≥12 mo) on day 1 (DO NOT give if bilateral pitting edema is present until edema resolves).',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            ),
          ],
        ),
      );
  }

  Widget _buildOTPCalculations(BuildContext context, double w) {
    final theme = Theme.of(context);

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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.successColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
              children: [
                Icon(Icons.home_work_outlined, color: AppTheme.successColor, size: 24),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'OTP Prescription (RUTF / Plumpy\'nut)',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.successColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Ration:', style: theme.textTheme.bodySmall),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        '${sachetsPerDay.toStringAsFixed(1)} sachets / day',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.successColor,
                        ),
                      ),
                      Text('(500 kcal per 92g packet)', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Weekly Dispensing:', style: theme.textTheme.bodySmall),
                      Text(
                        '${sachetsPerWeek.ceil()} sachets / week',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: AppTheme.spaceXl),
            Text(
              'Routine OTP Medical Care (Ethiopian National Protocol):',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              '• Amoxicillin: ${(45 * w).toStringAsFixed(0)} mg PO BID for 7 consecutive days.\n'
              '• Deworming: Albendazole 200 mg single dose (12–23 mo) or 400 mg (≥24 mo) at Week 2.\n'
              '• Measles Vaccine: Administer at admission if child is ≥ 9 months and unvaccinated.\n'
              '• Discharge Criteria: Edema-free for 2 weeks AND W/H ≥ -2 Z-score (or MUAC ≥ 12.5 cm) for 2 consecutive visits.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            ),
          ],
        ),
      );
  }
}
