import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class MaintenanceFluidCalculator extends StatefulWidget {
  const MaintenanceFluidCalculator({super.key});

  @override
  State<MaintenanceFluidCalculator> createState() =>
      _MaintenanceFluidCalculatorState();
}

class _MaintenanceFluidCalculatorState
    extends State<MaintenanceFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _highConcController = TextEditingController();
  final TextEditingController _lowConcController = TextEditingController();
  final TextEditingController _desiredConcController = TextEditingController();

  String _selectedMethod = 'holliday-segar';
  String _selectedWeightUnit = 'kg';
  Map<String, dynamic>? _results;

  @override
  void initState() {
    super.initState();
    // Set default preparation values for calculations
    _highConcController.text = '40';
    _lowConcController.text = '0';
    _desiredConcController.text = '10';
  }

  // Calculate total fluid volume over 24 hours based on weight using Holliday-Segar method
  double calculateHollidaySegarFluid(double weightKg) {
    double totalFluid = 0.0;

    // Standard Holliday-Segar method
    if (weightKg <= 10) {
      totalFluid = weightKg * 100; // 100 ml/kg/day for first 10 kg
    } else if (weightKg <= 20) {
      totalFluid = 1000 + (weightKg - 10) * 50; // 50 ml/kg/day for next 10 kg
    } else {
      totalFluid = 1500 + (weightKg - 20) * 20; // 20 ml/kg/day for each kg > 20
    }

    // Safety cap for adults (typically around 2400-2500 ml/day for adults)
    if (weightKg > 50 && totalFluid > 2400) {
      totalFluid = 2400;
    }

    return totalFluid;
  }

  // Alternative calculation method for surface area-based approach
  double calculateSurfaceAreaBasedFluid(double weightKg) {
    // Approximate BSA using simplified formula: BSA = sqrt((height × weight)/3600)
    // Since we don't have height, use weight-based BSA estimation
    double estimatedBSA =
        0.024265 * (weightKg * 0.5378); // Simplified estimation
    if (weightKg < 40) {
      estimatedBSA = 0.05 * weightKg + 0.05; // Better estimation for children
    }

    // Standard maintenance is 1500-1600 ml/m²/day
    return estimatedBSA * 1500;
  }

  // Convert weight if needed
  double convertWeight(double weight, String unit) {
    if (unit == 'kg') return weight;
    if (unit == 'lbs') return weight * 0.453592;
    return weight;
  }

  // Validate inputs with comprehensive error checking
  String? validateInputs(
    double? weight,
    double? highConc,
    double? lowConc,
    double? desiredConc,
  ) {
    if (weight == null || weight <= 0) {
      return "Please enter a valid weight greater than 0.";
    }

    if (weight < 0.5 || weight > 300) {
      return "Weight should be between 0.5 kg and 300 kg for safety.";
    }

    // More specific validation for dextrose concentrations
    if (highConc != null && (highConc < 0 || highConc > 70)) {
      return "Highest concentration should be between 0% and 70% for safety.";
    }

    if (lowConc != null && (lowConc < 0 || lowConc > 50)) {
      return "Lowest concentration should be between 0% and 50%.";
    }

    if (desiredConc != null && (desiredConc < 0 || desiredConc > 50)) {
      return "Desired concentration should be between 0% and 50% for safety.";
    }

    if (lowConc != null && desiredConc != null && lowConc > desiredConc) {
      return "Lowest concentration must be less than or equal to desired concentration.";
    }

    if (highConc != null && desiredConc != null && desiredConc > highConc) {
      return "Desired concentration cannot exceed the highest concentration.";
    }

    // Check for impossible dilution scenarios
    if (highConc != null &&
        lowConc != null &&
        highConc == lowConc &&
        highConc > 0) {
      return "Cannot mix two identical concentrations. Use direct administration or choose different concentrations.";
    }

    return null;
  }

  // Enhanced dextrose mixing calculations with validation
  Map<String, dynamic> calculateDextroseMixing(
    double totalVolume,
    double highConc,
    double lowConc,
    double desiredConc,
  ) {
    double highConcVolume = 0;
    double lowConcVolume = 0;
    String mixingInstructions = "";
    bool isPossible = true;

    if (highConc == lowConc) {
      // No mixing needed
      if (highConc == desiredConc) {
        highConcVolume = totalVolume;
        lowConcVolume = 0;
        mixingInstructions =
            "Use ${totalVolume.toStringAsFixed(0)} ml of ${_formatConcentration(highConc)} directly (no mixing required).";
      } else {
        isPossible = false;
        mixingInstructions =
            "Cannot achieve desired concentration with identical stock solutions.";
      }
    } else {
      // Using dilution formula: C1V1 + C2V2 = C3V3
      // where C3V3 = desired concentration × total volume
      // V1 + V2 = total volume
      // Solving: V1 = (C3 - C2) × V3 / (C1 - C2)

      if (desiredConc >= lowConc && desiredConc <= highConc) {
        highConcVolume =
            ((desiredConc - lowConc) * totalVolume) / (highConc - lowConc);
        lowConcVolume = totalVolume - highConcVolume;

        // Ensure volumes are positive
        if (highConcVolume >= 0 && lowConcVolume >= 0) {
          mixingInstructions =
              "Mix ${highConcVolume.toStringAsFixed(1)} ml of ${_formatConcentration(highConc)} "
              "with ${lowConcVolume.toStringAsFixed(1)} ml of ${_formatConcentration(lowConc)} "
              "to make ${totalVolume.toStringAsFixed(0)} ml of ${_formatConcentration(desiredConc)}.";
        } else {
          isPossible = false;
          mixingInstructions =
              "Invalid mixing calculation - negative volumes result.";
        }
      } else {
        isPossible = false;
        mixingInstructions =
            "Desired concentration ($desiredConc%) is outside the range of available concentrations ($lowConc% - $highConc%).";
      }
    }

    return {
      'highConcVolume': highConcVolume,
      'lowConcVolume': lowConcVolume,
      'mixingInstructions': mixingInstructions,
      'isPossible': isPossible,
    };
  }

  // Format concentration display
  String _formatConcentration(double conc) {
    if (conc == 0) return "Normal Saline (0.9% NaCl)";
    if (conc == 5) return "D5% (5% Dextrose)";
    if (conc == 10) return "D10% (10% Dextrose)";
    if (conc == 25) return "D25% (25% Dextrose)";
    if (conc == 40) return "D40% (40% Dextrose)";
    if (conc == 50) return "D50% (50% Dextrose)";
    return "D${conc.toInt()}% (${conc.toStringAsFixed(1)}% Dextrose)";
  }

  // Get common dextrose preparation examples
  List<Map<String, dynamic>> getCommonPreparations() {
    return [
      // D40-based preparations (most common in hospitals)
      {
        'name': 'D5 from D40 + NS',
        'desired': 5.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D5% from D40% and Normal Saline',
      },
      {
        'name': 'D10 from D40 + NS',
        'desired': 10.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D10% from D40% and Normal Saline',
      },
      {
        'name': 'D15 from D40 + NS',
        'desired': 15.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D15% from D40% and Normal Saline',
      },
      {
        'name': 'D20 from D40 + NS',
        'desired': 20.0,
        'high': 40.0,
        'low': 0.0,
        'description': 'Prepare D20% from D40% and Normal Saline',
      },
      {
        'name': 'D25 from D40 + D10',
        'desired': 25.0,
        'high': 40.0,
        'low': 10.0,
        'description': 'Prepare D25% from D40% and D10%',
      },
      // Other common preparations
      {
        'name': 'D5 from D10 + NS',
        'desired': 5.0,
        'high': 10.0,
        'low': 0.0,
        'description': 'Prepare D5% from D10% and Normal Saline',
      },
      {
        'name': 'D5 from D50 + NS',
        'desired': 5.0,
        'high': 50.0,
        'low': 0.0,
        'description': 'Prepare D5% from D50% and Normal Saline',
      },
      {
        'name': 'D10 from D50 + NS',
        'desired': 10.0,
        'high': 50.0,
        'low': 0.0,
        'description': 'Prepare D10% from D50% and Normal Saline',
      },
      {
        'name': 'D12.5 from D25 + NS',
        'desired': 12.5,
        'high': 25.0,
        'low': 0.0,
        'description': 'Prepare D12.5% from D25% and Normal Saline',
      },
      {
        'name': 'Custom',
        'desired': 0.0,
        'high': 0.0,
        'low': 0.0,
        'description': 'Enter custom concentrations',
      },
    ];
  }

  // Calculate electrolyte requirements
  Map<String, double> calculateElectrolytes(double weightKg) {
    // Standard pediatric electrolyte requirements per kg per day
    return {
      'sodium': weightKg * 2.0, // 2-3 mEq/kg/day
      'potassium': weightKg * 1.5, // 1-2 mEq/kg/day
      'chloride': weightKg * 2.0, // 2-3 mEq/kg/day
    };
  }

  void _calculate() {
    final weightInput = double.tryParse(_weightController.text);
    final highConc = double.tryParse(_highConcController.text) ?? 40;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;
    final desiredConc = double.tryParse(_desiredConcController.text) ?? 10;

    // Convert weight to kg if needed
    final weight = weightInput != null
        ? convertWeight(weightInput, _selectedWeightUnit)
        : null;

    // Comprehensive input validation
    final validationError = validateInputs(
      weight,
      highConc,
      lowConc,
      desiredConc,
    );
    if (validationError != null) {
      _showErrorDialog(validationError);
      return;
    }

    final weightKg = weight!;

    // Calculate total fluid volume using selected method
    double totalMF;
    if (_selectedMethod == 'holliday-segar') {
      totalMF = calculateHollidaySegarFluid(weightKg);
    } else {
      totalMF = calculateSurfaceAreaBasedFluid(weightKg);
    }

    // Calculate hourly rate
    final hourlyRate = totalMF / 24;

    // Calculate volumes for different time periods
    final volume4hrs = hourlyRate * 4;
    final volume8hrs = hourlyRate * 8;
    final volume12hrs = hourlyRate * 12;

    // Standard fluid composition (can be customized)
    final maintenanceSaline = totalMF * 0.3; // 30% as maintenance saline
    final dextroseVolume = totalMF * 0.7; // 70% as dextrose solution

    // Enhanced dextrose mixing calculations for 8-hour volume
    final eightHourDextroseVolume = dextroseVolume / 3;
    final dextroseMixing = calculateDextroseMixing(
      eightHourDextroseVolume,
      highConc,
      lowConc,
      desiredConc,
    );

    // Drip rate from 8-hour total: ml/min = volume8hrs / (8 * 60), then drops/min = ml/min * 20.
    final mlPerMinute = volume8hrs / (8 * 60);
    final dropsPerMinute20 = mlPerMinute * 20;

    // Calculate electrolyte requirements
    final electrolytes = calculateElectrolytes(weightKg);

    // Determine concentration labels with proper formatting
    String highConcLabel = _formatConcentration(highConc);
    String lowConcLabel = _formatConcentration(lowConc);
    String desiredConcLabel = _formatConcentration(desiredConc);

    // Safety warnings
    List<String> warnings = [];
    if (weightKg < 1) {
      warnings.add("⚠️ Very low weight - consider NICU protocols");
    }
    if (weightKg > 100) {
      warnings.add("⚠️ Adult weight - consider adult fluid protocols");
    }
    if (desiredConc > 12.5) {
      warnings.add("⚠️ High dextrose concentration - monitor glucose levels");
    }
    if (totalMF > 3000) {
      warnings.add("⚠️ High fluid volume - monitor for fluid overload");
    }
    if (desiredConc < 5 && weightKg < 10) {
      warnings.add("⚠️ Low dextrose concentration for pediatric patient");
    }
    if (!dextroseMixing['isPossible']) {
      warnings.add(
        "⚠️ Dextrose mixing calculation issue - check concentrations",
      );
    }

    // Clinical recommendations
    List<String> recommendations = [];
    if (weightKg < 10) {
      recommendations.add(
        "💡 Consider D10% for maintenance in pediatric patients",
      );
    }
    if (weightKg > 20) {
      recommendations.add("💡 Consider D5% for maintenance in larger patients");
    }
    if (desiredConc == 5.0) {
      recommendations.add("💡 D5% is commonly used for maintenance fluid");
    }
    if (desiredConc == 10.0) {
      recommendations.add(
        "💡 D10% provides adequate caloric support for pediatric patients",
      );
    }

    setState(() {
      _results = {
        'weight': weightKg,
        'method': _selectedMethod,
        'totalMF': totalMF,
        'hourlyRate': hourlyRate,
        'volume4hrs': volume4hrs,
        'volume8hrs': volume8hrs,
        'volume12hrs': volume12hrs,
        'maintenanceSaline': maintenanceSaline,
        'dextroseVolume': dextroseVolume,
        'highConcVolume': dextroseMixing['highConcVolume'],
        'lowConcVolume': dextroseMixing['lowConcVolume'],
        'mixingInstructions': dextroseMixing['mixingInstructions'],
        'mixingPossible': dextroseMixing['isPossible'],
        'dropsPerMinute20': dropsPerMinute20,
        'highConcLabel': highConcLabel,
        'lowConcLabel': lowConcLabel,
        'desiredConcLabel': desiredConcLabel,
        'desiredConc': desiredConc,
        'electrolytes': electrolytes,
        'warnings': warnings,
        'recommendations': recommendations,
        'calculatedAt': DateTime.now(),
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
      _results = null;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _highConcController.dispose();
    _lowConcController.dispose();
    _desiredConcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Fluid Calculator'),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildInputCard(),
            if (_results != null) _buildSimpleResultsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Patient Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Patient Weight',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                      prefixIcon: const Icon(Icons.monitor_weight),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedWeightUnit,
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'kg', child: Text('kg')),
                      DropdownMenuItem(value: 'lbs', child: Text('lbs')),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedWeightUnit = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedMethod,
              decoration: InputDecoration(
                labelText: 'Method',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'holliday-segar',
                  child: Text('Holliday-Segar'),
                ),
                DropdownMenuItem(
                  value: 'surface-area',
                  child: Text('Body Surface Area'),
                ),
              ],
              onChanged: (value) => setState(() => _selectedMethod = value!),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Dextrose Preparation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _highConcController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Stock A (%)',
                      hintText: 'e.g., 40',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                      suffixText: '%',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _lowConcController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Stock B (%)',
                      hintText: 'e.g., 0',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                      suffixText: '%',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desiredConcController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Desired Concentration (%)',
                hintText: 'e.g., 10',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
                suffixText: '%',
                prefixIcon: const Icon(Icons.medical_services),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Example: D10 from D40 (Stock A=40, Stock B=0, Desired=10)',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _calculate,
                    icon: const Icon(Icons.calculate),
                    label: const Text('Calculate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.cardLight,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.refresh),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.greyMedium.withValues(alpha: 0.2),
                    foregroundColor: AppTheme.greyDark,
                    padding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleResultsCard() {
    final results = _results!;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fluid Requirements (8-Hour Shift)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 16),
            _buildFluidRow(
              '8-Hour Volume',
              '${results['volume8hrs'].toStringAsFixed(0)} ml',
              isHighlight: true,
            ),
            const SizedBox(height: 16),
            if (lowConc == 0) ...[
              // Stock B is NS - combine and show as one
              _buildFluidRow(
                '${results['highConcLabel']} (Stock A)',
                '${(results['highConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: 8),
              _buildFluidRow(
                'Normal Saline (NS)',
                '${((results['lowConcVolume'] + results['maintenanceSaline']) / 3).toStringAsFixed(0)} ml',
              ),
            ] else ...[
              // Stock B is not NS - show all separately
              _buildFluidRow(
                '${results['highConcLabel']} (Stock A)',
                '${(results['highConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: 8),
              _buildFluidRow(
                '${results['lowConcLabel']} (Stock B)',
                '${(results['lowConcVolume'] / 3).toStringAsFixed(0)} ml',
              ),
              const SizedBox(height: 8),
              _buildFluidRow(
                'Normal Saline',
                '${(results['maintenanceSaline'] / 3).toStringAsFixed(0)} ml',
              ),
            ],
            const SizedBox(height: 12),
            const SizedBox(height: 16),
            _buildFluidRow(
              'Drip Rate (20 drops/ml)',
              '${results['dropsPerMinute20'].toStringAsFixed(0)} drops/min',
            ),
            const SizedBox(height: 12),
            if (results['mixingPossible'] == true) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  results['mixingInstructions'],
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFluidRow(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
            color: isHighlight
                ? AppTheme.primaryColor.withValues(alpha: 0.9)
                : AppTheme.greyDark,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 14,
            fontWeight: FontWeight.bold,
            color: isHighlight
                ? AppTheme.primaryColor.withValues(alpha: 0.9)
                : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
