import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';

class MaintenanceFluidCalculator extends StatefulWidget {
  const MaintenanceFluidCalculator({super.key});

  @override
  State<MaintenanceFluidCalculator> createState() => _MaintenanceFluidCalculatorState();
}

class _MaintenanceFluidCalculatorState extends State<MaintenanceFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _highConcController = TextEditingController();
  final TextEditingController _lowConcController = TextEditingController();
  final TextEditingController _desiredConcController = TextEditingController();
  
  Map<String, dynamic>? _results;

  // Calculate total fluid volume over 24 hours based on weight
  double calculateTotalFluid(double weight) {
    double totalFluid;
    
    if (weight <= 10) {
      totalFluid = weight * 100; // ml for first 10 kg
    } else if (weight <= 20) {
      totalFluid = 1000 + (weight - 10) * 50; // ml for 10-20 kg
    } else {
      totalFluid = 1500 + (weight - 20) * 20; // ml for >20 kg
    }

    // Cap at 2400 ml/day for weights > 20 kg
    if (totalFluid > 2400) {
      totalFluid = 2400;
    }

    return totalFluid;
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text);
    final highConc = double.tryParse(_highConcController.text) ?? 40;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;
    final desiredConc = double.tryParse(_desiredConcController.text) ?? 10;

    if (weight == null || weight <= 0) {
      _showErrorDialog("Please enter a valid weight.");
      return;
    }

    if (lowConc > desiredConc) {
      _showErrorDialog("Lowest concentration must be less than or equal to desired concentration.");
      return;
    }

    // Calculate total fluid volume (MF)
    final totalMF = calculateTotalFluid(weight);

    // Calculate the volumes for saline and dextrose
    final va = (1 / 3) * totalMF; // Volume of normal saline (1/3 of total MF)
    final vb = (2 / 3) * totalMF; // Volume of dextrose (2/3 of total MF)

    // Mixing concentrations
    final vt = vb; // Target volume for dextrose

    // Mixing formula to achieve desired concentration
    final va24 = ((desiredConc - lowConc) * vt) / (highConc - lowConc);
    final vb24 = vt - va24;

    // Calculate for 8 hours (1/3 of 24 hrs)
    final va8 = va24 / 3;
    final vb8 = vb24 / 3;

    // Calculate drops per minute
    final totalVolume8hrs = totalMF / 3;
    final dropsPerMinute = (totalVolume8hrs * 20) / (8 * 60);

    // Determine concentration labels
    final highConcLabel = highConc == 0 ? "Normal Saline" : "D${highConc.toInt()}%";
    final lowConcLabel = lowConc == 0 ? "Normal Saline" : "D${lowConc.toInt()}%";

    setState(() {
      _results = {
        'totalMF': totalMF,
        'va': va,
        'vb': vb,
        'va24': va24,
        'vb24': vb24,
        'va8': va8,
        'vb8': vb8,
        'totalVolume8hrs': totalVolume8hrs,
        'dropsPerMinute': dropsPerMinute,
        'highConcLabel': highConcLabel,
        'lowConcLabel': lowConcLabel,
        'desiredConc': desiredConc,
      };
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Input Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _clearAll() {
    setState(() {
      _weightController.clear();
      _highConcController.clear();
      _lowConcController.clear();
      _desiredConcController.clear();
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Fluid Calculator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildNoteCard(),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Maintenance Fluid Calculator',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CalculatorInputField(
                      controller: _weightController,
                      label: 'Weight (kg)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _highConcController,
                      label: 'Highest Concentration (%) - Default: 40',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _lowConcController,
                      label: 'Lowest Concentration (%) - Default: 0',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CalculatorInputField(
                      controller: _desiredConcController,
                      label: 'Desired Concentration (%) - Default: 10',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _calculate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Calculate'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _clearAll,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Clear'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_results != null) ...[
              const SizedBox(height: 20),
              _buildResultsCard(),
            ],
            const SizedBox(height: 16),
            _buildFormulaCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Note:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This calculator determines maintenance fluid requirements for pediatric patients based on the Holliday-Segar method.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    final results = _results!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Results:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade700,
              ),
            ),
            const SizedBox(height: 16),
            _buildResultRow('Total Volume (24 hrs)', '${results['totalMF'].toStringAsFixed(2)} ml'),
            _buildResultRow('Normal Saline (24 hrs)', '${results['va'].toStringAsFixed(2)} ml'),
            _buildResultRow('D${results['desiredConc'].toInt()}% (24 hrs)', '${results['vb'].toStringAsFixed(2)} ml'),
            const Divider(),
            _buildResultRow('${results['highConcLabel']} (24 hrs)', '${results['va24'].toStringAsFixed(2)} ml'),
            _buildResultRow('${results['lowConcLabel']} (24 hrs)', '${results['vb24'].toStringAsFixed(2)} ml'),
            const Divider(),
            _buildResultRow('${results['highConcLabel']} (8 hrs)', '${results['va8'].toStringAsFixed(2)} ml'),
            _buildResultRow('${results['lowConcLabel']} (8 hrs)', '${results['vb8'].toStringAsFixed(2)} ml'),
            const Divider(),
            _buildResultRow('Total Volume (8 hrs)', '${results['totalVolume8hrs'].toStringAsFixed(2)} ml'),
            _buildResultRow('Drops per minute', '${results['dropsPerMinute'].toStringAsFixed(1)} drops/min'),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Holliday-Segar Method:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 12),
            const Text('• First 10 kg: 100 ml/kg/day', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• Next 10 kg (11-20 kg): 50 ml/kg/day', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• >20 kg: 20 ml/kg/day', style: TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            const Text('• Maximum: 2400 ml/day', style: TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
