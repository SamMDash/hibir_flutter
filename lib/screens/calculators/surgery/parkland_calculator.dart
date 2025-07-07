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

    if (weightValue == null || burnAreaValue == null || 
        weightValue <= 0 || burnAreaValue < 0) {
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

  @override
  void dispose() {
    _weightController.dispose();
    _burnAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parkland Calculator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Parkland Crystalloid Estimate Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weight (kg)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => calculateFluidResuscitation(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _burnAreaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Percent Burn Area Deeper than Epidermis (%)',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => calculateFluidResuscitation(),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: calculateFluidResuscitation,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                      child: const Text(
                        'Calculate Fluid Resuscitation',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    if (totalCrystalloid != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Crystalloid for First 24 Hours: ${totalCrystalloid!.toStringAsFixed(2)} mL',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rate for First 8 Hours: ${rateFirst8Hours!.toStringAsFixed(2)} mL/hr',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rate for Next 16 Hours: ${rateNext16Hours!.toStringAsFixed(2)} mL/hr',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildNotesCard(),
          ],
        ),
      ),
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
