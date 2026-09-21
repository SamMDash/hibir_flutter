import 'package:flutter/material.dart';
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

class PediatricsScreen extends StatefulWidget {
  const PediatricsScreen({super.key});

  @override
  State<PediatricsScreen> createState() => _PediatricsScreenState();
}

class _PediatricsScreenState extends State<PediatricsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> calculators = [
    {
      'id': 'peds_dosing',
      'name': 'Pediatric Drug Dosing',
      'description': 'Weight-based dosing & liquid mL conversion for 30+ NEML drugs',
      'route': 'dosing',
      'widget': const PediatricDosingCalculator(),
      'icon': Icons.medication_liquid,
      'colorIndex': 0,
    },
    {
      'id': 'peds_drug_formulary',
      'name': 'Essential Drug Formulary',
      'description': 'Full EFDA/NEML formulary with pediatric suspensions & dosing',
      'route': 'DrugFormulary',
      'widget': const DrugFormularyScreen(),
      'icon': Icons.menu_book_outlined,
      'colorIndex': 5,
    },
    {
      'id': 'peds_sam',
      'name': 'SAM Protocol & Feeding',
      'description': 'Inpatient F-75/ReSoMal & OTP RUTF sachets (Ethiopian FMOH)',
      'route': 'sam',
      'widget': const SAMCalculator(),
      'icon': Icons.child_care,
      'colorIndex': 1,
    },
    {
      'id': 'peds_dehydration',
      'name': 'Dehydration Fluid Planner',
      'description': 'WHO/IMNCI diarrhea Plan A, Plan B (ORS) & Plan C (IV fluids)',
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

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pediatrics'),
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
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.child_care),
                title: const Text('Pediatric calculators'),
                subtitle: const Text('Neonatal, fluids, growth and more'),
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<Set<String>>(
              valueListenable: FavoritesService.instance.favorites,
              builder: (context, favorites, _) {
                final favCalcs = calculators
                    .where((c) => favorites.contains(c['id']))
                    .toList();

                if (favCalcs.isNotEmpty) {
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
                        (calc) => _buildCalculatorCard(
                          context,
                          calc,
                          _buildCalcsIndex(calc),
                        ),
                      ),
                      const SizedBox(height: 12),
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
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 12),
            ...calculators.asMap().entries.map((entry) {
              final index = entry.key;
              final calc = entry.value;
              return AnimatedContainer(
                duration: Duration(milliseconds: 200 + (index * 100)),
                child: _buildCalculatorCard(context, calc, index),
              );
            }),
          ],
        ),
      ),
    );
  }

  int _buildCalcsIndex(Map<String, dynamic> calc) {
    return calculators.indexWhere((c) => c['id'] == calc['id']);
  }

  Widget _buildCalculatorCard(
    BuildContext context,
    Map<String, dynamic> calculator,
    int index,
  ) {
    final theme = Theme.of(context);
    final themeColors = [
      AppTheme.primaryColor,
      AppTheme.pediatricsColor,
      AppTheme.accentTeal,
      AppTheme.accentBlue,
      AppTheme.accentGreen,
      AppTheme.secondaryColor,
    ];

    final primaryColor = themeColors[index % themeColors.length];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (calculator['widget'] != null) {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      calculator['widget'],
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: animation.drive(
                            Tween(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ).chain(CurveTween(curve: Curves.easeOutCubic)),
                          ),
                          child: child,
                        );
                      },
                  transitionDuration: const Duration(milliseconds: 300),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${calculator['name']} - Coming Soon!'),
                  backgroundColor: theme.colorScheme.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
          },
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: primaryColor.withValues(alpha: 0.15),
              child: Icon(calculator['icon'], color: primaryColor),
            ),
            title: Text(calculator['name']),
            subtitle: Text(calculator['description']),
            trailing: ValueListenableBuilder<Set<String>>(
              valueListenable: FavoritesService.instance.favorites,
              builder: (context, favorites, _) {
                final isFavorite = favorites.contains(calculator['id']);
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_outline,
                    color: isFavorite ? theme.colorScheme.primary : null,
                  ),
                  onPressed: () async {
                    await FavoritesService.instance.toggleFavorite(
                      calculator['id'],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}