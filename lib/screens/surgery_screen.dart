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
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.medical_services),
                title: const Text('Surgical calculators'),
                subtitle: const Text('Burn resuscitation, pressure ulcer risk'),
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
    return Card(
      child: ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('Important Note'),
        subtitle: const Text(
          '*Educational use; interpret within full clinical context.',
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
    final themeColors = [AppTheme.surgeryColor, AppTheme.accentTeal];
    final icons = [Icons.local_fire_department, Icons.health_and_safety];

    final primaryColor = themeColors[index % themeColors.length];
    final icon = icons[index % icons.length];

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
              child: Icon(icon, color: primaryColor),
            ),
            title: Text(calculator['name']!),
            subtitle: const Text('Tap to calculate'),
            trailing: ValueListenableBuilder<Set<String>>(
              valueListenable: FavoritesService.instance.favorites,
              builder: (context, favorites, _) {
                final isFavorite = favorites.contains(calculator['id']);
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.star : Icons.star_outline,
                    color: isFavorite ? AppTheme.warningColor : null,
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