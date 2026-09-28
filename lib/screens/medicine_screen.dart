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

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: () {
          if (calculator['widget'] != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => calculator['widget'],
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
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category icon badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: primaryColor, size: 24),
              ),
              const SizedBox(width: 16),
              // Title + subtitle + category tag
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      calculator['name'],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      calculator['description'] ?? 'Tap to calculate',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'INTERNAL MEDICINE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: FavoritesService.instance.favorites,
                    builder: (context, favorites, _) {
                      final isFavorite = favorites.contains(calculator['id']);
                      return IconButton(
                        icon: Icon(
                          isFavorite ? Icons.star : Icons.star_outline,
                          color: isFavorite
                              ? AppTheme.warningColor
                              : theme.colorScheme.outlineVariant,
                          size: 22,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () async {
                          await FavoritesService.instance.toggleFavorite(
                            calculator['id'],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: theme.colorScheme.outline),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _buildCalcsIndex(Map<String, dynamic> calc) {
    return calculators.indexWhere((c) => c['id'] == calc['id']);
  }
}