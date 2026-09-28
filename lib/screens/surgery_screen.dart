import 'package:flutter/material.dart';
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

class SurgeryScreen extends StatefulWidget {
  const SurgeryScreen({super.key});

  @override
  State<SurgeryScreen> createState() => _SurgeryScreenState();
}

class _SurgeryScreenState extends State<SurgeryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
        title: const Text('Surgery'),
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
                  module: 'surgery',
                  moduleName: 'Surgery',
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
      AppTheme.surgeryColor,
      AppTheme.accentTeal,
      const Color(0xFFF59E0B),
      const Color(0xFFDC2626),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
    ];
    final icons = [
      Icons.emergency,
      Icons.psychology,
      Icons.healing,
      Icons.local_fire_department,
      Icons.pets,
      Icons.health_and_safety,
    ];

    final primaryColor = themeColors[index % themeColors.length];
    final icon = calculator['icon'] as IconData? ?? icons[index % icons.length];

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
                      calculator['name']!,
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
                        'SURGERY & TRAUMA',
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