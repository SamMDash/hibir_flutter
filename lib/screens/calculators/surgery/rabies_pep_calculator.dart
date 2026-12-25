import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../models/ethiopian_date.dart';

class RabiesPepCalculator extends StatefulWidget {
  const RabiesPepCalculator({super.key});

  @override
  State<RabiesPepCalculator> createState() => _RabiesPepCalculatorState();
}

class _RabiesPepCalculatorState extends State<RabiesPepCalculator> {
  final TextEditingController _weightController = TextEditingController();

  int exposureCategory = 2;
  int vaccineRegimen = 0;
  int rigType = 0;

  DateTime biteDate = DateTime.now();

  double? get weight => double.tryParse(_weightController.text.trim());

  void _clearAll() {
    setState(() {
      _weightController.clear();
      exposureCategory = 2;
      vaccineRegimen = 0;
      rigType = 0;
      biteDate = DateTime.now();
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final surgeryColor = AppTheme.surgeryColor;
    final w = weight;

    final List<Map<String, dynamic>> schedule = [];
    if (vaccineRegimen == 0) {
      final daysOffsets = [0, 3, 7, 14, 28];
      for (int i = 0; i < daysOffsets.length; i++) {
        final d = biteDate.add(Duration(days: daysOffsets[i]));
        final eth = EthiopianDate.fromGregorian(d);
        schedule.add({
          'dose': 'Dose ${i + 1} (Day ${daysOffsets[i]})',
          'greg': '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
          'eth': '${eth.monthAmharic} ${eth.day}, ${eth.year} ዓ.ም',
          'route': '1.0 mL IM in deltoid (anterolateral thigh in infant)',
        });
      }
    } else {
      final d0 = biteDate;
      final d7 = biteDate.add(const Duration(days: 7));
      final d21 = biteDate.add(const Duration(days: 21));

      final eth0 = EthiopianDate.fromGregorian(d0);
      final eth7 = EthiopianDate.fromGregorian(d7);
      final eth21 = EthiopianDate.fromGregorian(d21);

      schedule.add({
        'dose': 'Day 0 (2 Injections)',
        'greg': '${d0.year}-${d0.month.toString().padLeft(2, '0')}-${d0.day.toString().padLeft(2, '0')}',
        'eth': '${eth0.monthAmharic} ${eth0.day}, ${eth0.year} ዓ.ም',
        'route': '1 dose in Left deltoid + 1 dose in Right deltoid',
      });
      schedule.add({
        'dose': 'Day 7 (1 Injection)',
        'greg': '${d7.year}-${d7.month.toString().padLeft(2, '0')}-${d7.day.toString().padLeft(2, '0')}',
        'eth': '${eth7.monthAmharic} ${eth7.day}, ${eth7.year} ዓ.ም',
        'route': '1 dose IM in deltoid',
      });
      schedule.add({
        'dose': 'Day 21 (1 Injection)',
        'greg': '${d21.year}-${d21.month.toString().padLeft(2, '0')}-${d21.day.toString().padLeft(2, '0')}',
        'eth': '${eth21.monthAmharic} ${eth21.day}, ${eth21.year} ዓ.ም',
        'route': '1 dose IM in deltoid',
      });
    }

    double? rigUnits;
    if (exposureCategory == 2 && w != null && w > 0) {
      final perKg = rigType == 0 ? 40.0 : 20.0;
      rigUnits = perKg * w;
    }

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
                    onPressed: _clearAll,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Rabies PEP',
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
                                '🔪 Surgery • Emergency & Trauma',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Post-Exposure Prophylaxis & Ethiopian Calendar Schedule',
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
                            'Step 1: Exposure Categorization',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceSm),
                          HibirGlassSurface(
                            padding: const EdgeInsets.all(4),
                            radius: 20,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 0, label: Text('Category I')),
                                ButtonSegment(value: 1, label: Text('Category II')),
                                ButtonSegment(value: 2, label: Text('Category III')),
                              ],
                              selected: {exposureCategory},
                              onSelectionChanged: (s) =>
                                  setState(() => exposureCategory = s.first),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Text(
                            exposureCategory == 0
                                ? '• Category I: Touching/feeding animals, licks on intact skin. Risk: None.'
                                : (exposureCategory == 1
                                    ? '• Category II: Minor scratches/abrasions without bleeding, nibbling of uncovered skin.'
                                    : '• Category III: Transdermal bite/scratch with blood, licks on broken skin, mucous membrane saliva contact, or any wild animal bite (hyena, bat, fox).'),
                            style: const TextStyle(fontSize: 12.5, height: 1.35, fontStyle: FontStyle.italic),
                          ),
                          const Divider(height: AppTheme.spaceXl),
                          Text(
                            'Step 2: Patient Weight & Bite Date',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Patient Weight (kg) - required for RIG',
                              hintText: 'e.g., 50',
                              prefixIcon: Icon(Icons.monitor_weight_outlined),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          const Text('Vaccine Regimen:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: AppTheme.spaceSm),
                          HibirGlassSurface(
                            padding: const EdgeInsets.all(4),
                            radius: 20,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 0, label: Text('Essen (5-Dose IM)')),
                                ButtonSegment(value: 1, label: Text('Zagreb (2-1-1 IM)')),
                              ],
                              selected: {vaccineRegimen},
                              onSelectionChanged: (s) =>
                                  setState(() => vaccineRegimen = s.first),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                        decoration: BoxDecoration(
                          color: AppTheme.infoColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(
                            color: AppTheme.infoColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppTheme.spaceSm,
                              runSpacing: AppTheme.spaceXs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Icon(Icons.clean_hands, color: AppTheme.infoColor),
                                const SizedBox(width: AppTheme.spaceSm),
                                Text(
                                  'Immediate Local Wound Treatment (MANDATORY)',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.infoColor,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: AppTheme.spaceLg),
                            const Text(
                              '1. Wash Immediately: Copious washing with soap and running water for AT LEAST 15 MINUTES! This removes up to 90% of rabies virus.\n'
                              '2. Apply Antiseptic: Clean with Povidone-Iodine 10% solution or 70% alcohol.\n'
                              '3. DO NOT SUTURE: Primary wound suturing is strongly contraindicated! Suture inoculation drives virus into nerves. If hemostasis requires suturing, infiltrate RIG first and place loose sutures.\n'
                              '4. Tetanus & Antibiotics: Give Tetanus Toxoid 0.5 mL IM. Prescribe Amoxicillin-Clavulanate for bacterial bite infection coverage.',
                              style: TextStyle(fontSize: 12.5, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      if (exposureCategory == 2) ...[
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            color: AppTheme.errorColor.withValues(alpha: 0.08),
                            border: Border.all(
                              color: AppTheme.errorColor.withValues(alpha: 0.25),
                            ),
                          ),
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppTheme.spaceSm,
                                runSpacing: AppTheme.spaceXs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Icon(Icons.shield, color: AppTheme.errorColor),
                                  const SizedBox(width: AppTheme.spaceSm),
                                  Text(
                                    'Rabies Immunoglobulin (RIG) Calculation',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.errorColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spaceMd),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SegmentedButton<int>(
                                  segments: const [
                                    ButtonSegment(value: 0, label: Text('Equine RIG (ERIG 40 IU/kg)')),
                                    ButtonSegment(value: 1, label: Text('Human RIG (HRIG 20 IU/kg)')),
                                  ],
                                  selected: {rigType},
                                  onSelectionChanged: (s) => setState(() => rigType = s.first),
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceMd),
                              if (rigUnits != null) ...[
                                Text(
                                  'Calculated RIG Dose: ${rigUnits.toStringAsFixed(0)} IU',
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.errorColor),
                                ),
                                const SizedBox(height: AppTheme.spaceXs),
                                const Text(
                                  '• Infiltration Technique: Infiltrate as much of the dose as anatomically safe directly in and around all wound(s).\n'
                                  '• Any remaining volume should be injected deep IM in the anterolateral thigh (opposite side from the rabies vaccine!).\n'
                                  '• Never give RIG in the same syringe or same anatomical limb as the vaccine.\n'
                                  '• If RIG is unavailable immediately, it may still be administered up to Day 7 of starting vaccine.',
                                  style: TextStyle(fontSize: 12, height: 1.35),
                                ),
                              ] else ...[
                                const Text(
                                  'Enter patient weight above to calculate exact RIG units.',
                                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                      ],
                      if (exposureCategory >= 1) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            border: Border.all(
                              color: cs.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: AppTheme.spaceSm,
                                runSpacing: AppTheme.spaceXs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Icon(Icons.calendar_month, color: cs.primary),
                                  const SizedBox(width: AppTheme.spaceSm),
                                  Text(
                                    'Vaccination Schedule (Dual Calendar)',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: cs.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.spaceXs),
                              Text(
                                'Follow-up appointment dates in Gregorian & Ethiopian calendars:',
                                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                              ),
                              const Divider(height: AppTheme.spaceLg),
                              ...schedule.map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: AppTheme.spaceMd),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                                    decoration: BoxDecoration(
                                      color: cs.surface,
                                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                      border: Border.all(color: cs.outlineVariant),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: AppTheme.spaceSm,
                                          runSpacing: AppTheme.spaceXs,
                                          alignment: WrapAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              entry['dose'],
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                            ),
                                            Text(
                                              entry['greg'],
                                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: cs.primary),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppTheme.spaceXs),
                                        Text(
                                          'Ethiopian Date: ${entry['eth']}',
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.infoColor, fontFamilyFallback: AppTheme.fontFallback),
                                        ),
                                        Text(
                                          entry['route'],
                                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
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
