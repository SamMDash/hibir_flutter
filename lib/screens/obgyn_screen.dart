import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../constants/theme.dart';
import 'history_screen.dart';
import 'calculators/obgyn/gestational_age_calculator.dart';
import 'calculators/obgyn/bishop_score_calculator.dart';
import 'calculators/obgyn/mgso4_protocol_calculator.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';
import '../widgets/specialty_header_banner.dart';
import '../widgets/hibir_glass_components.dart';

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.obgynColor;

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
              // ── Pinned SliverAppBar Header ─────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                flexibleSpace: const HibirGlassSurface(
                  padding: EdgeInsets.zero,
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  radius: AppTheme.radiusXl,
                  child: SizedBox.expand(),
                ),
                title: Text(
                  'ObGyn Toolkit',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search_rounded),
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
                    icon: const Icon(Icons.history_rounded),
                    tooltip: 'ObGyn History',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(
                          module: 'obgyn',
                          moduleName: 'ObGyn',
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // ── Specialty Hub Banner ───────────────────────────────────
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '🤰 Specialty Hub • Obstetrics & Gynecology',
                  subtitle:
                      'Clinical Calculators, Protocols & Ethiopian Calendar Dating',
                  color: color,
                ),
              ),

              // ── Calculators List Content ──────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLg,
                    AppTheme.spaceSm,
                    AppTheme.spaceLg,
                    AppTheme.spaceXxl,
                  ),
                  child: ResponsiveCardGrid(
                    children: [
                    _buildCalculatorCard(
                      context,
                      icon: Icons.calendar_month_rounded,
                      title: 'Gestational Age & EDD Calculator',
                      subtitle:
                          'LNMP (ዓ.ም.) dating, early ultrasound correlation & trimester breakdown',
                      badge: 'Ethiopian Calendar',
                      badgeColor: AppTheme.obgynColor,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GestationalAgeCalculator(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceMd),
                    _buildCalculatorCard(
                      context,
                      icon: Icons.assignment_rounded,
                      title: 'Bishop Score',
                      subtitle:
                          'Cervical ripening assessment & labor induction readiness',
                      badge: 'ACOG / WHO',
                      badgeColor: const Color(0xFF0284C7),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BishopScoreCalculator(),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceMd),
                    _buildCalculatorCard(
                      context,
                      icon: Icons.medical_services_rounded,
                      title: 'MgSO₄ Eclampsia Protocol',
                      subtitle:
                          'Pritchard & Zuspan regimens, toxicity checklist & antidote protocol',
                      badge: 'High Alert',
                      badgeColor: const Color(0xFFDC2626),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MgSO4ProtocolCalculator(),
                        ),
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return ClinicalCalculatorCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      badge: badge,
      accentColor: badgeColor,
      onTap: onTap,
    );
  }
}
