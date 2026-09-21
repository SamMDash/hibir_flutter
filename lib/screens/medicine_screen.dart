import 'package:flutter/material.dart';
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

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> calculators = [
    {
      'id': 'medicine_curb65',
      'name': 'CURB-65 & CRB-65 Calculator',
      'description': 'Pneumonia severity assessment & Ethiopian STG antibiotics',
      'route': 'Curb65',
      'widget': const Curb65Calculator(),
      'icon': Icons.air,
      'colorIndex': 0,
    },
    {
      'id': 'medicine_wells',
      'name': 'Wells DVT Score & Protocol',
      'description': 'Deep vein thrombosis probability & Ethiopian anticoagulation',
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
      'description': 'CKD-EPI 2021, Cockcroft-Gault & renal drug dose adjustments',
      'route': 'EgfrCrcl',
      'widget': const EgfrCrclCalculator(),
      'icon': Icons.filter_alt_outlined,
      'colorIndex': 2,
    },
    {
      'id': 'medicine_dka',
      'name': 'DKA Management Protocol',
      'description': 'Adult & pediatric fluid resuscitation, insulin & potassium',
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
        title: const Text('Internal Medicine'),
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
                  module: 'medicine',
                  moduleName: 'Medicine',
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
                leading: const Icon(Icons.local_hospital),
                title: const Text('Evidence-based calculators'),
                subtitle: const Text(
                  'Stroke risk, pneumonia severity, ICU scoring, and more',
                ),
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
            _buildNoteCard(context),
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

  Widget _buildNoteCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 1,
      shadowColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.inversePrimary.withValues(alpha: 0.5),
              theme.colorScheme.inversePrimary.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Important Note',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '*The results are intended for educational and reference purposes only. It is important to interpret these values within the context of a full clinical evaluation.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  height: 1.4,
                  color: theme.colorScheme.onSurface,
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
    final theme = Theme.of(context);
    final themeColors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.accentTeal,
      AppTheme.accentBlue,
      AppTheme.accentGreen,
      AppTheme.accentOrange,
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
                SnackBar(content: Text('${calculator['name']} - Coming Soon!')),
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

  int _buildCalcsIndex(Map<String, dynamic> calc) {
    return calculators.indexWhere((c) => c['id'] == calc['id']);
  }
}