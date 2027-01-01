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
import '../widgets/responsive_card_grid.dart';
import '../widgets/specialty_header_banner.dart';
import '../widgets/hibir_glass_components.dart';

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const color = AppTheme.obgynColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: color,
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: TextStyle(
              color: cs.onSurface,
              decoration: TextDecoration.none,
              fontFamilyFallback: AppTheme.fontFallback,
            ),
            child: CustomScrollView(
              slivers: [
                HibirGlassSliverAppBar(
                  title: 'ObGyn Toolkit',
                  centerTitle: true,
                  accentColor: color,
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
                    const SizedBox(width: 6),
                  ],
                ),
                const SliverToBoxAdapter(
                  child: SpecialtyHeaderBanner(
                    badge: 'Specialty Hub • Obstetrics & Gynecology',
                    subtitle:
                        'Clinical calculators, protocols & Ethiopian calendar dating',
                    color: color,
                    icon: Icons.pregnant_woman_rounded,
                    maxWidth: 1160,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageHorizontalPadding,
                    AppTheme.spaceSm,
                    AppTheme.pageHorizontalPadding,
                      124,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HibirSectionHeader(
                              title: 'Tools & Protocols',
                              icon: Icons.medical_information_rounded,
                              accentColor: color,
                            ),
                            const SizedBox(height: 8),
                            ResponsiveCardGrid(
                              children: [
                                ClinicalCalculatorCard(
                                  icon: Icons.calendar_month_rounded,
                                  title: 'Gestational Age & EDD Calculator',
                                  subtitle:
                                      'LNMP (ዓ.ም.) dating, early ultrasound correlation & trimester breakdown',
                                  badge: 'Ethiopian Calendar',
                                  accentColor: AppTheme.obgynColor,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const GestationalAgeCalculator(),
                                    ),
                                  ),
                                ),
                                ClinicalCalculatorCard(
                                  icon: Icons.assignment_rounded,
                                  title: 'Bishop Score',
                                  subtitle:
                                      'Cervical ripening assessment & labor induction readiness',
                                  badge: 'ACOG / WHO',
                                  accentColor: const Color(0xFF0284C7),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const BishopScoreCalculator(),
                                    ),
                                  ),
                                ),
                                ClinicalCalculatorCard(
                                  icon: Icons.medical_services_rounded,
                                  title: 'MgSO₄ Eclampsia Protocol',
                                  subtitle:
                                      'Pritchard & Zuspan regimens, toxicity checklist & antidote protocol',
                                  badge: 'High Alert',
                                  accentColor: const Color(0xFFDC2626),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MgSO4ProtocolCalculator(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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
}
