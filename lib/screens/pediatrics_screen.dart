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
import '../widgets/responsive_card_grid.dart';
import '../widgets/specialty_header_banner.dart';
import '../widgets/hibir_glass_components.dart';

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
      'icon': Icons.medication_liquid_rounded,
      'colorIndex': 0,
    },
    {
      'id': 'peds_drug_formulary',
      'name': 'Essential Drug Formulary',
      'description':
          'Full EFDA/NEML formulary with pediatric suspensions & dosing',
      'route': 'DrugFormulary',
      'widget': const DrugFormularyScreen(),
      'icon': Icons.menu_book_rounded,
      'colorIndex': 5,
    },
    {
      'id': 'peds_sam',
      'name': 'SAM Protocol & Feeding',
      'description':
          'Inpatient F-75/ReSoMal & OTP RUTF sachets (Ethiopian FMOH)',
      'route': 'sam',
      'widget': const SAMCalculator(),
      'icon': Icons.child_care_rounded,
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
      'icon': Icons.baby_changing_station_rounded,
      'colorIndex': 3,
    },
    {
      'id': 'peds_maintenance_fluid',
      'name': 'Maintenance Fluid Calculator',
      'description': 'Holliday-Segar 4-2-1 pediatric daily fluid requirements',
      'route': 'mf',
      'widget': const MaintenanceFluidCalculator(),
      'icon': Icons.water_drop_rounded,
      'colorIndex': 4,
    },
    {
      'id': 'peds_growth',
      'name': 'Pediatric Growth Assessment',
      'description': 'WHO growth standards and anthropometric calculators',
      'route': 'growth',
      'widget': const GrowthAssessmentScreen(),
      'icon': Icons.monitor_weight_outlined,
      'colorIndex': 5,
    },
    {
      'id': 'peds_neonate_growth',
      'name': 'Neonate Growth Calculator',
      'description':
          'Corrected-age growth assessment for neonates (WFA, WFH, LHFA, HCFA)',
      'route': 'neonate_growth',
      'widget': const NeonateGrowthCalculator(),
      'icon': Icons.child_friendly_rounded,
      'colorIndex': 6,
    },
    {
      'id': 'peds_ga_delivery',
      'name': 'Gestational Age at Delivery',
      'description':
          'Calculate GA at delivery and classify term/preterm status',
      'route': 'ga_delivery',
      'widget': const GADeliveryCalculator(),
      'icon': Icons.schedule_rounded,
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

  int _buildCalcsIndex(Map<String, dynamic> calc) => calculators.indexOf(calc);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const color = AppTheme.pediatricsColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: color,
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
                HibirGlassSliverAppBar(
                  title: 'Pediatrics',
                  centerTitle: true,
                  accentColor: color,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search_rounded),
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
                      icon: const Icon(Icons.history_rounded),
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
                    const SizedBox(width: 6),
                  ],
                ),
                const SliverToBoxAdapter(
                  child: SpecialtyHeaderBanner(
                    badge: 'Specialty Hub • Pediatrics & Neonatology',
                    subtitle:
                        'WHO growth standards, dosing, fluid plans & newborn care',
                    color: color,
                    icon: Icons.child_care_rounded,
                    maxWidth: 1160,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageHorizontalPadding,
                    AppTheme.spaceSm,
                    AppTheme.pageHorizontalPadding,
                      124,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ValueListenableBuilder<Set<String>>(
                              valueListenable:
                                  FavoritesService.instance.favorites,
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
                                    const HibirSectionHeader(
                                      title: 'Favorites',
                                      icon: Icons.star_rounded,
                                      accentColor: AppTheme.warningColor,
                                    ),
                                    const SizedBox(height: 8),
                                    ResponsiveCardGrid(
                                      children: favCalcs
                                          .map(
                                            (calc) => _buildCalculatorCard(
                                              context,
                                              calc,
                                              _buildCalcsIndex(calc),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                    const SizedBox(height: AppTheme.spaceLg),
                                  ],
                                );
                              },
                            ),
                            const HibirSectionHeader(
                              title: 'All Calculators',
                              icon: Icons.calculate_rounded,
                              accentColor: color,
                            ),
                            const SizedBox(height: 8),
                            ResponsiveCardGrid(
                              children: calculators.asMap().entries.map((entry) {
                                return _buildCalculatorCard(
                                  context,
                                  entry.value,
                                  entry.key,
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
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
              MaterialPageRoute(
                builder: (_) => calculator['widget'] as Widget,
              ),
            );
          },
        );
      },
    );
  }
}
