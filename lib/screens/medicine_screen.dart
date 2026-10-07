import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'calculators/medicine/cha2ds2_vasc_calculator.dart';
import 'calculators/medicine/curb65_calculator.dart';
import 'calculators/medicine/wells_score_calculator.dart';
import 'calculators/medicine/sofa_calculator.dart';
import 'calculators/medicine/vasopressor_calculator.dart';
import 'calculators/medicine/egfr_crcl_calculator.dart';
import 'calculators/medicine/dka_protocol_calculator.dart';
import 'formulary/drug_formulary_screen.dart';
import 'lab_interpretation_screen.dart';
import 'history_screen.dart';
import '../services/favorites_service.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  final List<Map<String, dynamic>> calculators = [
    {
      'id': 'medicine_curb65',
      'name': 'CURB-65 & CRB-65 Calculator',
      'description':
          'Pneumonia severity assessment & Ethiopian STG antibiotics',
      'route': 'Curb65',
      'widget': const Curb65Calculator(),
      'icon': Icons.air,
      'colorIndex': 0,
    },
    {
      'id': 'medicine_wells',
      'name': 'Wells DVT Score & Protocol',
      'description':
          'Deep vein thrombosis probability & Ethiopian anticoagulation',
      'route': 'DVT',
      'widget': const WellsScoreCalculator(),
      'icon': Icons.bloodtype,
      'colorIndex': 1,
    },
    {
      'id': 'medicine_drug_formulary',
      'name': 'Essential Drug Formulary',
      'description': 'EFDA/NEML 50+ drugs, renal adjustments & local brands',
      'route': 'DrugFormulary',
      'widget': const DrugFormularyScreen(),
      'icon': Icons.medication_outlined,
      'colorIndex': 0,
    },
    {
      'id': 'medicine_egfr_crcl',
      'name': 'eGFR & CrCl Calculator',
      'description':
          'CKD-EPI 2021, Cockcroft-Gault & renal drug dose adjustments',
      'route': 'EgfrCrcl',
      'widget': const EgfrCrclCalculator(),
      'icon': Icons.filter_alt_outlined,
      'colorIndex': 2,
    },
    {
      'id': 'medicine_dka',
      'name': 'DKA Management Protocol',
      'description':
          'Adult & pediatric fluid resuscitation, insulin & potassium',
      'route': 'DKA',
      'widget': const DkaProtocolCalculator(),
      'icon': Icons.monitor_heart,
      'colorIndex': 3,
    },
    {
      'id': 'medicine_cha2ds2_vasc',
      'name': 'CHA2DS2-VASc Calculator',
      'description': 'Stroke risk assessment in atrial fibrillation patients',
      'route': 'CHA2DS2VASc',
      'widget': const CHA2DS2VAScCalculator(),
      'icon': Icons.favorite,
      'colorIndex': 4,
    },
    {
      'id': 'medicine_sofa',
      'name': 'SOFA Score Calculator',
      'description': 'Sequential organ failure assessment in ICU',
      'route': 'Sofa',
      'widget': const SofaScoreCalculator(),
      'icon': Icons.monitor_heart,
      'colorIndex': 5,
    },
    {
      'id': 'medicine_vasopressor',
      'name': 'Vasopressor Calculator',
      'description': 'Critical care vasopressor dosing calculations',
      'route': 'Vasopressor',
      'widget': const VasopressorCalculator(),
      'icon': Icons.medication,
      'colorIndex': 6,
    },
    {
      'id': 'medicine_labs',
      'name': 'Lab Interpretation & Tools',
      'description': 'Reference ranges and quick lab tools',
      'route': 'Labs',
      'widget': const LabInterpretationScreen(),
      'icon': Icons.science,
      'colorIndex': 7,
    },
  ];

  Color _getColor(int index) {
    final colors = [
      AppTheme.accentBlue,
      AppTheme.pediatricsColor,
      AppTheme.accentTeal,
      AppTheme.errorColor,
      AppTheme.errorColor,
      AppTheme.warningColor,
      AppTheme.successColor,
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
    final color = AppTheme.medicineColor;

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
                    tooltip: 'Medicine History',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(
                          module: 'medicine',
                          moduleName: 'Medicine',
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
                    'Internal Medicine',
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
                                '🩺 Specialty Hub • Internal Medicine',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Evidence-based clinical decision tools & drug dosing calculators',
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
          badge: isFav ? 'FAVORITE' : 'MEDICINE',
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
