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
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                    60,
                    0,
                    AppTheme.spaceLg,
                    AppTheme.spaceMd,
                  ),
                  title: Text(
                    'Surgery',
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
                                '🩹 Specialty Hub • Surgery & Emergency Trauma',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Trauma triage, burn resuscitation & emergency surgery scoring',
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
