import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../constants/theme.dart';
import '../../models/drug_model.dart';
import '../calculators/pediatrics/pediatric_dosing_calculator.dart';
import "../../data/content_catalog.dart";
import "../../widgets/content_provenance_panel.dart";
import "../../widgets/specialty_header_banner.dart";
import 'package:hibir/widgets/hibir_glass_components.dart';

const Map<String, String> _pediatricCalculatorMedicationIds = {
  'amoxicillin': 'amoxicillin',
  'amoxicillin_clavulanate': 'amox_clav',
  'ceftriaxone': 'ceftriaxone',
  'gentamicin': 'gentamicin',
  'metronidazole': 'metronidazole',
  'artemether_lumefantrine': 'coartem',
  'artesunate': 'artesunate_iv',
  'paracetamol': 'paracetamol',
  'ibuprofen': 'ibuprofen',
  'zinc_sulfate': 'zinc_sulfate',
};

class DrugDetailScreen extends StatefulWidget {
  final Drug drug;

  const DrugDetailScreen({super.key, required this.drug});

  @override
  State<DrugDetailScreen> createState() => _DrugDetailScreenState();
}

class _DrugDetailScreenState extends State<DrugDetailScreen> {
  final TextEditingController _weightController = TextEditingController();
  int _selectedFormIndex = 0;
  final Set<int> _checklistTapped = <int>{};

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Color _pregnancyColor(String category) {
    switch (category.toUpperCase()) {
      case 'A':
      case 'B':
        return AppTheme.successColor;
      case 'C':
        return AppTheme.warningColor;
      case 'D':
      case 'X':
        return AppTheme.errorColor;
      default:
        return Colors.grey;
    }
  }

  Color _awareColor(AWaReCategory a) {
    switch (a) {
      case AWaReCategory.access:
        return AppTheme.successColor;
      case AWaReCategory.watch:
        return AppTheme.warningColor;
      case AWaReCategory.reserve:
        return AppTheme.errorColor;
    }
  }

  Color _severityColor(String? sev) {
    if (sev == null) return Colors.grey;
    switch (sev.toLowerCase()) {
      case 'high':
      case 'severe':
      case 'contraindicated':
        return AppTheme.errorColor;
      case 'moderate':
        return AppTheme.warningColor;
      case 'low':
      case 'mild':
        return AppTheme.infoColor;
      case 'beneficial':
      case 'advantageous':
        return AppTheme.successColor;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final drug = widget.drug;
    final form = drug.dosageForms[_selectedFormIndex.clamp(0, drug.dosageForms.length - 1)];
    final pediatricCalculatorMedicationId =
        _pediatricCalculatorMedicationIds[drug.id];
    final abInfo = drug.antibioticInfo;
    final interactions = drug.interactions ?? const [];
    final hasLasa = drug.lasaNote != null ||
        (drug.lookAlikeSoundAlike != null &&
            drug.lookAlikeSoundAlike!.isNotEmpty);

    final hasGeneric =
        drug.genericName != null &&
        drug.genericName!.toLowerCase() != drug.name.toLowerCase();
    final subtitleText = hasGeneric
        ? 'Generic: ${drug.genericName}'
        : form.indications.isNotEmpty
            ? form.indications.first
            : 'Dosage Forms & Clinical Guidelines';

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
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,

                surfaceTintColor: Colors.transparent,

                foregroundColor: cs.onSurface,

                elevation: 0,

                scrolledUnderElevation: 0,

                flexibleSpace: const HibirHeaderBackdrop(),
                title: Text(
                  drug.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '💊 Pharmacology • ${drug.category}',
                  subtitle: subtitleText,
                  color: AppTheme.primaryColor,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (drug.isHighAlert) _buildHighAlertBanner(theme),
                      if (drug.isHighAlert) const SizedBox(height: AppTheme.spaceMd),
                      _buildHeaderCard(drug, form, theme, cs),
                      const SizedBox(height: AppTheme.spaceMd),
          if (hasLasa) ...[
            _buildLasaCard(drug, theme, cs),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          _buildFacilityCoverageCard(drug, theme, cs),
          const SizedBox(height: AppTheme.spaceMd),
          if (abInfo != null) ...[
            _buildAntibioticStewardshipCard(abInfo, theme, cs),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          if (drug.dosageForms.length > 1)
            _buildFormulationSelector(drug, theme, cs),
          if (drug.dosageForms.length > 1) const SizedBox(height: AppTheme.spaceMd),
          _CollapsibleCard(
            title: 'Formulations & Routes',
            icon: Icons.inventory_2_outlined,
            color: cs.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _miniRowLabel('Form', cs.primary),
                const SizedBox(height: AppTheme.spaceXs),
                Padding(
                  padding: const EdgeInsets.only(left: AppTheme.spaceMd),
                  child: Text(
                    form.form,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                _miniRowLabel('Strengths', cs.primary),
                const SizedBox(height: AppTheme.spaceXs),
                Padding(
                  padding: const EdgeInsets.only(left: AppTheme.spaceMd),
                  child: Wrap(
                    spacing: AppTheme.spaceSm,
                    runSpacing: AppTheme.spaceXs,
                    children: form.strengths
                        .map((s) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: cs.primary.withAlpha(14),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              child: Text(
                                s,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                _miniRowLabel('Administration Routes', cs.primary),
                const SizedBox(height: AppTheme.spaceXs),
                Padding(
                  padding: const EdgeInsets.only(left: AppTheme.spaceMd),
                  child: Wrap(
                    spacing: AppTheme.spaceSm,
                    runSpacing: AppTheme.spaceXs,
                    children: form.routes
                        .map((r) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: cs.secondary.withAlpha(14),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(
                                    color: cs.secondary.withAlpha(50)),
                              ),
                              child: Text(
                                r.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.secondary,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                if (form.dilutionReconstitution != null) ...[
                  const SizedBox(height: AppTheme.spaceMd),
                  _miniRowLabel('Dilution / Reconstitution', cs.primary),
                  const SizedBox(height: AppTheme.spaceXs),
                  Padding(
                    padding: const EdgeInsets.only(left: AppTheme.spaceMd),
                    child: Text(
                      form.dilutionReconstitution!,
                      style:
                          theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                ],
                if (form.infusionRate != null) ...[
                  const SizedBox(height: AppTheme.spaceMd),
                  _miniRowLabel('Infusion Rate', cs.primary),
                  const SizedBox(height: AppTheme.spaceXs),
                  Padding(
                    padding: const EdgeInsets.only(left: AppTheme.spaceMd),
                    child: Text(
                      form.infusionRate!,
                      style:
                          theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _CollapsibleCard(
            title: 'Indications',
            icon: Icons.list_alt_outlined,
            color: cs.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: form.indications
                  .map(
                    (ind) => Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.double_arrow,
                              size: 14, color: cs.primary),
                          const SizedBox(width: AppTheme.spaceSm),
                          Expanded(
                            child: Text(
                              ind,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _CollapsibleCard(
            title: 'Dosing & Administration',
            icon: Icons.medication_outlined,
            color: cs.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DoseRow(
                  label: 'Adult Dose',
                  doseText: form.adultDosing.dose,
                  extras: [
                    if (form.adultDosing.dosePerKg != null)
                      _ExtraDoseInfo(
                          'Per kg:', form.adultDosing.dosePerKg!),
                    if (form.adultDosing.maxDose != null)
                      _ExtraDoseInfo(
                          'Maximum:', form.adultDosing.maxDose!),
                    if (form.adultDosing.frequency != null)
                      _ExtraDoseInfo(
                          'Frequency:', form.adultDosing.frequency!),
                    if (form.adultDosing.duration != null)
                      _ExtraDoseInfo(
                          'Duration:', form.adultDosing.duration!),
                    if (form.adultDosing.dilution != null)
                      _ExtraDoseInfo(
                          'Dilution:', form.adultDosing.dilution!),
                    if (form.adultDosing.infusionRate != null)
                      _ExtraDoseInfo(
                          'Infusion:', form.adultDosing.infusionRate!),
                    if (form.adultDosing.useWeightBased)
                      const _ExtraDoseInfo('Basis:', 'Weight-based dosing'),
                    if (form.adultDosing.monitoring != null)
                      _ExtraDoseInfo(
                          'Monitoring:', form.adultDosing.monitoring!),
                  ],
                  color: cs.primary,
                ),
                const Divider(height: AppTheme.spaceXl),
                _DoseRow(
                  label: 'Pediatric Dose',
                  doseText: form.pediatricDosing.dose,
                  extras: [
                    if (form.pediatricDosing.dosePerKg != null)
                      _ExtraDoseInfo(
                          'Per kg:', form.pediatricDosing.dosePerKg!),
                    if (form.pediatricDosing.maxDose != null)
                      _ExtraDoseInfo(
                          'Maximum:', form.pediatricDosing.maxDose!),
                    if (form.pediatricDosing.frequency != null)
                      _ExtraDoseInfo(
                          'Frequency:', form.pediatricDosing.frequency!),
                    if (form.pediatricDosing.duration != null)
                      _ExtraDoseInfo(
                          'Duration:', form.pediatricDosing.duration!),
                    if (form.pediatricDosing.useWeightBased)
                      const _ExtraDoseInfo('Basis:', 'Weight-based dosing'),
                    if (form.pediatricDosing.monitoring != null)
                      _ExtraDoseInfo(
                          'Monitoring:', form.pediatricDosing.monitoring!),
                  ],
                  color: AppTheme.pediatricsColor,
                ),
                if (pediatricCalculatorMedicationId != null) ...[
                  const SizedBox(height: AppTheme.spaceLg),
                  HibirGlassSurface(
                    radius: AppTheme.radiusLg,
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    accentColor: AppTheme.pediatricsColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calculate_outlined,
                              color: AppTheme.pediatricsColor,
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            Expanded(
                              child: Text(
                                'Calculate a child’s dose',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          'Open the linked pediatric regimen with this medicine selected. Confirm the indication, route, age and formulation against the clinical reference before prescribing.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceMd),
                        HibirGlassActionButton(
                          label: 'Open pediatric dose calculator',
                          tooltip: 'Calculate pediatric dose for ${drug.name}',
                          width: double.infinity,
                          height: 48,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PediatricDosingCalculator(
                                  initialMedicationId:
                                      pediatricCalculatorMedicationId,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                if (form.frequency != null || form.duration != null) ...[
                  const Divider(height: AppTheme.spaceXl),
                  if (form.frequency != null)
                    _ExtraDoseInfo('Course frequency:', form.frequency!),
                  if (form.duration != null)
                    _ExtraDoseInfo('Course duration:', form.duration!),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _CollapsibleCard(
            title: 'Renal Dose Adjustments',
            icon: Icons.water_drop_outlined,
            color: AppTheme.medicineColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RenalRow(
                  title: 'CrCl > 50 mL/min (Normal / Mild)',
                  detail: form.renalDosing.crclOver50,
                  badgeColor: AppTheme.successColor,
                ),
                const SizedBox(height: AppTheme.spaceSm),
                _RenalRow(
                  title: 'CrCl 10–50 mL/min (Moderate Impairment)',
                  detail: form.renalDosing.crcl10to50,
                  badgeColor: AppTheme.warningColor,
                ),
                const SizedBox(height: AppTheme.spaceSm),
                _RenalRow(
                  title: 'CrCl < 10 mL/min (Severe / ESRD)',
                  detail: form.renalDosing.crclUnder10,
                  badgeColor: AppTheme.errorColor,
                ),
                if (form.renalDosing.dialysisNotes != null) ...[
                  const SizedBox(height: AppTheme.spaceSm),
                  _RenalRow(
                    title: 'Hemodialysis Notes',
                    detail: form.renalDosing.dialysisNotes!,
                    badgeColor: Colors.blueGrey,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          if (form.hepaticDosing != null) ...[
            _CollapsibleCard(
              title: 'Hepatic Dose Adjustments',
              icon: Icons.opacity_outlined,
              color: AppTheme.warningColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (form.hepaticDosing!.mildImpairment != null)
                    _RenalRow(
                      title: 'Mild Hepatic Impairment',
                      detail: form.hepaticDosing!.mildImpairment!,
                      badgeColor: AppTheme.successColor,
                    ),
                  if (form.hepaticDosing!.mildImpairment != null)
                    const SizedBox(height: AppTheme.spaceSm),
                  if (form.hepaticDosing!.moderateImpairment != null)
                    _RenalRow(
                      title: 'Moderate Hepatic Impairment',
                      detail: form.hepaticDosing!.moderateImpairment!,
                      badgeColor: AppTheme.warningColor,
                    ),
                  if (form.hepaticDosing!.moderateImpairment != null)
                    const SizedBox(height: AppTheme.spaceSm),
                  if (form.hepaticDosing!.severeImpairment != null)
                    _RenalRow(
                      title: 'Severe Hepatic Impairment',
                      detail: form.hepaticDosing!.severeImpairment!,
                      badgeColor: AppTheme.errorColor,
                    ),
                  if (form.hepaticDosing!.notes != null) ...[
                    const SizedBox(height: AppTheme.spaceMd),
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceMd),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: AppTheme.warningColor),
                          const SizedBox(width: AppTheme.spaceSm),
                          Expanded(
                            child: Text(
                              form.hepaticDosing!.notes!,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          _CollapsibleCard(
            title: 'Pregnancy & Lactation Safety',
            icon: Icons.family_restroom,
            color: AppTheme.obgynColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                      decoration: BoxDecoration(
                        color: _pregnancyColor(form.pregnancyInfo.category)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: Text(
                        'Pregnancy Cat ${form.pregnancyInfo.category}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _pregnancyColor(form.pregnancyInfo.category),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Expanded(
                      child: Text(
                        'Pregnancy',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  form.pregnancyInfo.summary,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const Divider(height: AppTheme.spaceXl),
                Row(
                  children: [
                    const Icon(Icons.water_drop,
                        size: 16, color: AppTheme.obgynColor),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      'Lactation & Breastfeeding',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  form.pregnancyInfo.lactation,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                if (form.pregnancyInfo.source != null) ...[
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    'Source: ${form.pregnancyInfo.source}',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          if (interactions.isNotEmpty) ...[
            _CollapsibleCard(
              title: 'Clinically Significant Interactions',
              icon: Icons.compare_arrows_outlined,
              color: AppTheme.errorColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < interactions.length; i++) ...[
                    _buildInteractionRow(interactions[i], theme, cs),
                    if (i < interactions.length - 1) const SizedBox(height: AppTheme.spaceMd),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          if ((drug.monitoring != null && drug.monitoring!.isNotEmpty) ||
              (form.monitoringRequirements != null &&
                  form.monitoringRequirements!.isNotEmpty)) ...[
            _CollapsibleCard(
              title: 'Monitoring Requirements',
              icon: Icons.monitor_heart_outlined,
              color: AppTheme.infoColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (drug.monitoring != null && drug.monitoring!.isNotEmpty) ...[
                    _miniRowLabel('Drug-level monitoring', AppTheme.infoColor),
                    const SizedBox(height: AppTheme.spaceXs),
                    ...drug.monitoring!.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.chevron_right,
                                size: 16, color: AppTheme.infoColor),
                            Expanded(
                              child: Text(
                                m,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (form.monitoringRequirements != null &&
                        form.monitoringRequirements!.isNotEmpty)
                      const SizedBox(height: AppTheme.spaceMd),
                  ],
                  if (form.monitoringRequirements != null &&
                      form.monitoringRequirements!.isNotEmpty) ...[
                    _miniRowLabel(
                        'By formulation & route', AppTheme.infoColor),
                    const SizedBox(height: AppTheme.spaceXs),
                    ...form.monitoringRequirements!.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.chevron_right,
                                size: 16, color: AppTheme.infoColor),
                            Expanded(
                              child: Text(
                                m,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          _CollapsibleCard(
            title: 'Contraindications & Adverse Effects',
            icon: Icons.warning_amber_rounded,
            color: AppTheme.warningColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contraindications:',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                ...form.contraindications.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('⛔ ', style: TextStyle(fontSize: 12)),
                        Expanded(
                          child: Text(
                            c,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceMd),
                if (drug.allergyClasses != null &&
                    drug.allergyClasses!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withAlpha(14),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border:
                          Border.all(color: AppTheme.errorColor.withAlpha(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cross-allergy classes:',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.errorColor,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Wrap(
                          spacing: AppTheme.spaceSm,
                          runSpacing: AppTheme.spaceXs,
                          children: drug.allergyClasses!
                              .map((ac) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.errorColor.withAlpha(22),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                    ),
                                    child: Text(
                                      ac,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.errorColor,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceMd),
                ],
                Text(
                  'Key Adverse Effects:',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warningColor,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                ...form.adverseEffects.map(
                  (ae) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('⚠️ ', style: TextStyle(fontSize: 12)),
                        Expanded(
                          child: Text(
                            ae,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          if (form.clinicalPearls.isNotEmpty) ...[
            _CollapsibleCard(
              title: 'Clinical Pearls & Administration Tips',
              icon: Icons.lightbulb_outline,
              color: AppTheme.accentTeal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: form.clinicalPearls
                    .map(
                      (pearl) => Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('💡 ', style: TextStyle(fontSize: 14)),
                            Expanded(
                              child: Text(
                                pearl,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: AppTheme.spaceMd),
          ],
          _buildPrescriptionChecklistCard(theme, cs),
          const SizedBox(height: AppTheme.spaceMd),
          ContentProvenancePanel(
            metadata: ContentCatalog.forDrug(drug),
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

  Widget _miniRowLabel(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: color,
      ),
    );
  }

  Widget _buildHighAlertBanner(ThemeData theme) {
    return HibirGlassSurface(
      radius: AppTheme.radiusLg,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
      accentColor: Theme.of(context).colorScheme.error,
      borderWidth: 1.5,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.dangerous_outlined,
              color: Colors.red, size: 22),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HIGH-ALERT MEDICATION',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.red.shade900,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Text(
                  'Independent double-check of dose, route, patient weight, infusion rate/dilution, and indication is required prior to prescribing and administration per local policy.',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red.shade900, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLasaCard(Drug drug, ThemeData theme, ColorScheme cs) {
    return HibirGlassSurface(
      radius: AppTheme.radiusLg,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
      accentColor: cs.tertiary,
      borderWidth: 1.3,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.compare_outlined,
              color: Colors.deepOrange, size: 22),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Look-Alike / Sound-Alike (LASA) Caution',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.deepOrange.shade900,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceXs),
                if (drug.lasaNote != null)
                  Text(
                    drug.lasaNote!,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.deepOrange.shade900, height: 1.4),
                  ),
                if (drug.lookAlikeSoundAlike != null &&
                    drug.lookAlikeSoundAlike!.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.spaceXs),
                  for (final pair in drug.lookAlikeSoundAlike!)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.deepOrange)),
                          Expanded(
                            child: Text(
                              pair,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.deepOrange.shade900,
                                  height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: AppTheme.spaceXs),
                Text(
                  'Confirm correct medicine against patient and product label; avoid verbal orders where possible.',
                  style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.deepOrange.shade900,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
      Drug drug, DosageForm form, ThemeData theme, ColorScheme cs) {
    final hasGeneric =
        drug.genericName != null &&
        drug.genericName!.toLowerCase() != drug.name.toLowerCase();
    return HibirGlassSurface(
      radius: AppTheme.radiusXl,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      accentColor: cs.primary,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        drug.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (hasGeneric) ...[
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          'Generic: ${drug.genericName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        drug.category,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        form.indications.join(', '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceSm),
                      if (drug.therapeuticClasses != null &&
                          drug.therapeuticClasses!.isNotEmpty)
                        Wrap(
                          spacing: AppTheme.spaceXs,
                          runSpacing: AppTheme.spaceXs,
                          children: drug.therapeuticClasses!
                              .map((tc) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                                    decoration: BoxDecoration(
                                      color: cs.tertiary.withAlpha(16),
                                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                    ),
                                    child: Text(
                                      tc,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: cs.tertiary,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
                  decoration: BoxDecoration(
                    color: _pregnancyColor(form.pregnancyInfo.category)
                        .withAlpha(25),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: _pregnancyColor(form.pregnancyInfo.category)
                          .withAlpha(120),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'FDA',
                        style: TextStyle(
                          fontSize: 9,
                          color: _pregnancyColor(form.pregnancyInfo.category),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        form.pregnancyInfo.category,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: _pregnancyColor(form.pregnancyInfo.category),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            if (drug.brandNames.isNotEmpty) ...[
              Text(
                'Common Brands in Ethiopia:',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Wrap(
                spacing: AppTheme.spaceSm,
                runSpacing: AppTheme.spaceXs,
                children: drug.brandNames
                    .map(
                      (brand) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: Text(
                          brand,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (drug.localStockNote != null) ...[
              const SizedBox(height: AppTheme.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: cs.secondary.withAlpha(12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 14, color: AppTheme.warningColor),
                    const SizedBox(width: AppTheme.spaceSm),
                    Expanded(
                      child: Text(
                        'Stock: ${drug.localStockNote!}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
  }

  Widget _buildFacilityCoverageCard(
      Drug drug, ThemeData theme, ColorScheme cs) {
    return _CollapsibleCard(
      title: 'Facility Formulary Coverage',
      icon: Icons.location_on_outlined,
      color: cs.secondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceSm,
            children: FacilityLevel.values.map((f) {
              final covered = drug.facilityLevels.contains(f);
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
                decoration: BoxDecoration(
                  color: covered
                      ? cs.secondary.withAlpha(18)
                      : Colors.grey.shade300.withAlpha(70),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(
                    color: covered
                        ? cs.secondary.withAlpha(80)
                        : Colors.grey.shade400.withAlpha(60),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      covered ? Icons.check_circle : Icons.block_outlined,
                      size: 13,
                      color: covered ? cs.secondary : Colors.grey.shade600,
                    ),
                    const SizedBox(width: AppTheme.spaceXs),
                    Text(
                      f.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: covered
                            ? cs.secondary
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    size: 16, color: Colors.blueGrey),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    coveredText(drug),
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String coveredText(Drug drug) {
    final total = FacilityLevel.values.length;
    final covered = drug.facilityLevels.length;
    if (covered == total) {
      return 'This medicine is part of the standard formulary at all facility levels. Confirm availability with your local pharmacy or supply officer prior to prescribing — stock-outs may occur.';
    }
    if (covered == 0) {
      return 'This medicine is not listed as formulary at any standard level — contact specialist pharmacist or committee for non-formulary approval.';
    }
    final list = drug.facilityLevels.map((f) => f.label).join(', ');
    return 'Available at: $list. Not listed at the remaining facility levels — confirm non-formulary approval and access pathway before prescribing outside listed levels.';
  }

  Widget _buildAntibioticStewardshipCard(
      AntibioticStewardshipInfo ab, ThemeData theme, ColorScheme cs) {
    final color = _awareColor(ab.awareCategory);
    return _CollapsibleCard(
      title: 'Antibiotic Stewardship (AWaRe)',
      icon: Icons.science_outlined,
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_awareIcon(ab.awareCategory), size: 16, color: color),
                const SizedBox(width: AppTheme.spaceXs),
                Text(
                  'AWaRe: ${ab.awareCategory.label}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            ab.awareCategory.description,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.45,
              color: cs.onSurface,
            ),
          ),
          if (ab.restrictedIndications != null &&
              ab.restrictedIndications!.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spaceMd),
            const _StewardshipSub(
              label: 'Restricted / Reserved Indications',
              icon: Icons.lock_outline,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            ...ab.restrictedIndications!.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.chevron_right,
                          size: 14, color: AppTheme.errorColor),
                      const SizedBox(width: AppTheme.spaceXs),
                      Expanded(
                        child: Text(
                          r,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          if (ab.spectrumOfActivity != null &&
              ab.spectrumOfActivity!.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spaceMd),
            const _StewardshipSub(
              label: 'Spectrum of Activity',
              icon: Icons.bubble_chart_outlined,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            ...ab.spectrumOfActivity!.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.chevron_right,
                          size: 14, color: AppTheme.infoColor),
                      const SizedBox(width: AppTheme.spaceXs),
                      Expanded(
                        child: Text(
                          r,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          if (ab.culturesToCollect != null &&
              ab.culturesToCollect!.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spaceMd),
            const _StewardshipSub(
              label: 'Cultures & Diagnostics to Collect BEFORE First Dose',
              icon: Icons.biotech_outlined,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            ...ab.culturesToCollect!.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spaceXs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.chevron_right,
                          size: 14, color: AppTheme.successColor),
                      const SizedBox(width: AppTheme.spaceXs),
                      Expanded(
                        child: Text(
                          r,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.4,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          if (ab.defaultReviewStopDays != null) ...[
            const SizedBox(height: AppTheme.spaceMd),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 14, color: AppTheme.warningColor),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Clinical review / automatic stop-date: ${ab.defaultReviewStopDays!}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (ab.stewardshipNotes != null) ...[
            const SizedBox(height: AppTheme.spaceMd),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.assignment_outlined,
                      size: 15, color: AppTheme.infoColor),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    child: Text(
                      ab.stewardshipNotes!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.45,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _awareIcon(AWaReCategory a) {
    switch (a) {
      case AWaReCategory.access:
        return Icons.verified_user_outlined;
      case AWaReCategory.watch:
        return Icons.visibility_outlined;
      case AWaReCategory.reserve:
        return Icons.lock_outline;
    }
  }

  Widget _buildFormulationSelector(
      Drug drug, ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.primary.withAlpha(10),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.primary.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medication_outlined,
                  size: 14, color: cs.primary),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Select Formulation / Strength',
                style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: cs.primary),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceSm,
            children: [
              for (int i = 0; i < drug.dosageForms.length; i++)
                _buildChoiceChip(drug.dosageForms[i], i, cs),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(DosageForm f, int i, ColorScheme cs) {
    final theme = Theme.of(context);
    final selected = _selectedFormIndex == i;
    return Material(
      color: selected ? cs.primary : cs.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        onTap: () => setState(() => _selectedFormIndex = i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant.withAlpha(60),
            ),
          ),
          child: Text(
            '${f.form} · ${f.strengths.first}',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? cs.onPrimary : cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInteractionRow(
      DrugInteraction d, ThemeData theme, ColorScheme cs) {
    final sc = _severityColor(d.severity);
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: sc.withAlpha(14),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: sc.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows, size: 14, color: sc),
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(
                child: Text(
                  d.agent,
                  style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: sc),
                ),
              ),
              if (d.severity != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                  decoration: BoxDecoration(
                    color: sc.withAlpha(25),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Text(
                    d.severity!.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: sc,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            d.effect,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
          ),
          if (d.management != null) ...[
            const SizedBox(height: AppTheme.spaceXs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.rule_outlined,
                    size: 13, color: AppTheme.successColor),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Management: ${d.management!}',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPrescriptionChecklistCard(ThemeData theme, ColorScheme cs) {
    return _CollapsibleCard(
      title: 'Prescription Writing Checklist',
      icon: Icons.edit_note_outlined,
      color: cs.tertiary,
      initiallyCollapsed: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: cs.tertiary.withAlpha(12),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.school_outlined,
                    size: 16, color: AppTheme.infoColor),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Learning aid for trainees: walk through every item before finalising a prescription. Tap to acknowledge each point.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          ...List.generate(
            PrescriptionChecklist.items.length,
            (i) {
              final item = PrescriptionChecklist.items[i];
              final done = _checklistTapped.contains(i);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    onTap: () {
                      setState(() {
                        if (done) {
                          _checklistTapped.remove(i);
                        } else {
                          _checklistTapped.add(i);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(AppTheme.spaceMd, AppTheme.spaceSm, AppTheme.spaceMd, AppTheme.spaceSm),
                      decoration: BoxDecoration(
                        color: done
                            ? AppTheme.successColor.withAlpha(14)
                            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(
                          color: done
                              ? AppTheme.successColor.withAlpha(60)
                              : cs.outlineVariant.withAlpha(50),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(right: AppTheme.spaceMd, top: 1),
                            decoration: BoxDecoration(
                              color: done
                                  ? AppTheme.successColor
                                  : Colors.transparent,
                              border: Border.all(
                                color: done
                                    ? AppTheme.successColor
                                    : cs.outline,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(AppTheme.spaceXs),
                            ),
                            child: done
                                ? const Icon(Icons.check,
                                    color: Colors.white, size: 14)
                                : null,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${i + 1}.  ${item['check']}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: done
                                        ? AppTheme.successColor
                                        : cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: AppTheme.spaceXs),
                                Text(
                                  item['detail']!,
                                  style:
                                      theme.textTheme.bodySmall?.copyWith(
                                    height: 1.35,
                                    color: done
                                        ? AppTheme.successColor
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spaceMd),
          _buildProgress(theme, cs),
        ],
      ),
    );
  }

  Widget _buildProgress(ThemeData theme, ColorScheme cs) {
    final total = PrescriptionChecklist.items.length;
    final progress = _checklistTapped.length / total;
    final done = _checklistTapped.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$done / $total reviewed',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            if (done == total)
              Row(
                children: [
                  const Icon(Icons.verified_outlined,
                      size: 14, color: AppTheme.successColor),
                  const SizedBox(width: AppTheme.spaceXs),
                  Text(
                    'All points reviewed',
                    style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.successColor),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: cs.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              done == total ? AppTheme.successColor : cs.tertiary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExtraDoseInfo extends StatelessWidget {
  final String label;
  final String value;
  const _ExtraDoseInfo(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: AppTheme.spaceLg, top: AppTheme.spaceXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StewardshipSub extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StewardshipSub({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.infoColor),
        const SizedBox(width: AppTheme.spaceSm),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.onSurface),
          ),
        ),
      ],
    );
  }
}

// ── Supporting Widget Helpers ────────────────────────────────────────────────

class _CollapsibleCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;
  final bool initiallyCollapsed;

  const _CollapsibleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
    this.initiallyCollapsed = true,
  });

  @override
  State<_CollapsibleCard> createState() => _CollapsibleCardState();
}

class _CollapsibleCardState extends State<_CollapsibleCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = !widget.initiallyCollapsed;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HibirGlassSurface(
      radius: AppTheme.radiusXl,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      accentColor: widget.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spaceLg,
              vertical: AppTheme.spaceSm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    expanded: _expanded,
                    label: '${widget.title} section',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTheme.spaceSm,
                        ),
                        child: Row(
                          children: [
                            Icon(widget.icon, size: 20, color: widget.color),
                            const SizedBox(width: AppTheme.spaceMd),
                            Expanded(
                              child: Text(
                                widget.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: widget.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                HibirGlassActionButton(
                  label: _expanded
                      ? 'Collapse ${widget.title}'
                      : 'Expand ${widget.title}',
                  tooltip: _expanded
                      ? 'Collapse ${widget.title}'
                      : 'Expand ${widget.title}',
                  icon: Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                  ),
                  width: 48,
                  height: 48,
                  iconSize: 22,
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
              ],
            ),
          ),
          if (_expanded)
            Divider(height: 1, color: widget.color.withValues(alpha: 0.2)),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    child: widget.child,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _DoseRow extends StatelessWidget {
  final String label;
  final String doseText;
  final List<Widget> extras;
  final Color color;

  const _DoseRow({
    required this.label,
    required this.doseText,
    required this.color,
    this.extras = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceXs),
        Padding(
          padding: const EdgeInsets.only(left: AppTheme.spaceLg),
          child: Text(
            doseText,
            style: theme.textTheme.bodySmall
                ?.copyWith(height: 1.4, fontWeight: FontWeight.w600),
          ),
        ),
        ...extras,
      ],
    );
  }
}

class _RenalRow extends StatelessWidget {
  final String title;
  final String detail;
  final Color badgeColor;

  const _RenalRow({
    required this.title,
    required this.detail,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(16),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: badgeColor.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            detail,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
          ),
        ],
      ),
    );
  }
}
