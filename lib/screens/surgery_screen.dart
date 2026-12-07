import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'calculators/surgery/parkland_calculator.dart';
import 'calculators/surgery/braden_calculator.dart';
import 'calculators/surgery/triage_calculator.dart';
import 'calculators/surgery/gcs_calculator.dart';
import 'calculators/surgery/alvarado_score_calculator.dart';
import 'calculators/surgery/rabies_pep_calculator.dart';
import 'history_screen.dart';
import '../services/favorites_service.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';
import '../widgets/responsive_card_grid.dart';
import '../widgets/specialty_header_banner.dart';
import '../widgets/hibir_glass_components.dart';

class SurgeryScreen extends StatefulWidget {
  const SurgeryScreen({super.key});

  @override
  State<SurgeryScreen> createState() => _SurgeryScreenState();
}

class _SurgeryScreenState extends State<SurgeryScreen> {
  final List<Map<String, dynamic>> calculators = [
    {
      'id': 'surgery_triage',
      'name': 'Emergency Triage (EHMI)',
      'description': 'Hospital services triage scale & TEWS',
      'route': 'Triage',
      'widget': const TriageCalculator(),
      'icon': Icons.emergency,
      'colorIndex': 0,
    },
    {
      'id': 'surgery_gcs',
      'name': 'Glasgow Coma Scale (GCS)',
      'description': 'Adult & pediatric trauma coma scale with GCS-P',
      'route': 'GCS',
      'widget': const GcsCalculator(),
      'icon': Icons.psychology,
      'colorIndex': 1,
    },
    {
      'id': 'surgery_alvarado',
      'name': 'Alvarado Appendicitis Score',
      'description': 'MANTRELS acute appendicitis clinical decision aid',
      'route': 'Alvarado',
      'widget': const AlvaradoScoreCalculator(),
      'icon': Icons.healing,
      'colorIndex': 2,
    },
    {
      'id': 'surgery_parkland',
      'name': 'Burn Resuscitation (Parkland)',
      'description': 'Rule of Nines, 24h fluids & urine titration',
      'route': 'Parkland',
      'widget': const ParklandCalculator(),
      'icon': Icons.local_fire_department,
      'colorIndex': 3,
    },
    {
      'id': 'surgery_rabies',
      'name': 'Rabies PEP (EPHI Protocol)',
      'description': 'Wound care, RIG dosage & dual calendar vaccine schedule',
      'route': 'Rabies',
      'widget': const RabiesPepCalculator(),
      'icon': Icons.pets,
      'colorIndex': 4,
    },
    {
      'id': 'surgery_braden',
      'name': 'Braden Score Calculator',
      'description': 'Pressure ulcer risk assessment',
      'route': 'Braden',
      'widget': const BradenScoreCalculator(),
      'icon': Icons.health_and_safety,
      'colorIndex': 5,
    },
  ];

  Color _getColor(int index) {
    final colors = [
      AppTheme.errorColor,
      AppTheme.accentBlue,
      AppTheme.surgeryColor,
      AppTheme.errorColor,
      AppTheme.warningColor,
      AppTheme.accentTeal,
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
    final color = AppTheme.surgeryColor;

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
              // ── Pinned SliverAppBar Header ─────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                flexibleSpace: const HibirGlassSurface(
                  padding: EdgeInsets.zero,
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  radius: AppTheme.radiusXl,
                  child: SizedBox.expand(),
                ),
                title: Text(
                  'Surgery',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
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
                    tooltip: 'Surgery History',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(
                          module: 'surgery',
                          moduleName: 'Surgery',
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // ── Specialty Hub Banner ───────────────────────────────────
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '🩹 Specialty Hub • Surgery & Emergency Trauma',
                  subtitle:
                      'Trauma triage, burn resuscitation & emergency surgery scoring',
                  color: color,
                ),
              ),

              // ── Responsive clinical calculator catalog ─────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLg,
                    AppTheme.spaceSm,
                    AppTheme.spaceLg,
                    AppTheme.spaceXxl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
          badge: isFav ? 'FAVORITE' : 'SURGERY',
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
