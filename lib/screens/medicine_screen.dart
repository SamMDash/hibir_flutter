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
import '../widgets/clinical_calculator_card.dart';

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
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

  Widget _buildCalculatorCard(
    BuildContext context,
    Map<String, dynamic> calculator,
    int index,
  ) {
    final theme = Theme.of(context);
    final themeColors = [
      AppTheme.medicineColor,
      AppTheme.accentBlue,
      AppTheme.accentTeal,
      const Color(0xFF6366F1),
      const Color(0xFF0EA5E9),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
    ];

    final primaryColor = themeColors[index % themeColors.length];
    final icon = calculator['icon'] as IconData? ?? Icons.local_hospital;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: FavoritesService.instance.favorites,
      builder: (context, favorites, _) {
        return ClinicalCalculatorCard(
          icon: icon,
          title: calculator['name'] as String,
          subtitle: calculator['description'] as String? ?? 'Tap to calculate',
          badge: 'INTERNAL MEDICINE',
          accentColor: primaryColor,
          isFavorite: favorites.contains(calculator['id']),
          onFavoriteToggle: () => FavoritesService.instance.toggleFavorite(
            calculator['id'] as String,
          ),
          onTap: () {
            if (calculator['widget'] != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => calculator['widget'] as Widget,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${calculator['name']} - Coming Soon!'),
                  backgroundColor: theme.colorScheme.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
        );
      },
    );
  }

  int _buildCalcsIndex(Map<String, dynamic> calc) {
    return calculators.indexWhere((c) => c['id'] == calc['id']);
  }
}
