import 'package:flutter/material.dart';
import '../../constants/theme.dart';
import '../../models/drug_model.dart';
import "../../data/content_catalog.dart";
import "../../widgets/content_provenance_panel.dart";

class DrugDetailScreen extends StatefulWidget {
  final Drug drug;

  const DrugDetailScreen({super.key, required this.drug});

  @override
  State<DrugDetailScreen> createState() => _DrugDetailScreenState();
}

class _DrugDetailScreenState extends State<DrugDetailScreen> {
  final TextEditingController _weightController = TextEditingController();
  int _selectedFormIndex = 0;
  Set<int> _checklistTapped = <int>{};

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

  Color _awareBg(AWaReCategory a) {
    switch (a) {
      case AWaReCategory.access:
        return Colors.green.shade50;
      case AWaReCategory.watch:
        return Colors.amber.shade50;
      case AWaReCategory.reserve:
        return Colors.red.shade50;
    }
  }

  Color _awareFg(AWaReCategory a) {
    switch (a) {
      case AWaReCategory.access:
        return Colors.green.shade800;
      case AWaReCategory.watch:
        return Colors.amber.shade800;
      case AWaReCategory.reserve:
        return Colors.red.shade800;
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
    final abInfo = drug.antibioticInfo;
    final interactions = drug.interactions ?? const [];
    final hasLasa = drug.lasaNote != null ||
        (drug.lookAlikeSoundAlike != null &&
            drug.lookAlikeSoundAlike!.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(drug.name),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (drug.isHighAlert) _buildHighAlertBanner(theme),
          if (drug.isHighAlert) const SizedBox(height: 10),
          _buildHeaderCard(drug, form, theme, cs),
          const SizedBox(height: 12),
          if (hasLasa) ...[
            _buildLasaCard(drug, theme, cs),
            const SizedBox(height: 12),
          ],
          ContentProvenancePanel(
            metadata: ContentCatalog.forDrug(drug),
          ),
          const SizedBox(height: 12),
          _buildFacilityCoverageCard(drug, theme, cs),
          const SizedBox(height: 12),
          if (abInfo != null) ...[
            _buildAntibioticStewardshipCard(abInfo, theme, cs),
            const SizedBox(height: 12),
          ],
          if (drug.dosageForms.length > 1)
            _buildFormulationSelector(drug, theme, cs),
          if (drug.dosageForms.length > 1) const SizedBox(height: 12),
          _CollapsibleCard(
            title: 'Formulations & Routes',
            icon: Icons.inventory_2_outlined,
            color: cs.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _miniRowLabel('Form', cs.primary),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    form.form,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
                const SizedBox(height: 8),
                _miniRowLabel('Strengths', cs.primary),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: form.strengths
                        .map((s) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: cs.primary.withAlpha(14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: cs.primary,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8),
                _miniRowLabel('Administration Routes', cs.primary),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: form.routes
                        .map((r) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: cs.secondary.withAlpha(14),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: cs.secondary.withAlpha(50)),
                              ),
                              child: Text(
                                r.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: cs.secondary,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                if (form.dilutionReconstitution != null) ...[
                  const SizedBox(height: 10),
                  _miniRowLabel('Dilution / Reconstitution', cs.primary),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      form.dilutionReconstitution!,
                      style:
                          theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ),
                ],
                if (form.infusionRate != null) ...[
                  const SizedBox(height: 10),
                  _miniRowLabel('Infusion Rate', cs.primary),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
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
          const SizedBox(height: 12),
          _CollapsibleCard(
            title: 'Indications',
            icon: Icons.list_alt_outlined,
            color: cs.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: form.indications
                  .map(
                    (ind) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.double_arrow,
                              size: 14, color: cs.primary),
                          const SizedBox(width: 6),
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
          const SizedBox(height: 12),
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
                const Divider(height: 24),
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
                if (form.frequency != null || form.duration != null) ...[
                  const Divider(height: 24),
                  if (form.frequency != null)
                    _ExtraDoseInfo('Course frequency:', form.frequency!),
                  if (form.duration != null)
                    _ExtraDoseInfo('Course duration:', form.duration!),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                const SizedBox(height: 8),
                _RenalRow(
                  title: 'CrCl 10–50 mL/min (Moderate Impairment)',
                  detail: form.renalDosing.crcl10to50,
                  badgeColor: AppTheme.warningColor,
                ),
                const SizedBox(height: 8),
                _RenalRow(
                  title: 'CrCl < 10 mL/min (Severe / ESRD)',
                  detail: form.renalDosing.crclUnder10,
                  badgeColor: AppTheme.errorColor,
                ),
                if (form.renalDosing.dialysisNotes != null) ...[
                  const SizedBox(height: 8),
                  _RenalRow(
                    title: 'Hemodialysis Notes',
                    detail: form.renalDosing.dialysisNotes!,
                    badgeColor: Colors.blueGrey,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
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
                    const SizedBox(height: 8),
                  if (form.hepaticDosing!.moderateImpairment != null)
                    _RenalRow(
                      title: 'Moderate Hepatic Impairment',
                      detail: form.hepaticDosing!.moderateImpairment!,
                      badgeColor: AppTheme.warningColor,
                    ),
                  if (form.hepaticDosing!.moderateImpairment != null)
                    const SizedBox(height: 8),
                  if (form.hepaticDosing!.severeImpairment != null)
                    _RenalRow(
                      title: 'Severe Hepatic Impairment',
                      detail: form.hepaticDosing!.severeImpairment!,
                      badgeColor: AppTheme.errorColor,
                    ),
                  if (form.hepaticDosing!.notes != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: AppTheme.warningColor),
                          const SizedBox(width: 8),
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
            const SizedBox(height: 12),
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
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _pregnancyColor(form.pregnancyInfo.category)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Pregnancy Cat ${form.pregnancyInfo.category}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _pregnancyColor(form.pregnancyInfo.category),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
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
                const SizedBox(height: 6),
                Text(
                  form.pregnancyInfo.summary,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(Icons.water_drop,
                        size: 16, color: AppTheme.obgynColor),
                    const SizedBox(width: 6),
                    Text(
                      'Lactation & Breastfeeding',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  form.pregnancyInfo.lactation,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                if (form.pregnancyInfo.source != null) ...[
                  const SizedBox(height: 8),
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
          const SizedBox(height: 12),
          if (interactions.isNotEmpty) ...[
            _CollapsibleCard(
              title: 'Clinically Significant Interactions',
              icon: Icons.compare_arrows_outlined,
              color: AppTheme.errorColor,
              initiallyCollapsed: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < interactions.length; i++) ...[
                    _buildInteractionRow(interactions[i], theme, cs),
                    if (i < interactions.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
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
                    const SizedBox(height: 4),
                    ...drug.monitoring!.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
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
                      const SizedBox(height: 10),
                  ],
                  if (form.monitoringRequirements != null &&
                      form.monitoringRequirements!.isNotEmpty) ...[
                    _miniRowLabel(
                        'By formulation & route', AppTheme.infoColor),
                    const SizedBox(height: 4),
                    ...form.monitoringRequirements!.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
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
            const SizedBox(height: 12),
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
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(height: 6),
                ...form.contraindications.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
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
                const SizedBox(height: 12),
                if (drug.allergyClasses != null &&
                    drug.allergyClasses!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withAlpha(14),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: AppTheme.errorColor.withAlpha(40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cross-allergy classes:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.errorColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: drug.allergyClasses!
                              .map((ac) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color:
                                          AppTheme.errorColor.withAlpha(22),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      ac,
                                      style: TextStyle(
                                        fontSize: 11,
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
                  const SizedBox(height: 12),
                ],
                Text(
                  'Key Adverse Effects:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warningColor,
                  ),
                ),
                const SizedBox(height: 6),
                ...form.adverseEffects.map(
                  (ae) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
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
          const SizedBox(height: 12),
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
                        padding: const EdgeInsets.only(bottom: 6),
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
            const SizedBox(height: 12),
          ],
          _buildPrescriptionChecklistCard(theme, cs),
        ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade300, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.dangerous_outlined,
              color: Colors.red, size: 22),
          const SizedBox(width: 10),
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
                const SizedBox(height: 3),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.deepOrange.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.deepOrange.shade300, width: 1.1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.compare_outlined,
              color: Colors.deepOrange, size: 22),
          const SizedBox(width: 10),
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
                const SizedBox(height: 5),
                if (drug.lasaNote != null)
                  Text(
                    drug.lasaNote!,
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.deepOrange.shade900, height: 1.4),
                  ),
                if (drug.lookAlikeSoundAlike != null &&
                    drug.lookAlikeSoundAlike!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  for (final pair in drug.lookAlikeSoundAlike!)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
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
                const SizedBox(height: 4),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary.withAlpha(25), cs.surface],
          ),
        ),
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
                          fontSize: 20,
                        ),
                      ),
                      if (hasGeneric) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Generic: ${drug.genericName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        drug.category,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        form.indications.join(', '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (drug.therapeuticClasses != null &&
                          drug.therapeuticClasses!.isNotEmpty)
                        Wrap(
                          spacing: 5,
                          runSpacing: 3,
                          children: drug.therapeuticClasses!
                              .map((tc) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: cs.tertiary.withAlpha(16),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      tc,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: cs.tertiary,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _pregnancyColor(form.pregnancyInfo.category)
                        .withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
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
            const SizedBox(height: 12),
            if (drug.brandNames.isNotEmpty) ...[
              Text(
                'Common Brands in Ethiopia:',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: drug.brandNames
                    .map(
                      (brand) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          brand,
                          style: TextStyle(
                            fontSize: 11,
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
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.secondary.withAlpha(12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 14, color: AppTheme.warningColor),
                    const SizedBox(width: 6),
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
            spacing: 6,
            runSpacing: 6,
            children: FacilityLevel.values.map((f) {
              final covered = drug.facilityLevels.contains(f);
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: covered
                      ? cs.secondary.withAlpha(18)
                      : Colors.grey.shade300.withAlpha(70),
                  borderRadius: BorderRadius.circular(8),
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
                    const SizedBox(width: 5),
                    Text(
                      f.label,
                      style: TextStyle(
                        fontSize: 11.5,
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
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    size: 16, color: Colors.blueGrey),
                const SizedBox(width: 8),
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
    final bg = _awareBg(ab.awareCategory);
    final fg = _awareFg(ab.awareCategory);
    return _CollapsibleCard(
      title: 'Antibiotic Stewardship (AWaRe)',
      icon: Icons.science_outlined,
      color: fg,
      initiallyCollapsed: false,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: fg.withAlpha(60)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: fg.withAlpha(18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_awareIcon(ab.awareCategory), size: 14, color: fg),
                      const SizedBox(width: 4),
                      Text(
                        'AWaRe: ${ab.awareCategory.label}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: fg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ab.awareCategory.description,
              style:
                  theme.textTheme.bodySmall?.copyWith(height: 1.4, color: fg),
            ),
            if (ab.restrictedIndications != null &&
                ab.restrictedIndications!.isNotEmpty) ...[
              const SizedBox(height: 10),
              const _StewardshipSub(
                label: 'Restricted / Reserved Indications',
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: 4),
              ...ab.restrictedIndications!.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chevron_right,
                            size: 14, color: AppTheme.errorColor),
                        Expanded(
                          child: Text(
                            r,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            if (ab.spectrumOfActivity != null &&
                ab.spectrumOfActivity!.isNotEmpty) ...[
              const SizedBox(height: 10),
              const _StewardshipSub(
                label: 'Spectrum of Activity',
                icon: Icons.bubble_chart_outlined,
              ),
              const SizedBox(height: 4),
              ...ab.spectrumOfActivity!.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chevron_right,
                            size: 14, color: AppTheme.infoColor),
                        Expanded(
                          child: Text(
                            r,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            if (ab.culturesToCollect != null &&
                ab.culturesToCollect!.isNotEmpty) ...[
              const SizedBox(height: 10),
              const _StewardshipSub(
                label: 'Cultures & Diagnostics to Collect BEFORE First Dose',
                icon: Icons.biotech_outlined,
              ),
              const SizedBox(height: 4),
              ...ab.culturesToCollect!.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chevron_right,
                            size: 14, color: AppTheme.successColor),
                        Expanded(
                          child: Text(
                            r,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
            if (ab.defaultReviewStopDays != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 14, color: AppTheme.warningColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Clinical review / automatic stop-date: ${ab.defaultReviewStopDays!}',
                      style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                          color: Colors.brown.shade800),
                    ),
                  ),
                ],
              ),
            ],
            if (ab.stewardshipNotes != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: fg.withAlpha(40)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.assignment_outlined,
                        size: 15, color: AppTheme.infoColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ab.stewardshipNotes!,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.primary.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.primary.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.medication_outlined,
                  size: 14, color: cs.primary),
              const SizedBox(width: 6),
              Text(
                'Select Formulation / Strength',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: cs.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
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
    final selected = _selectedFormIndex == i;
    return Material(
      color: selected ? cs.primary : cs.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _selectedFormIndex = i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant.withAlpha(60),
            ),
          ),
          child: Text(
            '${f.form} · ${f.strengths.first}',
            style: TextStyle(
              fontSize: 11,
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: sc.withAlpha(14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sc.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows, size: 14, color: sc),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  d.agent,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: sc),
                ),
              ),
              if (d.severity != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: sc.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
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
          const SizedBox(height: 4),
          Text(
            d.effect,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
          ),
          if (d.management != null) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.rule_outlined,
                    size: 13, color: AppTheme.successColor),
                const SizedBox(width: 6),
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.tertiary.withAlpha(12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.school_outlined,
                    size: 16, color: AppTheme.infoColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Learning aid for trainees: walk through every item before finalising a prescription. Tap to acknowledge each point.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(
            PrescriptionChecklist.items.length,
            (i) {
              final item = PrescriptionChecklist.items[i];
              final done = _checklistTapped.contains(i);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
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
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      decoration: BoxDecoration(
                        color: done
                            ? AppTheme.successColor.withAlpha(14)
                            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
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
                            margin: const EdgeInsets.only(right: 10, top: 1),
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
                              borderRadius: BorderRadius.circular(4),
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
                                const SizedBox(height: 2),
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
          const SizedBox(height: 10),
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
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
              ),
            ),
            if (done == total)
              Row(
                children: [
                  const Icon(Icons.verified_outlined,
                      size: 14, color: AppTheme.successColor),
                  const SizedBox(width: 4),
                  Text(
                    'All points reviewed',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.successColor),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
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
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.black54,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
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
    return Row(
      children: [
        Icon(icon, size: 14, color: AppTheme.infoColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Colors.black87),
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
    this.initiallyCollapsed = false,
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: widget.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: widget.color,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: theme.colorScheme.outlineVariant,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: widget.color.withAlpha(50)),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.all(16),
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
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 16),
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: badgeColor.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detail,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.3),
          ),
        ],
      ),
    );
  }
}
