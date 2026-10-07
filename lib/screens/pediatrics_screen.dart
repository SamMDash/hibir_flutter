import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'calculators/pediatrics/ga_delivery_calculator.dart';
import 'calculators/pediatrics/apgar_calculator.dart';
import 'calculators/pediatrics/maintenance_fluid_calculator.dart';
import 'calculators/pediatrics/neonate_growth_calculator.dart';
import 'calculators/pediatrics/pediatric_dosing_calculator.dart';
import 'calculators/pediatrics/sam_calculator.dart';
import 'calculators/pediatrics/dehydration_fluid_calculator.dart';
import 'formulary/drug_formulary_screen.dart';
import 'growth_assessment_screen.dart';
import 'history_screen.dart';
import '../services/favorites_service.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';

class PediatricsScreen extends StatefulWidget {
  const PediatricsScreen({super.key});

  @override
  State<PediatricsScreen> createState() => _PediatricsScreenState();
}

class _PediatricsScreenState extends State<PediatricsScreen> {
  final List<Map<String, dynamic>> calculators = [
    {
      'id': 'peds_dosing',
      'name': 'Pediatric Drug Dosing',
      'description':
          'Weight-based dosing & liquid mL conversion for 30+ NEML drugs',
      'route': 'dosing',
      'widget': const PediatricDosingCalculator(),
      'icon': Icons.medication_liquid,
      'colorIndex': 0,
    },
    {
      'id': 'peds_drug_formulary',
      'name': 'Essential Drug Formulary',
      'description':
          'Full EFDA/NEML formulary with pediatric suspensions & dosing',
      'route': 'DrugFormulary',
      'widget': const DrugFormularyScreen(),
      'icon': Icons.menu_book_outlined,
      'colorIndex': 5,
    },
    {
      'id': 'peds_sam',
      'name': 'SAM Protocol & Feeding',
      'description':
          'Inpatient F-75/ReSoMal & OTP RUTF sachets (Ethiopian FMOH)',
      'route': 'sam',
      'widget': const SAMCalculator(),
      'icon': Icons.child_care,
      'colorIndex': 1,
    },
    {
      'id': 'peds_dehydration',
      'name': 'Dehydration Fluid Planner',
      'description':
          'WHO/IMNCI diarrhea Plan A, Plan B (ORS) & Plan C (IV fluids)',
      'route': 'dehydration',
      'widget': const DehydrationFluidCalculator(),
      'icon': Icons.water_drop_outlined,
      'colorIndex': 2,
    },
    {
      'id': 'peds_apgar',
      'name': 'Apgar Score Calculator',
      'description': 'Newborn assessment tool for immediate postnatal care',
      'route': 'Apgar',
      'widget': const ApgarCalculator(),
      'icon': Icons.baby_changing_station,
      'colorIndex': 3,
    },
    {
      'id': 'peds_maintenance_fluid',
      'name': 'Maintenance Fluid Calculator',
      'description': 'Holliday-Segar 4-2-1 pediatric daily fluid requirements',
      'route': 'mf',
      'widget': const MaintenanceFluidCalculator(),
      'icon': Icons.water_drop,
      'colorIndex': 4,
    },
    {
      'id': 'peds_growth',
      'name': 'Pediatric Growth Assessment',
      'description': 'WHO growth standards and anthropometric calculators',
      'route': 'growth',
      'widget': const GrowthAssessmentScreen(),
      'icon': Icons.child_care,
      'colorIndex': 5,
    },
    {
      'id': 'peds_neonate_growth',
      'name': 'Neonate Growth Calculator',
      'description':
          'Corrected-age growth assessment for neonates (WFA, WFH, LHFA, HCFA)',
      'route': 'neonate_growth',
      'widget': const NeonateGrowthCalculator(),
      'icon': Icons.baby_changing_station,
      'colorIndex': 6,
    },
    {
      'id': 'peds_ga_delivery',
      'name': 'Gestational Age at Delivery',
      'description':
          'Calculate GA at delivery and classify term/preterm status',
      'route': 'ga_delivery',
      'widget': const GADeliveryCalculator(),
      'icon': Icons.schedule,
      'colorIndex': 7,
    },
  ];

  Color _getColor(int index) {
    final colors = [
      AppTheme.primaryColor,
      AppTheme.pediatricsColor,
      AppTheme.accentBlue,
      AppTheme.obgynColor,
      AppTheme.accentTeal,
      AppTheme.accentBlue,
      AppTheme.accentTeal,
      AppTheme.pediatricsColor,
    ];
    return colors[index % colors.length];
  }

  int _buildCalcsIndex(Map<String, dynamic> calc) {
    return calculators.indexOf(calc);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: 'Universal Clinical Search',
                    onPressed: () => showSearch(
                      context: context,
                      delegate: UniversalSearchDelegate(context),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined),
                    tooltip: 'Dual Calendar Converter',
                    onPressed: () => CalendarConverterSheet.show(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history),
                    tooltip: 'Pediatrics History',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(
                          module: 'pediatrics',
                          moduleName: 'Pediatrics',
                        ),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                    60,
                    0,
                    AppTheme.spaceLg,
                    AppTheme.spaceMd,
                  ),
                  title: Text(
                    'Pediatrics',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          60,
                          AppTheme.spaceSm,
                          AppTheme.spaceLg,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceMd,
                                vertical: AppTheme.spaceXs,
                              ),
                              decoration: BoxDecoration(
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '👶 Specialty Hub • Pediatrics & Child Health',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Pediatric dosing, SAM protocols, fluids & neonatal care',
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

              // ── Calculators List Content ──────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceSm,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: FavoritesService.instance.favorites,
                      builder: (context, favorites, _) {
                        final favCalcs = calculators
                            .where((c) => favorites.contains(c['id']))
                            .toList();

                        if (favCalcs.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                'Favorites',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...favCalcs.map(
                              (calc) => Padding(
                                padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                                child: _buildCalculatorCard(
                                  context,
                                  calc,
                                  _buildCalcsIndex(calc),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceMd),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                'All Calculators',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        );
                      },
                    ),
                    ...calculators.asMap().entries.map((entry) {
                      final index = entry.key;
                      final calc = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                        child: _buildCalculatorCard(context, calc, index),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context,
    Map<String, dynamic> calculator,
    int index,
  ) {
    final calcId = calculator['id'] as String;
    final calcColor = _getColor(calculator['colorIndex'] as int);

    return ValueListenableBuilder<Set<String>>(
      valueListenable: FavoritesService.instance.favorites,
      builder: (context, favorites, _) {
        final isFav = favorites.contains(calcId);

        return ClinicalCalculatorCard(
          icon: calculator['icon'] as IconData,
          title: calculator['name'] as String,
          subtitle: calculator['description'] as String,
          badge: isFav ? 'FAVORITE' : 'PEDIATRICS',
          accentColor: calcColor,
          isFavorite: isFav,
          onFavoriteToggle: () {
            FavoritesService.instance.toggleFavorite(calcId);
          },
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => calculator['widget'] as Widget),
            );
          },
        );
      },
    );
  }
}
