import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../constants/theme.dart';
import '../screens/obgyn_screen.dart';
import '../screens/medicine_screen.dart';
import '../screens/surgery_screen.dart';
import '../screens/pediatrics_screen.dart';
import '../screens/protocols/clinical_protocols_screen.dart';
import '../screens/about_screen.dart';
import '../screens/favorites_screen.dart';
// import '../screens/ehr/patient_chart_screen.dart';
// import '../screens/formulary/drug_formulary_screen.dart';
// import '../screens/growth_assessment_screen.dart';
// import '../screens/lab_interpretation_screen.dart';
import '../screens/history_screen.dart';
import '../screens/ehr/patient_chart_screen.dart';
import '../screens/ward_round/patient_list_screen.dart';
import 'emergency_hotlines_sheet.dart';
import 'hibir_glass_components.dart';
import 'hibir_logo.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    FavoritesScreen(),
    ObGynScreen(),
    PediatricsScreen(),
    ClinicalProtocolsScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.star_outline_rounded),
      selectedIcon: Icon(Icons.star_rounded),
      label: 'Favorites',
    ),
    NavigationDestination(
      icon: Icon(Icons.pregnant_woman_outlined),
      selectedIcon: Icon(Icons.pregnant_woman_rounded),
      label: 'ObGyn',
    ),
    NavigationDestination(
      icon: Icon(Icons.child_care_outlined),
      selectedIcon: Icon(Icons.child_care_rounded),
      label: 'Pediatrics',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book_rounded),
      label: 'Protocols',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    if (isWide) {
      return _buildWideLayout(context);
    }

    return _buildMobileLayout(context);
  }

  Widget _buildMobileLayout(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        child: IndexedStack(index: _currentIndex, children: _screens),
      ),
      bottomBar: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: const TextStyle(decoration: TextDecoration.none),
          child: GlassTabBar.bottom(
            tabs: _buildGlassTabs(),
            selectedIndex: _currentIndex,
            onTabSelected: _onPrimaryTabTapped,
            horizontalPadding: 10,
            verticalPadding: 8,
            spacing: 2,
            barHeight: 68,
            barBorderRadius: 28,
            tabPadding: const EdgeInsets.symmetric(horizontal: 2),
            iconLabelSpacing: 4,
            labelFontSize: 11,
            selectedIconColor: cs.primary,
            unselectedIconColor: cs.onSurfaceVariant,
            selectedLabelColor: cs.primary,
            unselectedLabelColor: cs.onSurfaceVariant,
            adaptiveBrightness: true,
          ),
        ),
      ),
      extendBody: true,
      contentAwareBrightness: true,
    );
  }

  List<GlassTab> _buildGlassTabs() {
    return [
      ..._destinations.map(
        (destination) => GlassTab(
          icon: destination.icon,
          activeIcon: destination.selectedIcon,
          label: destination.label,
          semanticLabel: destination.label,
        ),
      ),
      const GlassTab(
        icon: Icon(Icons.grid_view_outlined),
        activeIcon: Icon(Icons.grid_view_rounded),
        label: 'More',
        semanticLabel: 'Open all modules',
      ),
    ];
  }

  Widget _buildWideLayout(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glass = resolveGlassTheme(context);

    return Scaffold(
      backgroundColor: cs.surface,
      body: HibirAmbientBackground(
        child: Row(
          children: [
            GlassContainer(
              width: 264,
              margin: const EdgeInsets.fromLTRB(14, 14, 0, 14),
              useOwnLayer: true,
              shape: const LiquidRoundedSuperellipse(borderRadius: 28),
              settings: LiquidGlassSettings(
                glassColor: glass.surfaceTint,
                blur: glass.blurSigma,
                thickness: glass.thickness,
                lightIntensity: glass.lightIntensity,
                ambientStrength: glass.ambientStrength,
                refractiveIndex: glass.refractiveIndex,
                saturation: glass.saturation,
                chromaticAberration: glass.chromaticAberration,
              ),
              child: SafeArea(
                right: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                      child: Row(
                        children: [
                          HibirLogo(
                            size: 40,
                            showText: false,
                            color: cs.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hibir',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                Text(
                                  'Clinical Companion',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: cs.outlineVariant.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                      child: Text(
                        'Primary',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    for (int i = 0; i < _destinations.length; i++)
                      _buildRailItem(context, i),
                    const SizedBox(height: 8),
                    Divider(
                      indent: 20,
                      endIndent: 20,
                      height: 24,
                      color: cs.outlineVariant.withValues(alpha: 0.4),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                      child: Text(
                        'Discover',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    _buildRailAction(
                      context,
                      icon: Icons.grid_view_rounded,
                      label: 'All Modules',
                      onTap: () => _openMoreSheet(context),
                    ),
                    _buildRailAction(
                      context,
                      icon: Icons.emergency_rounded,
                      label: 'Emergency Hotlines',
                      accentColor: AppTheme.errorColor,
                      onTap: () => EmergencyHotlinesSheet.show(context),
                    ),
                    const Spacer(),
                    Divider(
                      indent: 20,
                      endIndent: 20,
                      height: 24,
                      color: cs.outlineVariant.withValues(alpha: 0.4),
                    ),
                    _buildRailAction(
                      context,
                      icon: Icons.info_outline_rounded,
                      label: 'About Hibir',
                      onTap: () => _pushSecondary(
                        context,
                        screen: const AboutScreen(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(index: _currentIndex, children: _screens),
            ),
          ],
        ),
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
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: selected
                  ? cs.primary.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.24 : 0.14,
                    )
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: selected
                  ? Border.all(
                      color: cs.primary.withValues(alpha: 0.35),
                      width: 1,
                    )
                  : null,
            ),
            child: Row(
              children: [
                IconTheme(
                  data: IconThemeData(
                    color: selected ? cs.primary : cs.onSurfaceVariant,
                    size: 22,
                  ),
                  child: selected
                      ? (dest.selectedIcon ?? dest.icon)
                      : dest.icon,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    dest.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? cs.primary : cs.onSurface,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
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
    Color? accentColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final iconColor = accentColor ?? cs.onSurfaceVariant;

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
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: accentColor ?? cs.onSurface,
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
    if (index == _destinations.length) {
      _openMoreSheet(context);
      return;
    }
    if (index < 0 || index >= _screens.length) return;
    setState(() => _currentIndex = index);
  }

  Future<void> _openMoreSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      builder: (sheetCtx) => const _MoreFeaturesSheet(),
    );
  }

  void _pushSecondary(
    BuildContext context, {
    required Widget screen,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _MoreFeaturesSheet extends StatelessWidget {
  const _MoreFeaturesSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glass = resolveGlassTheme(context);

    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 1,
        builder: (ctx, scrollController) {
          return GlassContainer(
            useOwnLayer: true,
            shape: const LiquidRoundedSuperellipse(borderRadius: 32),
            settings: LiquidGlassSettings(
              glassColor: glass.surfaceTint,
              blur: glass.strongBlurSigma,
              thickness: glass.thickness,
              lightIntensity: glass.lightIntensity,
              ambientStrength: glass.ambientStrength,
              refractiveIndex: glass.refractiveIndex,
              saturation: glass.saturation,
              chromaticAberration: glass.chromaticAberration,
            ),
            clipBehavior: Clip.antiAlias,
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 42,
                        height: 4.5,
                        decoration: BoxDecoration(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.35),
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
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(Icons.close_rounded),
                              tooltip: 'Close',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const HibirSectionHeader(
                        title: 'Clinical Specialties',
                        icon: Icons.medical_services_rounded,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                      const SizedBox(height: 6),
                      _FeatureCard(
                        icon: Icons.local_hospital_rounded,
                        title: 'Internal Medicine',
                        subtitle:
                            'Formulary, eGFR/CrCl, CURB-65, DKA, Wells DVT, CHA₂DS₂-VASc, SOFA, vasopressors',
                        color: AppTheme.medicineColor,
                        onTap: () => _go(
                          context,
                          screen: const MedicineScreen(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _FeatureCard(
                        icon: Icons.healing_rounded,
                        title: 'Surgery',
                        subtitle:
                            'Triage, Alvarado, Parkland, GCS, Braden, Rabies PEP',
                        color: AppTheme.surgeryColor,
                        onTap: () => _go(
                          context,
                          screen: const SurgeryScreen(),
                        ),
                      ),
                      /*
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
                        ),
                      ),
                      */
                      /*
                      const SizedBox(height: 26),
                      const HibirSectionHeader(title: 'Children & Growth'),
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
                        ),
                      ),
                      */
                      /*
                      const SizedBox(height: 26),
                      const HibirSectionHeader(title: 'Investigations'),
                      const SizedBox(height: 8),
                      _FeatureCard(
                        icon: Icons.science_outlined,
                        title: 'Lab Interpretation',
                        subtitle: 'CBC, RFT, LFT, coagulation & more',
                        color: const Color(0xFF8B5CF6),
                        onTap: () => _go(
                          context,
                          screen: const LabInterpretationScreen(),
                        ),
                      ),
                      */
                      const SizedBox(height: 22),
                      const HibirSectionHeader(
                        title: 'Patient Care',
                        icon: Icons.people_alt_rounded,
                        accentColor: AppTheme.accentTeal,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                      const SizedBox(height: 6),
                      _PatientCareCard(
                        onOpenChart: () => _go(
                          context,
                          screen: const PatientChartScreen(patientId: ''),
                        ),
                        onOpenWardRound: () => _go(
                          context,
                          screen: const PatientListScreen(),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const HibirSectionHeader(
                        title: 'Activity',
                        icon: Icons.history_rounded,
                        accentColor: Color(0xFF64748B),
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                      const SizedBox(height: 6),
                      _FeatureCard(
                        icon: Icons.history_rounded,
                        title: 'History & Calculations Log',
                        subtitle:
                            'Review saved calculator results and recent clinical activity',
                        color: const Color(0xFF64748B),
                        onTap: () => _go(
                          context,
                          screen: const HistoryScreen(),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const HibirSectionHeader(
                        title: 'Emergency',
                        icon: Icons.emergency_rounded,
                        accentColor: AppTheme.errorColor,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                      const SizedBox(height: 6),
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
                      const SizedBox(height: 22),
                      const HibirSectionHeader(
                        title: 'App',
                        icon: Icons.info_outline_rounded,
                        accentColor: AppTheme.infoColor,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      ),
                      const SizedBox(height: 6),
                      _FeatureCard(
                        icon: Icons.info_outline_rounded,
                        title: 'About Hibir',
                        subtitle:
                            'Version, licenses, sources & the team behind Hibir',
                        color: const Color(0xFF0EA5E9),
                        onTap: () => _go(
                          context,
                          screen: const AboutScreen(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _go(BuildContext context, {required Widget screen}) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }
}

class _PatientCareCard extends StatelessWidget {
  final VoidCallback onOpenChart;
  final VoidCallback onOpenWardRound;

  const _PatientCareCard({
    required this.onOpenChart,
    required this.onOpenWardRound,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF131C2E).withValues(alpha: 0.90)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.09)
              : cs.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(
                      alpha: isDark ? 0.20 : 0.11,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.medical_information_rounded,
                    color: AppTheme.accentTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Patient Workspace',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Patient records, ward-round work and care tasks in one place.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.55)),
            const SizedBox(height: 8),
            _PatientCareAction(
              icon: Icons.folder_shared_outlined,
              title: 'Patient Chart',
              subtitle: 'Review task progress, overdue items and next due dates',
              onTap: onOpenChart,
            ),
            const SizedBox(height: 4),
            _PatientCareAction(
              icon: Icons.assignment_ind_outlined,
              title: 'Ward Round',
              subtitle: 'Add patients, open bedside details and manage clinical tasks',
              onTap: onOpenWardRound,
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientCareAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PatientCareAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: cs.primary, size: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
            ],
          ),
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
    final isEmergency = title.toLowerCase().contains('emergency');
    final effectiveColor = isEmergency ? AppTheme.errorColor : cs.primary;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF131C2E).withValues(alpha: 0.90)
            : Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.09)
              : cs.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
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
                    color: effectiveColor.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: effectiveColor, size: 24),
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
      ),
    );
  }
}
