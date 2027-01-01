import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../constants/theme.dart';
import 'calculators/pediatrics/hcfa_calculator.dart';
import 'calculators/pediatrics/lhfa_calculator.dart';
import 'calculators/pediatrics/wfa_calculator.dart';
import 'calculators/pediatrics/wfh_calculator.dart';
import 'calculators/pediatrics/comprehensive_growth_calculator.dart';
import '../widgets/clinical_calculator_card.dart';
import '../widgets/responsive_card_grid.dart';
import '../widgets/specialty_header_banner.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

class GrowthAssessmentScreen extends StatefulWidget {
  const GrowthAssessmentScreen({super.key});

  @override
  State<GrowthAssessmentScreen> createState() => _GrowthAssessmentScreenState();
}

class _GrowthAssessmentScreenState extends State<GrowthAssessmentScreen> {
  final List<Map<String, dynamic>> calculators = [
    {
      'name': 'Complete Growth Assessment',
      'description': 'Calculate all WHO growth parameters at once',
      'route': 'comprehensive',
      'widget': const ComprehensiveGrowthCalculator(),
      'icon': Icons.analytics_rounded,
      'color': AppTheme.accentTeal,
      'featured': true,
    },
    {
      'name': 'Head Circumference for Age (HCFA)',
      'description': 'WHO standards for brain growth assessment',
      'route': 'hcfa',
      'widget': const HCFACalculator(),
      'icon': Icons.psychology_rounded,
      'color': AppTheme.pediatricsColor,
    },
    {
      'name': 'Length/Height for Age (LHFA)',
      'description': 'Linear growth and chronic nutritional status',
      'route': 'lhfa',
      'widget': const LHFACalculator(),
      'icon': Icons.height_rounded,
      'color': AppTheme.successColor,
    },
    {
      'name': 'Weight for Age (WFA)',
      'description': 'Overall growth and nutritional assessment',
      'route': 'wfa',
      'widget': const WFACalculator(),
      'icon': Icons.monitor_weight_rounded,
      'color': AppTheme.accentBlue,
    },
    {
      'name': 'Weight for Height (WFH)',
      'description': 'Acute malnutrition and wasting detection',
      'route': 'wfh',
      'widget': const WFHCalculator(),
      'icon': Icons.balance_rounded,
      'color': AppTheme.warningColor,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const color = AppTheme.pediatricsColor;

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
                const HibirGlassSliverAppBar(
                  title: 'WHO Growth Assessment',
                  centerTitle: true,
                  accentColor: color,
                ),
                const SliverToBoxAdapter(
                  child: SpecialtyHeaderBanner(
                    badge: 'Growth Standards • WHO & CDC Anthropometrics',
                    subtitle:
                        'Nutritional classification, Z-scores & growth charts',
                    color: color,
                    icon: Icons.bar_chart_rounded,
                    maxWidth: 1160,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageHorizontalPadding,
                      AppTheme.spaceSm,
                      AppTheme.pageHorizontalPadding,
                      AppTheme.spaceXxl,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HibirSectionHeader(
                              title: 'Anthropometric Tools',
                              icon: Icons.straighten_rounded,
                              accentColor: color,
                            ),
                            const SizedBox(height: 8),
                            ResponsiveCardGrid(
                              children: calculators.map((calc) {
                                return ClinicalCalculatorCard(
                                  icon: calc['icon'] as IconData,
                                  title: calc['name'] as String,
                                  subtitle: calc['description'] as String,
                                  badge: calc['featured'] == true
                                      ? 'FEATURED'
                                      : 'WHO GROWTH STANDARD',
                                  accentColor: calc['color'] as Color,
                                  onTap: () => _openCalculator(
                                    context,
                                    calc['widget'] as Widget,
                                  ),
                                );
                              }).toList(),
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

  void _openCalculator(BuildContext context, Widget calculator) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => calculator,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }
}
