import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../constants/theme.dart';
import 'calculators/pediatrics/hcfa_calculator.dart';
import 'calculators/pediatrics/lhfa_calculator.dart';
import 'calculators/pediatrics/wfa_calculator.dart';
import 'calculators/pediatrics/wfh_calculator.dart';
import 'calculators/pediatrics/comprehensive_growth_calculator.dart';
import '../widgets/clinical_calculator_card.dart';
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
      'icon': Icons.assessment,
      'color': AppTheme.accentTeal,
      'featured': true,
    },
    {
      'name': 'Head Circumference for Age (HCFA)',
      'description': 'WHO standards for brain growth assessment',
      'route': 'hcfa',
      'widget': const HCFACalculator(),
      'icon': Icons.psychology,
      'color': AppTheme.pediatricsColor,
    },
    {
      'name': 'Length/Height for Age (LHFA)',
      'description': 'Linear growth and chronic nutritional status',
      'route': 'lhfa',
      'widget': const LHFACalculator(),
      'icon': Icons.height,
      'color': AppTheme.successColor,
    },
    {
      'name': 'Weight for Age (WFA)',
      'description': 'Overall growth and nutritional assessment',
      'route': 'wfa',
      'widget': const WFACalculator(),
      'icon': Icons.monitor_weight,
      'color': AppTheme.accentBlue,
    },
    {
      'name': 'Weight for Height (WFH)',
      'description': 'Acute malnutrition and wasting detection',
      'route': 'wfh',
      'widget': const WFHCalculator(),
      'icon': Icons.balance,
      'color': AppTheme.warningColor,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;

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
                  'WHO Growth Assessment',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              // ── Specialty Hub Banner ───────────────────────────────────
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '📊 Growth Standards • WHO & CDC Anthropometrics',
                  subtitle:
                      'Nutritional classification, Z-scores & growth charts',
                  color: color,
                ),
              ),

              // ── Calculators Content ───────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceSm,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ...calculators.asMap().entries.map((entry) {
                      final index = entry.key;
                      final calc = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                        child: calc['featured'] == true
                            ? _buildFeaturedCard(context, calc)
                            : _buildCalculatorCard(context, calc, index),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(
    BuildContext context,
    Map<String, dynamic> calculator,
  ) {
    return ClinicalCalculatorCard(
      icon: calculator['icon'] as IconData,
      title: calculator['name'] as String,
      subtitle: calculator['description'] as String,
      badge: 'FEATURED',
      accentColor: calculator['color'] as Color,
      onTap: () => _openCalculator(context, calculator['widget'] as Widget),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context,
    Map<String, dynamic> calculator,
    int index,
  ) {
    return ClinicalCalculatorCard(
      icon: calculator['icon'] as IconData,
      title: calculator['name'] as String,
      subtitle: calculator['description'] as String,
      badge: 'WHO GROWTH STANDARD',
      accentColor: calculator['color'] as Color,
      onTap: () => _openCalculator(context, calculator['widget'] as Widget),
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
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}
