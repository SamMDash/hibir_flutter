import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../screens/obgyn_screen.dart';
import '../screens/medicine_screen.dart';
import '../screens/surgery_screen.dart';
import '../screens/pediatrics_screen.dart';
import '../screens/protocols/clinical_protocols_screen.dart';
import '../screens/about_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/ehr/patient_chart_screen.dart';
import '../screens/formulary/drug_formulary_screen.dart';
import '../screens/growth_assessment_screen.dart';
import '../screens/lab_interpretation_screen.dart';
import '../screens/history_screen.dart';
import '../screens/ward_round/patient_list_screen.dart';
import 'emergency_hotlines_sheet.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  OverlayEntry? _overlayEntry;

  final List<Widget> _screens = const [
    FavoritesScreen(),
    ObGynScreen(),
    PediatricsScreen(),
    ClinicalProtocolsScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.star_outline),
      selectedIcon: Icon(Icons.star),
      label: 'Favorites',
    ),
    NavigationDestination(
      icon: Icon(Icons.pregnant_woman_outlined),
      selectedIcon: Icon(Icons.pregnant_woman),
      label: 'ObGyn',
    ),
    NavigationDestination(
      icon: Icon(Icons.child_care_outlined),
      selectedIcon: Icon(Icons.child_care),
      label: 'Pediatrics',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Protocols',
    ),
  ];

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    if (isWide) {
      return _buildWideLayout(context);
    }

    return _buildMobileLayout(context);
  }

  Widget _buildMobileLayout(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).padding.bottom;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(index: _currentIndex, children: _screens),
          IgnorePointer(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      cs.primary.withValues(alpha: isDark ? 0.10 : 0.06),
                      cs.tertiary.withValues(alpha: isDark ? 0.12 : 0.08),
                    ],
                    stops: const [0.0, 0.58, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: bottom == 0 ? 14 : 2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isDark
                  ? cs.surface.withValues(alpha: 0.68)
                  : Colors.white.withValues(alpha: 0.60),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.white.withValues(alpha: 0.82),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.10),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                  spreadRadius: -6,
                ),
                BoxShadow(
                  color: cs.primary.withValues(alpha: isDark ? 0.18 : 0.09),
                  blurRadius: 22,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    Colors.white.withValues(alpha: 0.10),
                                    Colors.white.withValues(alpha: 0.025),
                                  ]
                                : [
                                    Colors.white.withValues(alpha: 0.34),
                                    cs.primary.withValues(alpha: 0.05),
                                  ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      top: 0,
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.white.withValues(
                                alpha: isDark ? 0.34 : 0.90,
                              ),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (int i = 0; i < _destinations.length; i++)
                              _buildPillNavItem(
                                context,
                                i,
                                reduceMotion: reduceMotion,
                              ),
                            _buildMorePillItem(
                              context,
                              reduceMotion: reduceMotion,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillNavItem(
    BuildContext context,
    int index, {
    required bool reduceMotion,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dest = _destinations[index];
    final selected = _currentIndex == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _onPrimaryTabTapped(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                width: 60,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.28),
                                  cs.primary.withValues(alpha: 0.38),
                                  cs.primary.withValues(alpha: 0.16),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.95),
                                  cs.primaryContainer.withValues(alpha: 0.65),
                                  cs.primary.withValues(alpha: 0.22),
                                ],
                          stops: const [0.0, 0.45, 1.0],
                        )
                      : null,
                  border: Border.all(
                    color: selected
                        ? (isDark
                              ? Colors.white.withValues(alpha: 0.32)
                              : Colors.white.withValues(alpha: 0.90))
                        : Colors.transparent,
                    width: 1.4,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: cs.primary.withValues(
                              alpha: isDark ? 0.40 : 0.22,
                            ),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                            spreadRadius: -1,
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(
                              alpha: isDark ? 0.12 : 0.60,
                            ),
                            blurRadius: 4,
                            offset: const Offset(0, -1),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: selected ? cs.primary : cs.onSurfaceVariant,
                      size: selected ? 24 : 23,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      child: KeyedSubtree(
                        key: ValueKey('$index-$selected'),
                        child: selected
                            ? (dest.selectedIcon ?? dest.icon)
                            : dest.icon,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 11,
                  color: selected ? cs.primary : cs.onSurfaceVariant,
                  letterSpacing: 0.1,
                ),
                child: Text(dest.label),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMorePillItem(
    BuildContext context, {
    required bool reduceMotion,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openMoreSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.transparent,
                ),
                child: Center(
                  child: Icon(
                    Icons.grid_view_rounded,
                    color: cs.onSurfaceVariant,
                    size: 23,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'More',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 232,
            decoration: BoxDecoration(
              color: isDark ? cs.surfaceContainer : Colors.white,
              border: Border(
                right: BorderSide(
                  color: cs.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            child: SafeArea(
              right: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Text(
                      'Hibir',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                    child: Text(
                      'Clinical Companion',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                    child: Text(
                      'Primary',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  for (int i = 0; i < _destinations.length; i++)
                    _buildRailItem(context, i),
                  const SizedBox(height: 8),
                  const Divider(indent: 20, endIndent: 20, height: 24),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: Text(
                      'Discover',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  _buildRailAction(
                    context,
                    icon: Icons.grid_view_outlined,
                    label: 'All Modules',
                    onTap: () => _openMoreSheet(context),
                  ),
                  _buildRailAction(
                    context,
                    icon: Icons.emergency_rounded,
                    label: 'Emergency Hotlines',
                    onTap: () => EmergencyHotlinesSheet.show(context),
                  ),
                  const Spacer(),
                  const Divider(indent: 20, endIndent: 20, height: 24),
                  _buildRailAction(
                    context,
                    icon: Icons.info_outline,
                    label: 'About Hibir',
                    onTap: () => _pushSecondary(
                      context,
                      screen: const AboutScreen(),
                      title: 'About',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(index: _currentIndex, children: _screens),
          ),
        ],
      ),
    );
  }

  Widget _buildRailItem(BuildContext context, int index) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dest = _destinations[index];
    final selected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _onPrimaryTabTapped(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: selected
                  ? cs.primaryContainer.withValues(alpha: 0.75)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                IconTheme(
                  data: IconThemeData(
                    color: selected
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                    size: 22,
                  ),
                  child: selected
                      ? (dest.selectedIcon ?? dest.icon)
                      : dest.icon,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    dest.label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                      color: selected ? cs.onPrimaryContainer : cs.onSurface,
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

  Widget _buildRailAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(icon, color: cs.onSurfaceVariant, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: cs.onSurface,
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

  void _onPrimaryTabTapped(int index) {
    if (!kIsWeb) {
      try {
        // HapticFeedback.lightImpact();
      } catch (_) {}
    }
    setState(() => _currentIndex = index);
  }

  Future<void> _openMoreSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.76,
      ),
      builder: (sheetCtx) => const _MoreFeaturesSheet(),
    );
  }

  void _pushSecondary(
    BuildContext context, {
    required Widget screen,
    required String title,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: screen,
        ),
      ),
    );
  }
}

class _MoreFeaturesSheet extends StatelessWidget {
  const _MoreFeaturesSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = isDark ? cs.surfaceContainerHigh : Colors.white;

    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 1,
        builder: (ctx, scrollController) {
          return DecoratedBox(
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 30,
                  spreadRadius: -6,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: CustomScrollView(
                controller: scrollController,
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: cs.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'All Modules',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(ctx),
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: cs.onSurfaceVariant,
                                ),
                                tooltip: 'Close',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _SectionHeading(label: 'Clinical Specialties'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.local_hospital_outlined,
                          title: 'Internal Medicine',
                          subtitle:
                              'Formulary, eGFR/CrCl, CURB-65, DKA, Wells DVT, CHA₂DS₂-VASc, SOFA, vasopressors',
                          color: const Color(0xFF3B82F6),
                          onTap: () => _go(
                            context,
                            screen: const MedicineScreen(),
                            title: 'Internal Medicine',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FeatureCard(
                          icon: Icons.healing_outlined,
                          title: 'Surgery',
                          subtitle:
                              'Triage, Alvarado, Parkland, GCS, Braden, Rabies PEP',
                          color: const Color(0xFFEF4444),
                          onTap: () => _go(
                            context,
                            screen: const SurgeryScreen(),
                            title: 'Surgery',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FeatureCard(
                          icon: Icons.medication_outlined,
                          title: 'Essential Drug Formulary',
                          subtitle:
                              'EFDA/NEML formulary with dose, safety, stewardship & interactions',
                          color: const Color(0xFF10B981),
                          onTap: () => _go(
                            context,
                            screen: const DrugFormularyScreen(),
                            title: 'Drug Formulary',
                          ),
                        ),
                        const SizedBox(height: 26),
                        _SectionHeading(label: 'Children & Growth'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.monitor_weight_outlined,
                          title: 'Growth Assessment',
                          subtitle:
                              'WHO/CDC growth charts, BMI, Z-scores & MUAC',
                          color: const Color(0xFFF59E0B),
                          onTap: () => _go(
                            context,
                            screen: const GrowthAssessmentScreen(),
                            title: 'Growth Assessment',
                          ),
                        ),
                        const SizedBox(height: 26),
                        _SectionHeading(label: 'Investigations'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.science_outlined,
                          title: 'Lab Interpretation',
                          subtitle: 'CBC, RFT, LFT, coagulation & more',
                          color: const Color(0xFF8B5CF6),
                          onTap: () => _go(
                            context,
                            screen: const LabInterpretationScreen(),
                            title: 'Lab Interpretation',
                          ),
                        ),
                        const SizedBox(height: 26),
                        _SectionHeading(label: 'Records & Activity'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.people_rounded,
                          title: 'Ward Round',
                          subtitle: 'Manage patients, tasks & clinical notes',
                          color: const Color(0xFF0D9488),
                          onTap: () => _go(
                            context,
                            screen: const PatientListScreen(),
                            title: 'Ward Round',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FeatureCard(
                          icon: Icons.monitor_heart_outlined,
                          title: 'Patient Chart (EHR)',
                          subtitle: 'Patient overview, notes & visits',
                          color: const Color(0xFF06B6D4),
                          onTap: () => _go(
                            context,
                            screen: const PatientChartScreen(patientId: '123'),
                            title: 'Patient Chart',
                          ),
                        ),
                        const SizedBox(height: 10),
                        _FeatureCard(
                          icon: Icons.history_rounded,
                          title: 'History & Calculations Log',
                          subtitle:
                              'Saved calculator runs, protocol reviews & drug lookups',
                          color: const Color(0xFF64748B),
                          onTap: () => _go(
                            context,
                            screen: const HistoryScreen(),
                            title: 'History',
                          ),
                        ),
                        const SizedBox(height: 26),
                        _SectionHeading(label: 'Emergency'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.emergency_rounded,
                          title: 'Ethiopian Emergency Hotlines',
                          subtitle:
                              'Police (991), Ambulance (907), Red Cross (8335), Poison Center & more',
                          color: const Color(0xFFDC2626),
                          onTap: () {
                            Navigator.of(context).pop();
                            EmergencyHotlinesSheet.show(context);
                          },
                        ),
                        const SizedBox(height: 26),
                        _SectionHeading(label: 'App'),
                        const SizedBox(height: 8),
                        _FeatureCard(
                          icon: Icons.info_outline,
                          title: 'About Hibir',
                          subtitle:
                              'Version, licenses, sources & the team behind Hibir',
                          color: const Color(0xFF0EA5E9),
                          onTap: () => _go(
                            context,
                            screen: const AboutScreen(),
                            title: 'About Hibir',
                          ),
                        ),
                        const SizedBox(height: 20),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _go(
    BuildContext context, {
    required Widget screen,
    required String title,
  }) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: screen,
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String label;
  const _SectionHeading({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: cs.primary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark
          ? cs.surfaceContainerHighest.withValues(alpha: 0.75)
          : cs.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
