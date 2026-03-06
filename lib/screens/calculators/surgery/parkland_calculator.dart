import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class ParklandCalculator extends StatefulWidget {
  const ParklandCalculator({super.key});

  @override
  State<ParklandCalculator> createState() => _ParklandCalculatorState();
}

class _ParklandCalculatorState extends State<ParklandCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _burnAreaController = TextEditingController();

  double? totalCrystalloid;
  double? rateFirst8Hours;
  double? rateNext16Hours;

  void calculateFluidResuscitation() {
    final weightValue = double.tryParse(_weightController.text);
    final burnAreaValue = double.tryParse(_burnAreaController.text);

    if (weightValue == null ||
        burnAreaValue == null ||
        weightValue <= 0 ||
        burnAreaValue < 0) {
      setState(() {
        totalCrystalloid = null;
        rateFirst8Hours = null;
        rateNext16Hours = null;
      });
      return;
    }

    setState(() {
      totalCrystalloid = 4 * weightValue * burnAreaValue;
      rateFirst8Hours = totalCrystalloid! / 16;
      rateNext16Hours = totalCrystalloid! / 32;
    });
  }

  void _clearAll() {
    setState(() {
      _weightController.clear();
      _burnAreaController.clear();
      totalCrystalloid = null;
      rateFirst8Hours = null;
      rateNext16Hours = null;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _burnAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Parkland Calculator'), elevation: 0),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Gradient header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.errorColor.withValues(alpha: 0.1),
                  AppTheme.warningColor.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.errorColor,
                        AppTheme.warningColor.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.errorColor.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    size: 36,
                    color: AppTheme.cardLight,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Parkland Crystalloid Formula',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.errorColor.withValues(alpha: 0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Calculate fluid resuscitation for burn injuries',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.input,
                                color: AppTheme.errorColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Input Parameters',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Weight (kg)',
                            hintText: 'Enter patient weight',
                            prefixIcon: const Icon(Icons.scale),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _burnAreaController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Burn Area Deeper than Epidermis (%)',
                            hintText: 'Enter burn area percentage',
                            prefixIcon: const Icon(Icons.water_drop),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: FilledButton.icon(
                                onPressed: calculateFluidResuscitation,
                                icon: const Icon(Icons.calculate),
                                label: const Text('Calculate'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _clearAll,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Reset'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (totalCrystalloid != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.accentBlue.withValues(alpha: 0.1),
                            AppTheme.accentTeal.withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.accentBlue,
                                      AppTheme.accentTeal.withValues(
                                        alpha: 0.8,
                                      ),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.medical_information,
                                  color: AppTheme.cardLight,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Resuscitation Results',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.accentBlue.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildResultItem(
                            'Total Crystalloid (24 hours)',
                            '${totalCrystalloid!.toStringAsFixed(1)} mL',
                            AppTheme.accentBlue.withValues(alpha: 0.9),
                          ),
                          const Divider(height: 24),
                          _buildResultItem(
                            'Rate - First 8 Hours',
                            '${rateFirst8Hours!.toStringAsFixed(1)} mL/hr',
                            AppTheme.successColor.withValues(alpha: 0.9),
                          ),
                          const Divider(height: 24),
                          _buildResultItem(
                            'Rate - Next 16 Hours',
                            '${rateNext16Hours!.toStringAsFixed(1)} mL/hr',
                            AppTheme.successColor.withValues(alpha: 0.9),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.warningColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.warningColor.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber,
                                      color: AppTheme.warningColor.withValues(
                                        alpha: 0.9,
                                      ),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Clinical Notes',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.warningColor.withValues(
                                          alpha: 0.9,
                                        ),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '• Assess urine output (0.5 mL/kg/hr for adults, 1 mL/kg/hr for children)\n'
                                  '• Monitor vital signs and adjust infusion rates accordingly\n'
                                  '• First 8 hours: calculated from time of burn, not admission\n'
                                  '• Consider additional losses and patient factors',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.warningColor.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
