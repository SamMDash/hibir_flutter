import 'package:flutter/material.dart';

class MaintenanceFluidCalculator extends StatefulWidget {
  const MaintenanceFluidCalculator({super.key});

  @override
  State<MaintenanceFluidCalculator> createState() =>
      _MaintenanceFluidCalculatorState();
}

class _MaintenanceFluidCalculatorState
    extends State<MaintenanceFluidCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _highConcController = TextEditingController();
  final TextEditingController _lowConcController = TextEditingController();
  final TextEditingController _desiredConcController = TextEditingController();

  String _selectedMethod = 'holliday-segar';
  String _selectedWeightUnit = 'kg';
  String _selectedPreparation = 'D10 from D40 + NS'; // Default preparation
  bool _showAdvancedOptions = false;
  Map<String, dynamic>? _results;

  @override
  void initState() {
    super.initState();
    // Set default preparation values
    _setDefaultPreparation();
  }

  void _setDefaultPreparation() {
    // Set default to "D10 from D40 + NS"
    _highConcController.text = '40.0';
    _lowConcController.text = '0.0';
    _desiredConcController.text = '10.0';
  }

  void _checkForCustomPreparation() {
    // Check if current values match any preset preparation
    final highConc = double.tryParse(_highConcController.text) ?? 0;
    final lowConc = double.tryParse(_lowConcController.text) ?? 0;
    final desiredConc = double.tryParse(_desiredConcController.text) ?? 0;

    final preparations = getCommonPreparations();
    bool foundMatch = false;

    for (final prep in preparations) {
      if (prep['name'] != 'Custom' &&
          prep['high'] == highConc &&
          prep['low'] == lowConc &&
          prep['desired'] == desiredConc) {
        setState(() {
          _selectedPreparation = prep['name'];
        });
        foundMatch = true;
        break;
      }
    }

    if (!foundMatch) {
      setState(() {
        _selectedPreparation = 'Custom';
      });
    }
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

    // Enhanced dextrose mixing calculations
    final dextroseMixing = calculateDextroseMixing(
      dextroseVolume,
      highConc,
      lowConc,
      desiredConc,
    );

    // Calculate IV drip rates (using standard drop factors)
    final dropsPerMinute20 = (hourlyRate * 20) / 60; // 20 drops/ml
    final dropsPerMinute15 = (hourlyRate * 15) / 60; // 15 drops/ml (macro drip)
    final dropsPerMinute60 = (hourlyRate * 60) / 60; // 60 drops/ml (micro drip)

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
        'dropsPerMinute15': dropsPerMinute15,
        'dropsPerMinute60': dropsPerMinute60,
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
      _ageController.clear();
      _results = null;
      _selectedPreparation = 'D10 from D40 + NS'; // Reset to default
      _setDefaultPreparation(); // Set default preparation values
      // Reset to defaults but keep user preferences for method and units
    });
  }

  void _toggleAdvancedOptions() {
    setState(() {
      _showAdvancedOptions = !_showAdvancedOptions;
    });
  }

  @override
  void dispose() {
    _weightController.dispose();
    _ageController.dispose();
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF6366F1).withValues(alpha: 0.03),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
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
                      const Color(0xFF6366F1).withValues(alpha: 0.15),
                      const Color(0xFF6366F1).withValues(alpha: 0.05),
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
                            const Color(0xFF6366F1),
                            const Color(0xFF4F46E5),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF6366F1,
                            ).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.local_hospital,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Maintenance Fluid Calculator',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pediatric fluid requirements with Holliday-Segar & surface area methods',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: _buildInputCard(),
              ),
              if (_results != null) _buildDetailedResultsCard(),
              if (_results != null)
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildDisclaimerCard(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title section
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E40AF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.monitor_weight,
                  color: Color(0xFF1E40AF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Patient Information & Fluid Parameters',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                  fontSize: 18,
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Enter patient details to calculate maintenance fluid requirements',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'Nyala',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Weight input with unit selection
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Patient Weight',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.monitor_weight),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.8),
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.8),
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

          const SizedBox(height: 16),

          // Calculation method selection
          DropdownButtonFormField<String>(
            initialValue: _selectedMethod,
            decoration: InputDecoration(
              labelText: 'Calculation Method',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.calculate),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.8),
            ),
            items: const [
              DropdownMenuItem(
                value: 'holliday-segar',
                child: Text('Holliday-Segar Method (Standard)'),
              ),
              DropdownMenuItem(
                value: 'surface-area',
                child: Text('Body Surface Area Method'),
              ),
            ],
            onChanged: (value) => setState(() => _selectedMethod = value!),
          ),

          const SizedBox(height: 16),
          const Divider(),

          // Dextrose preparation section
          Row(
            children: [
              Icon(Icons.science, color: Colors.orange.shade700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dextrose Preparation Options',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _toggleAdvancedOptions,
                icon: Icon(
                  _showAdvancedOptions ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(
                  _showAdvancedOptions ? 'Hide' : 'Custom',
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade50,
                  foregroundColor: Colors.orange.shade700,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),

          if (_showAdvancedOptions) ...[
            const SizedBox(height: 12),

            // Quick preparation presets
            Text(
              'Common Preparations:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: getCommonPreparations().map((prep) {
                final bool isSelected = _selectedPreparation == prep['name'];

                return ActionChip(
                  label: Text(
                    prep['name'],
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? Colors.white
                          : (prep['name'] == 'Custom'
                                ? Colors.grey.shade700
                                : Colors.blue.shade700),
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedPreparation = prep['name'];
                      if (prep['name'] == 'Custom') {
                        // Clear all fields for custom entry
                        _highConcController.clear();
                        _lowConcController.clear();
                        _desiredConcController.clear();
                      } else {
                        _highConcController.text = prep['high'].toString();
                        _lowConcController.text = prep['low'].toString();
                        _desiredConcController.text = prep['desired']
                            .toString();
                      }
                    });
                  },
                  backgroundColor: isSelected
                      ? (prep['name'] == 'Custom'
                            ? Colors.orange.shade600
                            : Colors.blue.shade600)
                      : (prep['name'] == 'Custom'
                            ? Colors.grey.shade200
                            : Colors.blue.shade50),
                  side: isSelected
                      ? BorderSide(
                          color: prep['name'] == 'Custom'
                              ? Colors.orange.shade800
                              : Colors.blue.shade800,
                          width: 2,
                        )
                      : null,
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Custom concentration inputs
            Text(
              'Available Stock Solutions:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade600,
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _highConcController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _checkForCustomPreparation(),
                    decoration: InputDecoration(
                      labelText: 'Higher Concentration',
                      hintText: 'e.g., 50 (for D50%)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixText: '%',
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lowConcController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => _checkForCustomPreparation(),
                    decoration: InputDecoration(
                      labelText: 'Lower Concentration',
                      hintText: 'e.g., 0 (for NS)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixText: '%',
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'Desired Final Concentration:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade600,
              ),
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: _desiredConcController,
              keyboardType: TextInputType.number,
              onChanged: (value) => _checkForCustomPreparation(),
              decoration: InputDecoration(
                labelText: 'Target Concentration',
                hintText: 'e.g., 10 (for D10%)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: '%',
                prefixIcon: const Icon(Icons.my_location),
                isDense: true,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.8),
              ),
            ),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: Colors.amber.shade700,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Clinical Tips:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '• D5% is commonly used for maintenance in adults\n'
                    '• D10% is preferred for pediatric patients\n'
                    '• D40% is widely available in hospitals as stock solution\n'
                    '• D50% and D25% are also common stock solutions\n'
                    '• Always verify calculations before administration',
                    style: TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade600,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Using default D10% preparation from D40% and NS.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _calculate,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calculate Fluids'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: _clearAll,
                icon: const Icon(Icons.refresh),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedResultsCard() {
    final results = _results!;
    final electrolytes = results['electrolytes'] as Map<String, double>;
    final recommendations = results['recommendations'] as List<String>;
    final warnings = results['warnings'] as List<String>;

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title - matching ObGyn style
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_hospital,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fluid Calculation Results',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D4ED8),
                        letterSpacing: -0.5,
                        fontFamily: 'Nyala',
                      ),
                    ),
                    Text(
                      'Method: ${results['method'] == 'holliday-segar' ? 'Holliday-Segar' : 'Body Surface Area'} | Weight: ${results['weight'].toStringAsFixed(1)} kg',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Nyala',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Clinical Alerts/Warnings
          if (warnings.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade200, width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Clinical Alerts:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...warnings.map(
                    (warning) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        warning,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Primary Results
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Total Daily Volume',
                  '${results['totalMF'].toStringAsFixed(0)} ml/24hrs',
                  isHighlight: true,
                ),
                _buildResultRow(
                  'Hourly Rate',
                  '${results['hourlyRate'].toStringAsFixed(1)} ml/hr',
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  '4-Hour Volume',
                  '${results['volume4hrs'].toStringAsFixed(1)} ml',
                ),
                _buildResultRow(
                  '8-Hour Volume',
                  '${results['volume8hrs'].toStringAsFixed(1)} ml',
                ),
                _buildResultRow(
                  '12-Hour Volume',
                  '${results['volume12hrs'].toStringAsFixed(1)} ml',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // IV Drip Rates
          Text(
            'IV Drip Rates:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Macro Drip (15 drops/ml)',
                  '${results['dropsPerMinute15'].toStringAsFixed(1)} drops/min',
                ),
                _buildResultRow(
                  'Standard Drip (20 drops/ml)',
                  '${results['dropsPerMinute20'].toStringAsFixed(1)} drops/min',
                ),
                _buildResultRow(
                  'Micro Drip (60 drops/ml)',
                  '${results['dropsPerMinute60'].toStringAsFixed(1)} drops/min',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Detailed Fluid Composition & Mixing Instructions
          Text(
            'Fluid Composition & Mixing Instructions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade700,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 16),

          // Fluid Composition
          Text(
            'Total Fluid Breakdown:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade600,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Maintenance Saline (0.45% NaCl)',
                  '${results['maintenanceSaline'].toStringAsFixed(0)} ml',
                ),
                _buildResultRow(
                  'Dextrose Solution (${results['desiredConcLabel']})',
                  '${results['dextroseVolume'].toStringAsFixed(0)} ml',
                ),
              ],
            ),
          ),

          if (results['mixingPossible'] == true &&
              results['highConcVolume'] > 0) ...[
            const SizedBox(height: 16),
            Text(
              'Dextrose Component Volumes:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade600,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 8),

            // Daily volumes
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '24-Hour Volumes:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildResultRow(
                    '${results['highConcLabel']}',
                    '${results['highConcVolume'].toStringAsFixed(1)} ml',
                  ),
                  _buildResultRow(
                    'Normal Saline Required',
                    '${(results['lowConcVolume'] + results['maintenanceSaline']).toStringAsFixed(1)} ml',
                  ),
                  _buildResultRow(
                    'Total Mixed Volume',
                    '${(results['highConcVolume'] + results['lowConcVolume']).toStringAsFixed(1)} ml',
                  ),
                ],
              ),
            ),

            // 8-hour volumes
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '8-Hour Shift Volumes:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildResultRow(
                    '${results['highConcLabel']}',
                    '${(results['highConcVolume'] / 3).toStringAsFixed(1)} ml',
                  ),
                  _buildResultRow(
                    'Normal Saline Required',
                    '${((results['lowConcVolume'] + results['maintenanceSaline']) / 3).toStringAsFixed(1)} ml',
                  ),
                  _buildResultRow(
                    'Total Mixed Volume',
                    '${((results['highConcVolume'] + results['lowConcVolume']) / 3).toStringAsFixed(1)} ml',
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          // Clinical Recommendations
          if (recommendations.isNotEmpty) ...[
            Text(
              'Clinical Recommendations:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade700,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: recommendations
                    .map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          rec,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.purple.shade600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Electrolyte Requirements
          Text(
            'Daily Electrolyte Requirements:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade700,
              fontFamily: 'Nyala',
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Sodium (Na⁺)',
                  '${electrolytes['sodium']!.toStringAsFixed(1)} mEq/day',
                ),
                _buildResultRow(
                  'Potassium (K⁺)',
                  '${electrolytes['potassium']!.toStringAsFixed(1)} mEq/day',
                ),
                _buildResultRow(
                  'Chloride (Cl⁻)',
                  '${electrolytes['chloride']!.toStringAsFixed(1)} mEq/day',
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Calculated at: ${DateTime.now().toString().substring(0, 19)}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200, width: 1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Text(
                'Important Medical Disclaimer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This calculator is for educational and reference purposes only. Always consider:\n'
            '• Patient\'s clinical condition and comorbidities\n'
            '• Ongoing fluid losses and requirements\n'
            '• Laboratory values and electrolyte status\n'
            '• Institutional protocols and guidelines\n'
            '• Individual patient factors and contraindications\n\n'
            'Clinical judgment should always supersede calculator results. '
            'Consult appropriate medical personnel for patient care decisions.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.red.shade700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isHighlight ? 15 : 14,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? Colors.blue.shade700 : null,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isHighlight ? 15 : 14,
                fontWeight: FontWeight.bold,
                color: isHighlight ? Colors.blue.shade700 : null,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
