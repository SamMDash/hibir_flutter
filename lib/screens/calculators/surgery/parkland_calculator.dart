import 'package:flutter/material.dart';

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
                colors: [Colors.red.shade50, Colors.orange.shade50],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade400, Colors.orange.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_fire_department,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Parkland Crystalloid Formula',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Calculate fluid resuscitation for burn injuries',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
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
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.input, color: Colors.red),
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
                          colors: [Colors.blue.shade50, Colors.cyan.shade50],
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
                                      Colors.blue.shade400,
                                      Colors.cyan.shade600,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.medical_information,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Resuscitation Results',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildResultItem(
                            'Total Crystalloid (24 hours)',
                            '${totalCrystalloid!.toStringAsFixed(1)} mL',
                            Colors.blue.shade700,
                          ),
                          const Divider(height: 24),
                          _buildResultItem(
                            'Rate - First 8 Hours',
                            '${rateFirst8Hours!.toStringAsFixed(1)} mL/hr',
                            Colors.green.shade700,
                          ),
                          const Divider(height: 24),
                          _buildResultItem(
                            'Rate - Next 16 Hours',
                            '${rateNext16Hours!.toStringAsFixed(1)} mL/hr',
                            Colors.green.shade700,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber,
                                      color: Colors.amber.shade700,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Clinical Notes',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber.shade700,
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
                                    color: Colors.amber.shade700,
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

  Widget _buildNotesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Important Notes:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Fluid needs calculated according to the Parkland formula provide only a guide to baseline fluid requirements in patients with major burns. Superficial burns are not included in the calculation.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Patients with burn shock require immediate, aggressive IV fluid resuscitation, and their fluid needs can exceed those estimated by the Parkland formula.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              '• The fluid needs of burn patients vary widely. Use physiologic parameters (e.g., blood pressure, pulse, urine output) to determine the adequacy of fluid resuscitation.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Children with major burns have additional fluid needs.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Burns deeper than the epidermis include full-thickness, deep partial-thickness, and superficial partial-thickness burns.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
