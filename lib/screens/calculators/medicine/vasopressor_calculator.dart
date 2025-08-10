import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/theme.dart';

class VasopressorCalculator extends StatefulWidget {
  const VasopressorCalculator({super.key});

  @override
  State<VasopressorCalculator> createState() => _VasopressorCalculatorState();
}

class _VasopressorCalculatorState extends State<VasopressorCalculator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _drugAmountController = TextEditingController();
  final TextEditingController _fluidVolumeController = TextEditingController();
  final TextEditingController _doseController = TextEditingController();

  String _selectedDrug = 'epinephrine';
  String _calculationType = 'dose_to_rate'; // 'dose_to_rate' or 'rate_to_dose'
  Map<String, dynamic>? _results;

  final Map<String, Map<String, dynamic>> _drugInfo = {
    'epinephrine': {
      'name': 'Epinephrine (Adrenaline)',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '0.01-1.0',
      'concentration_mg': 1.0, // Standard concentration in mg
      'typical_volume_ml': 250, // Typical dilution volume
      'color': Colors.red,
      'description': 'First-line vasopressor for cardiac arrest and severe hypotension',
    },
    'norepinephrine': {
      'name': 'Norepinephrine (Noradrenaline)',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '0.01-3.0',
      'concentration_mg': 4.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': Colors.blue,
      'description': 'First-line vasopressor for distributive shock',
    },
    'dopamine': {
      'name': 'Dopamine',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '2-20',
      'concentration_mg': 200.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': Colors.green,
      'description': 'Used for hypotension with bradycardia or low cardiac output',
    },
    'dobutamine': {
      'name': 'Dobutamine',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '2.5-20',
      'concentration_mg': 250.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': Colors.orange,
      'description': 'Inotrope for heart failure with reduced ejection fraction',
    },
    'vasopressin': {
      'name': 'Vasopressin',
      'unit': 'units/min',
      'typical_dose_range': '0.01-0.04',
      'concentration_mg': 20.0, // 20 units
      'typical_volume_ml': 250,
      'color': Colors.purple,
      'description': 'Alternative vasopressor for distributive shock',
    },
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Set default values
    _drugAmountController.text = _drugInfo[_selectedDrug]!['concentration_mg'].toString();
    _fluidVolumeController.text = _drugInfo[_selectedDrug]!['typical_volume_ml'].toString();

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _weightController.dispose();
    _drugAmountController.dispose();
    _fluidVolumeController.dispose();
    _doseController.dispose();
    super.dispose();
  }

  void _calculateDoseToRate() {
    final weight = double.tryParse(_weightController.text);
    final drugAmount = double.tryParse(_drugAmountController.text);
    final fluidVolume = double.tryParse(_fluidVolumeController.text);
    final dose = double.tryParse(_doseController.text);

    if (weight == null || drugAmount == null || fluidVolume == null || dose == null ||
        weight <= 0 || drugAmount <= 0 || fluidVolume <= 0 || dose < 0) {
      setState(() {
        _results = null;
      });
      return;
    }

    // Calculate concentration in mcg/ml (or units/ml for vasopressin)
    double concentration;
    if (_selectedDrug == 'vasopressin') {
      concentration = (drugAmount * 1000) / fluidVolume; // units to milliunits/ml
    } else {
      concentration = (drugAmount * 1000) / fluidVolume; // mg to mcg/ml
    }

    // Calculate infusion rate in ml/hr
    double infusionRate;
    if (_selectedDrug == 'vasopressin') {
      infusionRate = (dose * 60 * 1000) / concentration; // units/min to ml/hr
    } else {
      infusionRate = (dose * weight * 60) / concentration; // mcg/kg/min to ml/hr
    }

    // Calculate daily drug consumption
    double dailyConsumption = (infusionRate * 24 * concentration) / 1000; // mg per day

    setState(() {
      _results = {
        'concentration': concentration,
        'infusion_rate': infusionRate,
        'daily_consumption': dailyConsumption,
        'calculation_type': 'dose_to_rate',
      };
    });
  }

  void _calculateRateToDose() {
    final weight = double.tryParse(_weightController.text);
    final drugAmount = double.tryParse(_drugAmountController.text);
    final fluidVolume = double.tryParse(_fluidVolumeController.text);
    final rate = double.tryParse(_doseController.text);

    if (weight == null || drugAmount == null || fluidVolume == null || rate == null ||
        weight <= 0 || drugAmount <= 0 || fluidVolume <= 0 || rate < 0) {
      setState(() {
        _results = null;
      });
      return;
    }

    // Calculate concentration in mcg/ml (or units/ml for vasopressin)
    double concentration;
    if (_selectedDrug == 'vasopressin') {
      concentration = (drugAmount * 1000) / fluidVolume; // units to milliunits/ml
    } else {
      concentration = (drugAmount * 1000) / fluidVolume; // mg to mcg/ml
    }

    // Calculate dose from infusion rate
    double dose;
    if (_selectedDrug == 'vasopressin') {
      dose = (rate * concentration) / (60 * 1000); // ml/hr to units/min
    } else {
      dose = (rate * concentration) / (weight * 60); // ml/hr to mcg/kg/min
    }

    // Calculate daily drug consumption
    double dailyConsumption = (rate * 24 * concentration) / 1000; // mg per day

    setState(() {
      _results = {
        'concentration': concentration,
        'dose': dose,
        'daily_consumption': dailyConsumption,
        'calculation_type': 'rate_to_dose',
      };
    });
  }

  void _calculate() {
    if (_calculationType == 'dose_to_rate') {
      _calculateDoseToRate();
    } else {
      _calculateRateToDose();
    }
  }

  void _onDrugChanged(String? newDrug) {
    if (newDrug != null) {
      setState(() {
        _selectedDrug = newDrug;
        _drugAmountController.text = _drugInfo[newDrug]!['concentration_mg'].toString();
        _fluidVolumeController.text = _drugInfo[newDrug]!['typical_volume_ml'].toString();
        _results = null;
      });
    }
  }

  String _getDoseUnit() {
    return _drugInfo[_selectedDrug]!['unit'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: AppBar(
        title: const Text(
          'Vasopressor Calculator',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Nyala',
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 20),
              _buildCalculationTypeCard(),
              const SizedBox(height: 20),
              _buildDrugSelectionCard(),
              const SizedBox(height: 20),
              _buildInputCard(),
              const SizedBox(height: 20),
              _buildCalculateButton(),
              if (_results != null) ...[
                const SizedBox(height: 20),
                _buildResultsCard(),
              ],
              const SizedBox(height: 20),
              _buildNotesCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shadowColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.water_drop,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Vasopressor & Inotrope\nCalculator',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Nyala',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Calculate drip rates and doses for shock medications',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontFamily: 'Nyala',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalculationTypeCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calculation Type',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Dose → Rate'),
                  subtitle: const Text('Calculate infusion rate from dose'),
                  value: 'dose_to_rate',
                  groupValue: _calculationType,
                  onChanged: (value) {
                    setState(() {
                      _calculationType = value!;
                      _results = null;
                    });
                  },
                  activeColor: AppTheme.primaryColor,
                  contentPadding: EdgeInsets.zero,
                ),
                RadioListTile<String>(
                  title: const Text('Rate → Dose'),
                  subtitle: const Text('Calculate dose from infusion rate'),
                  value: 'rate_to_dose',
                  groupValue: _calculationType,
                  onChanged: (value) {
                    setState(() {
                      _calculationType = value!;
                      _results = null;
                    });
                  },
                  activeColor: AppTheme.primaryColor,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrugSelectionCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Medication',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedDrug,
              decoration: InputDecoration(
                labelText: 'Medication',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: Icon(
                  Icons.medication,
                  color: _drugInfo[_selectedDrug]!['color'],
                ),
              ),
              isExpanded: true,
              items: _drugInfo.keys.map((drug) {
                final info = _drugInfo[drug]!;
                return DropdownMenuItem<String>(
                  value: drug,
                  child: Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          info['name'],
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          'Range: ${info['typical_dose_range']} ${info['unit']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              onChanged: _onDrugChanged,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _drugInfo[_selectedDrug]!['color'].withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _drugInfo[_selectedDrug]!['color'].withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                _drugInfo[_selectedDrug]!['description'],
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Input Parameters',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                fontFamily: 'Nyala',
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedDrug != 'vasopressin')
              _buildTextField(
                controller: _weightController,
                label: 'Patient Weight (kg)',
                icon: Icons.scale,
                keyboardType: TextInputType.number,
              ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _drugAmountController,
              label: _selectedDrug == 'vasopressin' 
                  ? 'Drug Amount (units)' 
                  : 'Drug Amount (mg)',
              icon: Icons.medical_services,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _fluidVolumeController,
              label: 'Total Fluid Volume (ml)',
              icon: Icons.local_drink,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _doseController,
              label: _calculationType == 'dose_to_rate'
                  ? 'Desired Dose (${_getDoseUnit()})'
                  : 'Infusion Rate (ml/hr)',
              icon: _calculationType == 'dose_to_rate' 
                  ? Icons.speed 
                  : Icons.av_timer,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required TextInputType keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        prefixIcon: Icon(icon),
      ),
      keyboardType: keyboardType,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      onChanged: (_) {
        setState(() {
          _results = null;
        });
      },
    );
  }

  Widget _buildCalculateButton() {
    return ElevatedButton(
      onPressed: _calculate,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 3,
      ),
      child: Text(
        'Calculate',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          fontFamily: 'Nyala',
        ),
      ),
    );
  }

  Widget _buildResultsCard() {
    if (_results == null) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Colors.green.shade50,
              Colors.green.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green.shade700,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Calculation Results',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                      fontFamily: 'Nyala',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildResultRow(
                'Concentration:',
                _selectedDrug == 'vasopressin'
                    ? '${_results!['concentration'].toStringAsFixed(2)} milliunits/ml'
                    : '${_results!['concentration'].toStringAsFixed(2)} mcg/ml',
              ),
              if (_results!['calculation_type'] == 'dose_to_rate') ...[
                _buildResultRow(
                  'Infusion Rate:',
                  '${_results!['infusion_rate'].toStringAsFixed(2)} ml/hr',
                ),
              ] else ...[
                _buildResultRow(
                  'Calculated Dose:',
                  '${_results!['dose'].toStringAsFixed(3)} ${_getDoseUnit()}',
                ),
              ],
              _buildResultRow(
                'Daily Drug Consumption:',
                _selectedDrug == 'vasopressin'
                    ? '${_results!['daily_consumption'].toStringAsFixed(2)} units/day'
                    : '${_results!['daily_consumption'].toStringAsFixed(2)} mg/day',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Text(
                  'Normal range: ${_drugInfo[_selectedDrug]!['typical_dose_range']} ${_getDoseUnit()}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontFamily: 'Nyala',
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
              fontFamily: 'Nyala',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.orange.shade50,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning,
                      color: Colors.orange.shade700,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Important Clinical Notes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade700,
                      fontFamily: 'Nyala',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildNote('• Always verify calculations and concentrations before administration'),
              _buildNote('• Monitor vital signs, ECG, and end-organ perfusion continuously'),
              _buildNote('• Use central venous access for vasopressors when possible'),
              _buildNote('• Titrate to clinical response and hemodynamic goals'),
              _buildNote('• Consider fluid resuscitation before vasopressor initiation'),
              _buildNote('• This calculator is for educational purposes only'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  '⚠️ CRITICAL: Always double-check calculations with pharmacy and follow institutional protocols. Vasopressors are high-alert medications.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNote(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: AppTheme.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}
