import 'package:flutter/material.dart';
import 'calculators/pediatrics/hcfa_calculator.dart';
import 'calculators/pediatrics/lhfa_calculator.dart';
import 'calculators/pediatrics/wfa_calculator.dart';
import 'calculators/pediatrics/wfh_calculator.dart';

class PediatricsScreenImproved extends StatefulWidget {
  const PediatricsScreenImproved({super.key});

  @override
  State<PediatricsScreenImproved> createState() => _PediatricsScreenImprovedState();
}

class _PediatricsScreenImprovedState extends State<PediatricsScreenImproved>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = true;

  final List<Map<String, dynamic>> calculators = [
    {
      'name': 'Head Circumference for Age (HCFA)',
      'description': 'WHO standards for brain growth assessment',
      'route': 'hcfa',
      'widget': const HCFACalculator(),
      'icon': Icons.psychology,
      'color': Colors.purple,
    },
    {
      'name': 'Length/Height for Age (LHFA)',
      'description': 'Linear growth and chronic nutritional status',
      'route': 'lhfa',
      'widget': const LHFACalculator(),
      'icon': Icons.height,
      'color': Colors.green,
    },
    {
      'name': 'Weight for Age (WFA)',
      'description': 'Overall growth and nutritional assessment',
      'route': 'wfa',
      'widget': const WFACalculator(),
      'icon': Icons.monitor_weight,
      'color': Colors.blue,
    },
    {
      'name': 'Weight for Height (WFH)',
      'description': 'Acute malnutrition and wasting detection',
      'route': 'wfh',
      'widget': const WFHCalculator(),
      'icon': Icons.balance,
      'color': Colors.orange,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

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
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF007bff),
          ),
        ),
      );
    }

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              _buildHeaderCard(),
              const SizedBox(height: 20),
              _buildWHOStandardsCard(),
              const SizedBox(height: 20),
              ...calculators.map((calc) => _buildCalculatorCard(calc)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.blue.shade600, Colors.blue.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.child_care,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Pediatric Growth Assessment',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'WHO Child Growth Standards Implementation',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withAlpha(230),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWHOStandardsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified,
                  color: Colors.green.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  'WHO Growth Standards Features:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('✓ Real WHO LMS data with interpolation', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('✓ Accurate Z-score and percentile calculations', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('✓ Clinical interpretations and severity levels', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('✓ Age-appropriate measurement guidelines', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('✓ Comprehensive nutritional status assessment', style: TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(Map<String, dynamic> calculator) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Card(
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => calculator['widget'],
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: calculator['color'].withAlpha(51),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    calculator['icon'],
                    color: calculator['color'],
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        calculator['name']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        calculator['description']!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey.shade400,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
