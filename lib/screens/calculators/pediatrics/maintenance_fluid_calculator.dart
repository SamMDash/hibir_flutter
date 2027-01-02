import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/responsive_sliver_padding.dart';
import '../../../utils/maintenance_fluid_math.dart';

class MaintenanceFluidCalculator extends StatefulWidget {
  const MaintenanceFluidCalculator({super.key});
  @override
  State<MaintenanceFluidCalculator> createState() => _MaintenanceFluidCalculatorState();
}

class _MaintenanceFluidCalculatorState extends State<MaintenanceFluidCalculator> {
  final weight = TextEditingController();
  final age = TextEditingController();
  final prepVolume = TextEditingController(text: '1000');
  final bagVolume = TextEditingController(text: '1000');
  final infusionVolume = TextEditingController(text: '1000');
  final duration = TextEditingController(text: '24');
  String method = 'daily', route = 'd5', base = 'NS', factor = '20';
  String infusionMode = 'maintenance', section = 'requirement';
  double? dailyMl, hourlyMl, drops, infusionHours;
  Map<String, double>? preparation, conversion;

  double? number(TextEditingController c) => double.tryParse(c.text.trim());

  void error(String message) {
    showDialog<void>(context: context, builder: (context) => HibirGlassDialog(
      title: const Text('Check the inputs'), content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
    ));
  }

  void calculateRequirement() {
    final w = number(weight);
    if (w == null || w <= 0 || w > 150) { error('Enter a valid patient weight between 0.1 and 150 kg.'); return; }
    final d = MaintenanceFluidMath.dailyRequirement(w);
    final h = MaintenanceFluidMath.hourlyRequirement(w);
    setState(() {
      dailyMl = method == 'daily' ? d : h * 24;
      hourlyMl = method == 'daily' ? d / 24 : h;
      prepVolume.text = dailyMl!.toStringAsFixed(0);
    });
  }

  void calculatePreparation() {
    final v = number(prepVolume);
    if (v == null || v <= 0 || v > 20000) { error('Enter a valid final volume in mL.'); return; }
    setState(() => preparation = MaintenanceFluidMath.maintenanceRecipe(finalVolumeMl: v, makeD10WithNs: route == 'ns'));
  }

  void calculateConversion() {
    final v = number(bagVolume);
    if (v == null || v <= 0 || v > 20000) { error('Enter a valid bag volume in mL.'); return; }
    try {
      final allowed = route == 'ns' ? const ['NS', 'D40', 'D10'] : const ['NS', 'D5', 'D40', 'D10'];
      final selectedBase = allowed.contains(base) ? base : 'NS';
      setState(() => conversion = MaintenanceFluidMath.convertBag(bagVolumeMl: v, baseFluid: selectedBase, makeD10WithNs: route == 'ns'));
    } on ArgumentError catch (e) { error(e.message?.toString() ?? 'This bag cannot be converted using the selected route.'); }
  }

  void calculateInfusion() {
    final v = number(infusionVolume);
    final f = double.tryParse(factor);
    if (v == null || v <= 0 || f == null) { error('Enter a valid volume and giving-set drop factor.'); return; }
    double hours;
    if (infusionMode == 'maintenance') {
      if (hourlyMl == null || hourlyMl! <= 0) { error('Calculate the patient maintenance requirement first.'); return; }
      hours = v / hourlyMl!;
    } else {
      final h = number(duration);
      if (h == null || h <= 0 || h > 168) { error('Enter a valid duration between 0 and 168 hours.'); return; }
      hours = h;
    }
    setState(() {
      infusionHours = hours;
      drops = MaintenanceFluidMath.dropsPerMinute(volumeMl: v, durationHours: hours, dropFactor: f);
    });
  }

  void reset() {
    setState(() {
      weight.clear(); age.clear(); prepVolume.text = '1000'; bagVolume.text = '1000';
      infusionVolume.text = '1000'; duration.text = '24';
      method = 'daily'; route = 'd5'; base = 'NS'; factor = '20';
      infusionMode = 'maintenance'; section = 'requirement';
      dailyMl = null; hourlyMl = null; drops = null; infusionHours = null;
      preparation = null; conversion = null;
    });
  }

  @override
  void dispose() {
    weight.dispose(); age.dispose(); prepVolume.dispose(); bagVolume.dispose();
    infusionVolume.dispose(); duration.dispose(); super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context); final cs = t.colorScheme;
    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
        child: Material(type: MaterialType.transparency, child: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 130, pinned: true, backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent, foregroundColor: cs.onSurface,
            actions: [IconButton(onPressed: reset, tooltip: 'Reset', icon: const Icon(Icons.refresh))],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(60, 0, 20, 16),
              title: const Text('Maintenance Fluid'),
              background: HibirHeaderBackdrop(child: SafeArea(child: Padding(
                padding: const EdgeInsets.fromLTRB(60, 12, 20, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Pediatrics • Fluids & Electrolytes', style: t.textTheme.labelMedium?.copyWith(color: AppTheme.pediatricsColor)),
                  const SizedBox(height: 5), Text('Requirement • Preparation • Infusion rate', style: t.textTheme.bodySmall),
                ]),
              ))),
            ),
          ),
          ResponsiveSliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(spacing: 7, runSpacing: 7, children: [
                chip('requirement', 'Requirement', Icons.calculate_outlined),
                chip('prepare', 'Prepare MF', Icons.science_outlined),
                chip('available', 'Available bag', Icons.water_drop_outlined),
                chip('infusion', 'Drip rate', Icons.timer_outlined),
              ]),
              const SizedBox(height: 14),
              if (section == 'requirement') requirement(t, cs),
              if (section == 'prepare') preparationPanel(t, cs),
              if (section == 'available') availablePanel(t, cs),
              if (section == 'infusion') infusionPanel(t, cs),
              const SizedBox(height: 14), safetyPanel(t, cs),
            ])),
          ),
        ])),
      ),
    );
  }

  Widget chip(String id, String label, IconData icon) => ChoiceChip(
    selected: section == id, avatar: Icon(icon, size: 17), label: Text(label),
    onSelected: (_) => setState(() => section = id),
  );

  Widget requirement(ThemeData t, ColorScheme cs) => panel(t, '1. Daily maintenance requirement',
    'Holliday–Segar methods as described in the supplied local reference.', [
      LayoutBuilder(builder: (context, constraints) {
        final weightField = field(weight, 'Weight (kg)', Icons.monitor_weight_outlined);
        final ageField = field(age, 'Age (optional)', Icons.cake_outlined, hint: 'e.g. 14 y');
        if (constraints.maxWidth < 420) {
          return Column(children: [weightField, const SizedBox(height: 12), ageField]);
        }
        return Row(children: [Expanded(child: weightField), const SizedBox(width: 10), Expanded(child: ageField)]);
      }),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        value: method, decoration: const InputDecoration(labelText: 'Calculation method'),
        items: const [
          DropdownMenuItem(value: 'daily', child: Text('24-hour 100 / 50 / 20 method')),
          DropdownMenuItem(value: 'hourly', child: Text('Hourly 4 / 2 / 1 method')),
        ],
        onChanged: (v) => setState(() { method = v ?? 'daily'; dailyMl = null; hourlyMl = null; }),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: calculateRequirement, icon: const Icon(Icons.calculate), label: const Text('Calculate requirement')),
      if (dailyMl != null && hourlyMl != null) ...[
        const SizedBox(height: 16),
        result('Daily requirement', fmt(dailyMl!) + ' mL / 24 h', true),
        result('Hourly equivalent', fmt(hourlyMl!) + ' mL/hour'),
        result('4-hour volume', fmt(hourlyMl! * 4) + ' mL'),
        result('8-hour volume', fmt(hourlyMl! * 8) + ' mL'),
        result('12-hour volume', fmt(hourlyMl! * 12) + ' mL'),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => setState(() { prepVolume.text = dailyMl!.toStringAsFixed(0); section = 'prepare'; }),
          icon: const Icon(Icons.science_outlined), label: const Text('Prepare this 24-hour volume')),
        Text('The daily and hourly methods can produce slightly different totals; the selected method is shown above.', style: t.textTheme.bodySmall),
      ],
    ]);

  Widget preparationPanel(ThemeData t, ColorScheme cs) => panel(t, '2. Prepare maintenance fluid',
    'Local reference recipe: ⅓ normal saline + ⅔ D10%. Enter the desired final volume.', [
      field(prepVolume, 'Desired final volume (mL)', Icons.water_drop_outlined),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        value: route, decoration: const InputDecoration(labelText: 'How will you prepare D10%?'),
        items: const [
          DropdownMenuItem(value: 'd5', child: Text('D5% + D40%')),
          DropdownMenuItem(value: 'ns', child: Text('NS + D40%')),
        ],
        onChanged: (v) => setState(() { route = v ?? 'd5'; preparation = null; }),
      ),
      const SizedBox(height: 8),
      Text(route == 'ns'
        ? 'D10% = ¾ NS + ¼ D40%. Combined final recipe = ⅚ NS + ⅙ D40%.'
        : 'D10% = 6/7 D5% + 1/7 D40%. Combined final recipe = ⅓ NS + 4/7 D5% + 2/21 D40%.',
        style: t.textTheme.bodySmall),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: calculatePreparation, icon: const Icon(Icons.science), label: const Text('Calculate preparation')),
      if (preparation != null) ...[
        const SizedBox(height: 16), result('Final maintenance-fluid volume', fmt(number(prepVolume)!) + ' mL', true),
        ...preparation!.entries.map((e) => result(e.key == 'NS' ? 'Normal saline (0.9%)' : e.key == 'D5' ? 'D5W' : 'D40%', fmt(e.value) + ' mL')),
        const SizedBox(height: 8), note('Measure the components, mix aseptically, label the final solution and independently verify the preparation before administration.'),
      ],
    ]);

  Widget availablePanel(ThemeData t, ColorScheme cs) {
    final options = route == 'ns' ? const ['NS', 'D40', 'D10'] : const ['NS', 'D5', 'D40', 'D10'];
    final selectedBase = options.contains(base) ? base : 'NS';
    return panel(t, '3. Convert an available bag',
      'Keep the final volume unchanged: withdraw the calculated volume, then replace it with the required component(s).', [
        field(bagVolume, 'Starting bag / target final volume (mL)', Icons.water_drop_outlined),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedBase, decoration: const InputDecoration(labelText: 'Fluid currently in the bag'),
          items: options.map((v) => DropdownMenuItem(value: v, child: Text(v == 'NS' ? 'Normal saline (0.9%)' : v == 'D5' ? 'D5W' : v == 'D10' ? 'D10%' : 'D40%'))).toList(),
          onChanged: (v) => setState(() { base = v ?? 'NS'; conversion = null; }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: route, decoration: const InputDecoration(labelText: 'D10% preparation route'),
          items: const [
            DropdownMenuItem(value: 'd5', child: Text('D5% + D40%')),
            DropdownMenuItem(value: 'ns', child: Text('NS + D40%')),
          ],
          onChanged: (v) => setState(() { route = v ?? 'd5'; if (route == 'ns' && base == 'D5') base = 'NS'; conversion = null; }),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: calculateConversion, icon: const Icon(Icons.sync_alt), label: const Text('Calculate bag conversion')),
        if (conversion != null) ...[
          const SizedBox(height: 16),
          result('Retain in original bag', fmt(conversion!['retainMl']!) + ' mL of ' + selectedBase, true),
          result('Withdraw from bag', fmt(conversion!['withdrawMl']!) + ' mL'),
          ...conversion!.entries.where((e) => e.key != 'retainMl' && e.key != 'withdrawMl').map((e) => result('Add ' + e.key, fmt(e.value) + ' mL')),
          const SizedBox(height: 8),
          note('This assumes the starting bag is the selected stock fluid and the stated volume is the final bag volume. Never add concentrate to a full bag without accounting for the volume displaced.'),
        ],
      ]);
  }

  Widget infusionPanel(ThemeData t, ColorScheme cs) => panel(t, '4. Infusion rate and duration',
    'Enter the prepared volume and choose the prescribed maintenance rate or a specified duration.', [
      field(infusionVolume, 'Available prepared fluid (mL)', Icons.water_drop_outlined),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        value: infusionMode, decoration: const InputDecoration(labelText: 'Determine duration using'),
        items: const [
          DropdownMenuItem(value: 'maintenance', child: Text('Calculated maintenance hourly rate')),
          DropdownMenuItem(value: 'duration', child: Text('A duration I specify')),
        ],
        onChanged: (v) => setState(() { infusionMode = v ?? 'maintenance'; drops = null; }),
      ),
      if (infusionMode == 'maintenance' && hourlyMl != null) ...[
        const SizedBox(height: 8), result('Maintenance rate', fmt(hourlyMl!) + ' mL/hour'),
      ],
      if (infusionMode == 'duration') ...[
        const SizedBox(height: 12), field(duration, 'Duration (hours)', Icons.schedule),
      ],
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        isExpanded: true,
        value: factor, decoration: const InputDecoration(labelText: 'Giving-set drop factor'),
        items: const [
          DropdownMenuItem(value: '10', child: Text('10 drops/mL')),
          DropdownMenuItem(value: '15', child: Text('15 drops/mL')),
          DropdownMenuItem(value: '20', child: Text('20 drops/mL')),
          DropdownMenuItem(value: '60', child: Text('60 drops/mL (microdrip)')),
        ],
        onChanged: (v) => setState(() { factor = v ?? '20'; drops = null; }),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: calculateInfusion, icon: const Icon(Icons.timer), label: const Text('Calculate rate and duration')),
      if (drops != null && infusionHours != null) ...[
        const SizedBox(height: 16),
        result('Duration', formatDuration(infusionHours!), true),
        result('Pump rate', fmt(number(infusionVolume)! / infusionHours!) + ' mL/hour'),
        result('Gravity drip rate', drops!.round().toString() + ' drops/minute'),
        result('Giving set', factor + ' drops/mL'),
      ],
    ]);

  Widget safetyPanel(ThemeData t, ColorScheme cs) => panel(t, 'Clinical safety note', null, [
    note('This tool reproduces the supplied local reference calculation. It does not decide whether IV maintenance is indicated or whether this composition is suitable for an individual patient. Account for oral/NG intake, other IV fluids, ongoing losses, glucose, electrolytes, renal/cardiac function and urine output.'),
    const SizedBox(height: 8),
    note('The reference mixture (⅓ NS + ⅔ D10) is not a universal contemporary maintenance-fluid prescription. Verify fluid choice and preparation against current facility policy/pharmacy. Do not add potassium automatically.'),
    const SizedBox(height: 8),
    Text('Drop rates are estimates. Verify the actual giving set and monitor the infusion.', style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
  ]);

  Widget panel(ThemeData t, String title, String? subtitle, List<Widget> children) => HibirGlassSurface(
    radius: AppTheme.radiusXl, padding: const EdgeInsets.all(18), accentColor: AppTheme.pediatricsColor,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      if (subtitle != null) ...[const SizedBox(height: 5), Text(subtitle, style: t.textTheme.bodySmall)],
      const SizedBox(height: 16), ...children,
    ]),
  );

  Widget field(TextEditingController c, String label, IconData icon, {String? hint}) => TextField(
    controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    decoration: InputDecoration(labelText: label, hintText: hint, prefixIcon: Icon(icon)),
  );

  Widget result(String label, String value, [bool highlight = false]) {
    final t = Theme.of(context); final cs = t.colorScheme;
    final labelText = Text(label, style: t.textTheme.bodyMedium?.copyWith(
      color: highlight ? cs.primary : cs.onSurfaceVariant,
      fontWeight: highlight ? FontWeight.w700 : FontWeight.w500));
    final valueText = Text(value, textAlign: TextAlign.end, style: t.textTheme.bodyMedium?.copyWith(
      color: highlight ? cs.primary : cs.onSurface, fontWeight: FontWeight.w800));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            labelText, const SizedBox(height: 3), Align(alignment: Alignment.centerRight, child: valueText),
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: labelText), const SizedBox(width: 12), Flexible(child: valueText),
        ]);
      }),
    );
  }

  Widget note(String text) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );

  String fmt(double n) => n.toStringAsFixed(n == n.roundToDouble() ? 0 : 1);
  String formatDuration(double h) {
    final mins = (h * 60).round();
    return '${mins ~/ 60} hr ${(mins % 60).toString().padLeft(2, '0')} min';
  }
}
