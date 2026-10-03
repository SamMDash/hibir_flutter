import 'package:flutter/material.dart';
import '../constants/theme.dart';
import 'calculators/pediatrics/hcfa_calculator.dart';
import 'calculators/pediatrics/lhfa_calculator.dart';
import 'calculators/pediatrics/wfa_calculator.dart';
import 'calculators/pediatrics/wfh_calculator.dart';
import 'calculators/pediatrics/comprehensive_growth_calculator.dart';
import '../widgets/clinical_calculator_card.dart';

class GrowthAssessmentScreen extends StatefulWidget {
  const GrowthAssessmentScreen({super.key});

  @override
  State<GrowthAssessmentScreen> createState() => _GrowthAssessmentScreenState();
}

class _GrowthAssessmentScreenState extends State<GrowthAssessmentScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = true;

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
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    // Simulate loading
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('WHO Growth Assessment')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              const Text('Loading WHO Growth Calculators...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('WHO Growth Assessment')),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeaderCard(context),
            const SizedBox(height: 12),
            ...calculators.asMap().entries.map((entry) {
              final index = entry.key;
              final calc = entry.value;
              return AnimatedContainer(
                duration: Duration(milliseconds: 200 + (index * 100)),
                child: calc['featured'] == true
                    ? _buildFeaturedCard(context, calc)
                    : _buildCalculatorCard(context, calc, index),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.child_care),
        title: const Text('WHO Growth Standards'),
        subtitle: const Text('Accurate nutritional assessment and monitoring'),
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
