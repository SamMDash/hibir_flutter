import 'package:flutter/material.dart';
import '../../constants/theme.dart';
import '../../models/drug_model.dart';
import "../../data/content_catalog.dart";
import "../../widgets/content_provenance_panel.dart";

/// Detailed clinical view for an Ethiopian Essential Medicine.
/// Includes interactive weight-based pediatric dosing & liquid suspension converter,
/// adult dosing, renal adjustments, pregnancy & lactation ratings, and clinical pearls.
class DrugDetailScreen extends StatefulWidget {
  final DrugItem drug;

  const DrugDetailScreen({super.key, required this.drug});

  @override
  State<DrugDetailScreen> createState() => _DrugDetailScreenState();
}

class _DrugDetailScreenState extends State<DrugDetailScreen> {
  final TextEditingController _weightController = TextEditingController();
  double? _patientWeight;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Color _categoryColor() {
    switch (widget.drug.category) {
      case DrugCategory.antimicrobial:
        return AppTheme.accentTeal;
      case DrugCategory.antimalarial:
        return AppTheme.warningColor;
      case DrugCategory.cardiovascular:
        return AppTheme.errorColor;
      case DrugCategory.emergencyNeuro:
        return AppTheme.accentOrange;
      case DrugCategory.endocrine:
        return AppTheme.medicineColor;
      case DrugCategory.gastrointestinal:
        return Colors.brown;
      case DrugCategory.respiratory:
        return Colors.indigo;
      case DrugCategory.obgyn:
        return AppTheme.obgynColor;
      case DrugCategory.analgesic:
        return AppTheme.pediatricsColor;
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = _categoryColor();
    final drug = widget.drug;

    return Scaffold(
      appBar: AppBar(
        title: Text(drug.genericName),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ── Header Card ──────────────────────────────────────────────────
          Card(
            clipBehavior: Clip.antiAlias,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withAlpha(25), cs.surface],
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
                              drug.genericName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              drug.indications,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Pregnancy pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _pregnancyColor(drug.pregnancyCategory)
                              .withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _pregnancyColor(drug.pregnancyCategory)
                                .withAlpha(120),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'FDA',
                              style: TextStyle(
                                fontSize: 9,
                                color: _pregnancyColor(drug.pregnancyCategory),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              drug.pregnancyCategory,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: _pregnancyColor(drug.pregnancyCategory),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Ethiopian commercial brand tags
                  if (drug.ethiopianBrandNames.isNotEmpty) ...[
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
                      children: drug.ethiopianBrandNames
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ContentProvenancePanel(
            metadata: ContentCatalog.forDrug(drug),
          ),
          const SizedBox(height: 12),

          // ── Formulations Available ───────────────────────────────────────
          _CollapsibleCard(
            title: 'Formulations Available in Ethiopia',
            icon: Icons.inventory_2_outlined,
            color: color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: drug.dosageForms
                  .map(
                    (form) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ',
                              style: TextStyle(color: color, fontSize: 14)),
                          Expanded(
                            child: Text(
                              form,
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

          // ── Dosing Section ───────────────────────────────────────────────
          _CollapsibleCard(
            title: 'Dosing & Administration',
            icon: Icons.medication_outlined,
            color: color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DoseRow(
                  label: 'Adult Dose',
                  doseText: drug.adultDose,
                  color: color,
                ),
                const Divider(height: 20),
                _DoseRow(
                  label: 'Pediatric Dose',
                  doseText: drug.pediatricDose,
                  color: AppTheme.pediatricsColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Interactive Pediatric Suspension Converter ───────────────────
          if (drug.pediatricDosePerKg != null &&
              drug.availableSuspensions.isNotEmpty) ...[
            _buildInteractiveSuspensionCalculator(theme, color),
            const SizedBox(height: 12),
          ],

          // ── Renal Dose Adjustments ───────────────────────────────────────
          _CollapsibleCard(
            title: 'Renal Dose Adjustments',
            icon: Icons.water_drop_outlined,
            color: AppTheme.medicineColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RenalRow(
                  title: 'CrCl > 50 mL/min (Normal / Mild)',
                  detail: drug.renalDosing.crclOver50,
                  badgeColor: AppTheme.successColor,
                ),
                const SizedBox(height: 8),
                _RenalRow(
                  title: 'CrCl 10–50 mL/min (Moderate Impairment)',
                  detail: drug.renalDosing.crcl10to50,
                  badgeColor: AppTheme.warningColor,
                ),
                const SizedBox(height: 8),
                _RenalRow(
                  title: 'CrCl < 10 mL/min (Severe / ESRD)',
                  detail: drug.renalDosing.crclUnder10,
                  badgeColor: AppTheme.errorColor,
                ),
                if (drug.renalDosing.dialysisNotes != null) ...[
                  const SizedBox(height: 8),
                  _RenalRow(
                    title: 'Hemodialysis Notes',
                    detail: drug.renalDosing.dialysisNotes!,
                    badgeColor: Colors.blueGrey,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Pregnancy & Lactation ────────────────────────────────────────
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
                        color: _pregnancyColor(drug.pregnancyCategory)
                            .withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Category ${drug.pregnancyCategory}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _pregnancyColor(drug.pregnancyCategory),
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
                  drug.pregnancySummary,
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
                  drug.lactationSummary,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Warnings & Adverse Effects ───────────────────────────────────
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
                ...drug.contraindications.map(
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
                Text(
                  'Key Adverse Effects:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warningColor,
                  ),
                ),
                const SizedBox(height: 6),
                ...drug.adverseEffects.map(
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

          // ── Clinical Pearls ──────────────────────────────────────────────
          if (drug.clinicalPearls.isNotEmpty) ...[
            _CollapsibleCard(
              title: 'Clinical Pearls & Administration Tips',
              icon: Icons.lightbulb_outline,
              color: AppTheme.accentTeal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: drug.clinicalPearls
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
          ],
        ],
      ),
    );
  }

  // ── Interactive Suspension Calculator Widget ─────────────────────────────

  Widget _buildInteractiveSuspensionCalculator(
      ThemeData theme, Color categoryColor) {
    final drug = widget.drug;
    final perKg = drug.pediatricDosePerKg!;
    final divided = drug.dividedDoses ?? 1;

    double? totalDailyMg;
    double? perDoseMg;

    if (_patientWeight != null && _patientWeight! > 0) {
      if (drug.isDosePerKgPerDay) {
        totalDailyMg = perKg * _patientWeight!;
        if (drug.pediatricMaxDailyMg != null &&
            totalDailyMg > drug.pediatricMaxDailyMg!) {
          totalDailyMg = drug.pediatricMaxDailyMg!;
        }
        perDoseMg = totalDailyMg / divided;
      } else {
        perDoseMg = perKg * _patientWeight!;
        totalDailyMg = perDoseMg * divided;
        if (drug.pediatricMaxDailyMg != null &&
            totalDailyMg > drug.pediatricMaxDailyMg!) {
          totalDailyMg = drug.pediatricMaxDailyMg!;
          perDoseMg = totalDailyMg / divided;
        }
      }
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.pediatricsColor.withAlpha(100)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calculate, color: AppTheme.pediatricsColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pediatric Liquid Suspension Calculator',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.pediatricsColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Enter patient weight to automatically calculate required liquid dose (mL) for available Ethiopian formulations.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Weight Input
            TextField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Child Weight (kg)',
                hintText: 'e.g., 12.5',
                prefixIcon: const Icon(Icons.scale),
                suffixText: 'kg',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (v) {
                setState(() {
                  _patientWeight = double.tryParse(v);
                });
              },
            ),

            if (perDoseMg != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.pediatricsColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Calculated Dose:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.pediatricsColor,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${perDoseMg.toStringAsFixed(1)} mg per dose',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppTheme.pediatricsColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Total: ${totalDailyMg!.toStringAsFixed(1)} mg/day (divided into $divided doses)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Divider(height: 16),
                    Text(
                      'Dispensing Volume by Available Strength:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...drug.availableSuspensions.map((susp) {
                      final ml = susp.calculateMl(perDoseMg!);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_right,
                                size: 18, color: AppTheme.pediatricsColor),
                            Expanded(
                              child: Text(
                                susp.label,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.pediatricsColor.withAlpha(35),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${ml.toStringAsFixed(1)} mL per dose',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppTheme.pediatricsColor,
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}

// ── Supporting Widget Helpers ────────────────────────────────────────────────

class _CollapsibleCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget child;

  const _CollapsibleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.child,
  });

  @override
  State<_CollapsibleCard> createState() => _CollapsibleCardState();
}

class _CollapsibleCardState extends State<_CollapsibleCard> {
  bool _expanded = true;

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
  final Color color;

  const _DoseRow({
    required this.label,
    required this.doseText,
    required this.color,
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
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
        ),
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
