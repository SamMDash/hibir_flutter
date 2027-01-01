import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';

class EgfrCrclCalculator extends StatefulWidget {
  const EgfrCrclCalculator({super.key});

  @override
  State<EgfrCrclCalculator> createState() => _EgfrCrclCalculatorState();
}

class _EgfrCrclCalculatorState extends State<EgfrCrclCalculator> {
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _scrController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();

  bool isFemale = false;
  bool isMicromol = false; // false = mg/dL, true = µmol/L

  double? egfr;
  double? crcl;

  void _calculate() {
    final age = double.tryParse(_ageController.text.trim());
    var scr = double.tryParse(_scrController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    if (age == null || scr == null || age <= 0 || scr <= 0) {
      setState(() {
        egfr = null;
        crcl = null;
      });
      return;
    }

    // Convert µmol/L to mg/dL if needed (1 mg/dL = 88.4 µmol/L)
    final scrMgDl = isMicromol ? (scr / 88.4) : scr;

    // 1. CKD-EPI 2021 Equation (without race)
    double calculatedEgfr;
    if (isFemale) {
      final kappa = 0.7;
      final alpha = -0.241;
      final minScr = math.min(scrMgDl / kappa, 1.0);
      final maxScr = math.max(scrMgDl / kappa, 1.0);
      calculatedEgfr = 142 *
          math.pow(minScr, alpha) *
          math.pow(maxScr, -1.200) *
          math.pow(0.9938, age) *
          1.012;
    } else {
      final kappa = 0.9;
      final alpha = -0.302;
      final minScr = math.min(scrMgDl / kappa, 1.0);
      final maxScr = math.max(scrMgDl / kappa, 1.0);
      calculatedEgfr = (142 *
          math.pow(minScr, alpha) *
          math.pow(maxScr, -1.200) *
          math.pow(0.9938, age)).toDouble();
    }

    // 2. Cockcroft-Gault Creatinine Clearance (mL/min)
    double? calculatedCrcl;
    if (weight != null && weight > 0) {
      calculatedCrcl = ((140 - age) * weight) / (72 * scrMgDl);
      if (isFemale) {
        calculatedCrcl *= 0.85;
      }
    }

    setState(() {
      egfr = calculatedEgfr;
      crcl = calculatedCrcl;
    });
  }

  void _reset() {
    setState(() {
      _ageController.clear();
      _scrController.clear();
      _weightController.clear();
      egfr = null;
      crcl = null;
    });
  }

  String getCkdStage(double value) {
    if (value >= 90) return 'Stage 1 (Normal or High GFR)';
    if (value >= 60) return 'Stage 2 (Mildly Decreased)';
    if (value >= 45) return 'Stage 3a (Mild to Moderately Decreased)';
    if (value >= 30) return 'Stage 3b (Moderately to Severely Decreased)';
    if (value >= 15) return 'Stage 4 (Severely Decreased)';
    return 'Stage 5 (Kidney Failure / End-Stage Renal Disease)';
  }

  Color getStageColor(double value) {
    if (value >= 60) return AppTheme.successColor;
    if (value >= 30) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  @override
  void dispose() {
    _ageController.dispose();
    _scrController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.medicineColor;
    final isDark = theme.brightness == Brightness.dark;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.medicineColor,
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
                    onPressed: _reset,
                    tooltip: 'Reset form',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'eGFR & CrCl Calculator',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: HibirHeaderBackdrop(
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
                                '🩺 Internal Medicine • Nephrology',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'CKD-EPI 2021 eGFR, Cockcroft-Gault & Renal Drug Dosing',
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
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Patient Parameters',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                        Wrap(
                          spacing: AppTheme.spaceSm,
                          runSpacing: AppTheme.spaceSm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Biological Sex: ', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(width: AppTheme.spaceSm),
                            HibirGlassSurface(
                              padding: const EdgeInsets.all(4),
                              radius: 20,
                              child: SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: false, label: Text('Male'), icon: Icon(Icons.male, size: 16)),
                                  ButtonSegment(value: true, label: Text('Female'), icon: Icon(Icons.female, size: 16)),
                                ],
                                selected: {isFemale},
                                onSelectionChanged: (s) {
                                  setState(() => isFemale = s.first);
                                  _calculate();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _ageController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  filled: true,
                                  labelText: 'Age (Years) *',
                                  hintText: 'e.g., 55',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                onChanged: (_) => _calculate(),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spaceMd),
                            Expanded(
                              child: TextField(
                                controller: _weightController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  filled: true,
                                  labelText: 'Weight (kg)',
                                  hintText: 'e.g., 68',
                                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                                ),
                                onChanged: (_) => _calculate(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceLg),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _scrController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: isMicromol ? 'Creatinine (µmol/L) *' : 'Creatinine (mg/dL) *',
                                  hintText: isMicromol ? 'e.g., 120' : 'e.g., 1.4',
                                  prefixIcon: const Icon(Icons.science_outlined),
                                ),
                                onChanged: (_) => _calculate(),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            HibirGlassSurface(
                              padding: const EdgeInsets.all(4),
                              radius: 18,
                              child: ChoiceChip(
                                label: Text(isMicromol ? 'µmol/L' : 'mg/dL'),
                                selected: true,
                                onSelected: (_) {
                                  setState(() {
                                    isMicromol = !isMicromol;
                                  });
                                  _calculate();
                                },
                              ),
                            ),
                          ],
                        ),
                        if (egfr != null) ...[
                          const SizedBox(height: AppTheme.spaceLg),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(
                            color: getStageColor(egfr!).withValues(alpha: 0.35),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              getStageColor(egfr!).withValues(alpha: 0.12),
                              getStageColor(egfr!).withValues(alpha: 0.04),
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(AppTheme.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.assessment, color: getStageColor(egfr!), size: 26),
                              const SizedBox(width: AppTheme.spaceMd),
                              Text(
                                'Renal Function Assessment',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: getStageColor(egfr!),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('eGFR (CKD-EPI 2021):', style: TextStyle(fontSize: 12)),
                                    const SizedBox(height: AppTheme.spaceXs),
                                    Text(
                                      egfr!.toStringAsFixed(1),
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: getStageColor(egfr!),
                                      ),
                                    ),
                                    const Text('mL/min/1.73 m²', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                  ],
                                ),
                              ),
                              if (crcl != null) ...[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('CrCl (Cockcroft-Gault):', style: TextStyle(fontSize: 12)),
                                      const SizedBox(height: AppTheme.spaceXs),
                                      Text(
                                        crcl!.toStringAsFixed(1),
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          color: getStageColor(crcl!),
                                        ),
                                      ),
                                      const Text('mL/min (drug dosing)', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppTheme.spaceMd),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
                            decoration: BoxDecoration(
                              color: getStageColor(egfr!).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: Text(
                              getCkdStage(egfr!),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: getStageColor(egfr!),
                              ),
                            ),
                          ),
                          const Divider(height: AppTheme.spaceXl),
                          _buildRenalDosingGuide(context, crcl ?? egfr!),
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

  Widget _buildRenalDosingGuide(BuildContext context, double clearance) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medication_outlined, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              'Ethiopian STG Renal Drug Adjustments (${clearance.toStringAsFixed(0)} mL/min):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: theme.colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDrugAdjustmentRow(
                drug: 'Ciprofloxacin',
                recommendation: clearance < 30
                    ? 'Dose: 250–500 mg PO/IV every 18–24 hours (prolong interval)'
                    : (clearance < 50 ? 'Dose: 250–500 mg PO/IV every 12 hours' : 'Normal dosage (500 mg q12h)'),
                isAlert: clearance < 30,
              ),
              _buildDrugAdjustmentRow(
                drug: 'Gentamicin',
                recommendation: clearance < 30
                    ? 'Extend interval to every 48 hours or dose per therapeutic drug levels'
                    : (clearance < 50 ? 'Extend interval to every 24–36 hours' : 'Standard 5–7 mg/kg once daily'),
                isAlert: clearance < 50,
              ),
              _buildDrugAdjustmentRow(
                drug: 'Metformin',
                recommendation: clearance < 30
                    ? 'CONTRAINDICATED: High risk of fatal lactic acidosis!'
                    : (clearance < 45 ? 'Max 1000 mg/day; monitor eGFR every 3 months' : 'Normal dosing safe'),
                isAlert: clearance < 45,
              ),
              _buildDrugAdjustmentRow(
                drug: 'Tenofovir Disoproxil (TDF)',
                recommendation: clearance < 50
                    ? 'Reduce frequency to 300 mg every 48 hours (or switch to Abacavir/AZT)'
                    : 'Standard 300 mg once daily',
                isAlert: clearance < 50,
              ),
              _buildDrugAdjustmentRow(
                drug: 'Enoxaparin (LMWH)',
                recommendation: clearance < 30
                    ? 'Reduce therapeutic dose to 1 mg/kg once daily (or switch to UFH)'
                    : 'Standard 1 mg/kg q12h or 1.5 mg/kg once daily',
                isAlert: clearance < 30,
              ),
              _buildDrugAdjustmentRow(
                drug: 'Ceftriaxone',
                recommendation: 'No dose adjustment required (dual biliary/renal clearance) up to 2 g/day.',
                isAlert: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDrugAdjustmentRow({
    required String drug,
    required String recommendation,
    required bool isAlert,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            drug,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: isAlert ? AppTheme.errorColor : null,
            ),
          ),
          Text(
            recommendation,
            style: TextStyle(
              fontSize: 12,
              height: 1.3,
              color: isAlert ? AppTheme.errorColor : null,
            ),
          ),
        ],
      ),
    );
  }
}
