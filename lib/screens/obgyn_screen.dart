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
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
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
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                    60,
                    0,
                    AppTheme.spaceLg,
                    AppTheme.spaceMd,
                  ),
                  title: Text(
                    'ObGyn Toolkit',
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
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🤰 Specialty Hub • Obstetrics & Gynecology',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Clinical Calculators, Protocols & Ethiopian Calendar Dating',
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
