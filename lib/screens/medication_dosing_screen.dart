import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../widgets/hibir_glass_components.dart';
import 'calculators/pediatrics/pediatric_dosing_calculator.dart';
import 'formulary/drug_formulary_screen.dart';

/// Unified entry point for medication reference and pediatric dose calculation.
class MedicationDosingScreen extends StatelessWidget {
  const MedicationDosingScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
        child: Material(
          type: MaterialType.transparency,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 150,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                    60, 0, AppTheme.spaceLg, AppTheme.spaceMd,
                  ),
                  title: Text(
                    'Medication & Dosing',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  background: HibirHeaderBackdrop(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          60, AppTheme.spaceSm, AppTheme.spaceLg, 0,
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            'Clinical medication reference and pediatric dose support',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceLg,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Choose how you want to work with a medicine',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        'Browse the full formulary first, or go directly to the pediatric calculator. From a supported drug monograph, you can also open the calculator with that medicine already selected.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      _MedicationWorkspaceOption(
                        icon: Icons.menu_book_rounded,
                        title: 'Essential Drug Formulary',
                        description:
                            'Search medicines, indications, formulations, routes, adult and pediatric reference doses, renal adjustments, contraindications, interactions and stewardship information.',
                        actionLabel: 'Browse drug formulary',
                        accentColor: AppTheme.medicineColor,
                        onTap: () => _open(
                          context,
                          const DrugFormularyScreen(),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      _MedicationWorkspaceOption(
                        icon: Icons.calculate_rounded,
                        title: 'Pediatric Dose Calculator',
                        description:
                            'Open the calculator directly to select a medicine, enter age and weight, check dose limits and calculate liquid or injectable volumes where supported.',
                        actionLabel: 'Open dose calculator',
                        accentColor: AppTheme.pediatricsColor,
                        onTap: () => _open(
                          context,
                          const PediatricDosingCalculator(),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),
                      HibirGlassSurface(
                        radius: AppTheme.radiusLg,
                        padding: const EdgeInsets.all(AppTheme.spaceMd),
                        accentColor: AppTheme.warningColor,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.health_and_safety_outlined,
                              color: AppTheme.warningColor,
                            ),
                            const SizedBox(width: AppTheme.spaceSm),
                            Expanded(
                              child: Text(
                                'Calculated regimens are indication- and patient-specific. Always verify the clinical indication, age, route, formulation, contraindications and current local protocol before prescribing or administering.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  height: 1.4,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicationWorkspaceOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final Color accentColor;
  final VoidCallback onTap;

  const _MedicationWorkspaceOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return HibirGlassSurface(
      radius: AppTheme.radiusXl,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      accentColor: accentColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          HibirGlassActionButton(
            label: actionLabel,
            tooltip: actionLabel,
            width: double.infinity,
            height: 48,
            icon: const Icon(Icons.arrow_forward_rounded),
            onPressed: onTap,
          ),
        ],
      ),
    );
  }
}
