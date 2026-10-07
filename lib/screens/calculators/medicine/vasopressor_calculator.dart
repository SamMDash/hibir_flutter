import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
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
      'color': AppTheme.errorColor,
      'description':
          'First-line vasopressor for cardiac arrest and severe hypotension',
    },
    'norepinephrine': {
      'name': 'Norepinephrine (Noradrenaline)',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '0.01-3.0',
      'concentration_mg': 4.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': AppTheme.accentBlue,
      'description': 'First-line vasopressor for distributive shock',
    },
    'dopamine': {
      'name': 'Dopamine',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '2-20',
      'concentration_mg': 200.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': AppTheme.successColor,
      'description':
          'Used for hypotension with bradycardia or low cardiac output',
    },
    'dobutamine': {
      'name': 'Dobutamine',
      'unit': 'mcg/kg/min',
      'typical_dose_range': '2.5-20',
      'concentration_mg': 250.0, // Standard concentration in mg
      'typical_volume_ml': 250,
      'color': AppTheme.warningColor,
      'description':
          'Inotrope for heart failure with reduced ejection fraction',
    },
    'vasopressin': {
      'name': 'Vasopressin',
      'unit': 'units/min',
      'typical_dose_range': '0.01-0.04',
      'concentration_mg': 20.0, // 20 units
      'typical_volume_ml': 250,
      'color': AppTheme.pediatricsColor,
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
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    // Set default values
    _drugAmountController.text = _drugInfo[_selectedDrug]!['concentration_mg']
        .toString();
    _fluidVolumeController.text = _drugInfo[_selectedDrug]!['typical_volume_ml']
        .toString();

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

    // Validate inputs - weight not required for vasopressin
    bool isValidWeight =
        _selectedDrug == 'vasopressin' || (weight != null && weight > 0);

    if (!isValidWeight ||
        drugAmount == null ||
        fluidVolume == null ||
        dose == null ||
        drugAmount <= 0 ||
        fluidVolume <= 0 ||
        dose < 0) {
      setState(() {
        _results = {
          'error': true,
          'message': _getValidationErrorMessage(
            weight,
            drugAmount,
            fluidVolume,
            dose,
          ),
        };
      });
      return;
    }

    try {
      // Calculate concentration in mcg/ml (or units/ml for vasopressin)
      double concentration;
      if (_selectedDrug == 'vasopressin') {
        concentration =
            (drugAmount * 1000) / fluidVolume; // units to milliunits/ml
      } else {
        concentration = (drugAmount * 1000) / fluidVolume; // mg to mcg/ml
      }

      // Calculate infusion rate in ml/hr
      double infusionRate;
      if (_selectedDrug == 'vasopressin') {
        infusionRate = (dose * 60 * 1000) / concentration; // units/min to ml/hr
      } else {
        infusionRate =
            (dose * weight! * 60) / concentration; // mcg/kg/min to ml/hr
      }

      // Calculate daily drug consumption
      double dailyConsumption =
          (infusionRate * 24 * concentration) / 1000; // mg per day

      setState(() {
        _results = {
          'concentration': concentration,
          'infusion_rate': infusionRate,
          'daily_consumption': dailyConsumption,
          'calculation_type': 'dose_to_rate',
        };
      });
    } catch (e) {
      setState(() {
        _results = {
          'error': true,
          'message':
              'Calculation error. Please check your inputs and try again.',
        };
      });
    }
  }

  String _getValidationErrorMessage(
    double? weight,
    double? drugAmount,
    double? fluidVolume,
    double? dose,
  ) {
    if (_selectedDrug != 'vasopressin' && (weight == null || weight <= 0)) {
      return 'Please enter a valid patient weight (greater than 0).';
    }
    if (drugAmount == null || drugAmount <= 0) {
      return 'Please enter a valid drug amount (greater than 0).';
    }
    if (fluidVolume == null || fluidVolume <= 0) {
      return 'Please enter a valid fluid volume (greater than 0).';
    }
    if (dose == null || dose < 0) {
      return 'Please enter a valid dose (0 or greater).';
    }
    return 'Please check all input values and try again.';
  }

  void _calculateRateToDose() {
    final weight = double.tryParse(_weightController.text);
    final drugAmount = double.tryParse(_drugAmountController.text);
    final fluidVolume = double.tryParse(_fluidVolumeController.text);
    final rate = double.tryParse(_doseController.text);

    // Validate inputs - weight not required for vasopressin
    bool isValidWeight =
        _selectedDrug == 'vasopressin' || (weight != null && weight > 0);

    if (!isValidWeight ||
        drugAmount == null ||
        fluidVolume == null ||
        rate == null ||
        drugAmount <= 0 ||
        fluidVolume <= 0 ||
        rate < 0) {
      setState(() {
        _results = {
          'error': true,
          'message': _getValidationErrorMessage(
            weight,
            drugAmount,
            fluidVolume,
            rate,
          ),
        };
      });
      return;
    }

    try {
      // Calculate concentration in mcg/ml (or units/ml for vasopressin)
      double concentration;
      if (_selectedDrug == 'vasopressin') {
        concentration =
            (drugAmount * 1000) / fluidVolume; // units to milliunits/ml
      } else {
        concentration = (drugAmount * 1000) / fluidVolume; // mg to mcg/ml
      }

      // Calculate dose from infusion rate
      double dose;
      if (_selectedDrug == 'vasopressin') {
        dose = (rate * concentration) / (60 * 1000); // ml/hr to units/min
      } else {
        dose = (rate * concentration) / (weight! * 60); // ml/hr to mcg/kg/min
      }

      // Calculate daily drug consumption
      double dailyConsumption =
          (rate * 24 * concentration) / 1000; // mg per day

      setState(() {
        _results = {
          'concentration': concentration,
          'dose': dose,
          'daily_consumption': dailyConsumption,
          'calculation_type': 'rate_to_dose',
        };
      });
    } catch (e) {
      setState(() {
        _results = {
          'error': true,
          'message':
              'Calculation error. Please check your inputs and try again.',
        };
      });
    }
  }

  void _calculate() {
    // Clear any previous results
    setState(() {
      _results = null;
    });

    // Show loading state briefly
    setState(() {
      _results = {'loading': true};
    });

    // Perform calculation after a brief delay to show loading state
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_calculationType == 'dose_to_rate') {
        _calculateDoseToRate();
      } else {
        _calculateRateToDose();
      }
    });
  }

  void _onDrugChanged(String? newDrug) {
    if (newDrug != null) {
      setState(() {
        _selectedDrug = newDrug;
        _drugAmountController.text = _drugInfo[newDrug]!['concentration_mg']
            .toString();
        _fluidVolumeController.text = _drugInfo[newDrug]!['typical_volume_ml']
            .toString();
        _results = null;
      });
    }
  }

  String _getDoseUnit() {
    return _drugInfo[_selectedDrug]!['unit'];
  }

  void _reset() {
    setState(() {
      _weightController.clear();
      _drugAmountController.clear();
      _fluidVolumeController.clear();
      _doseController.clear();
      _results = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.medicineColor;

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
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _reset,
                    tooltip: 'Reset form',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Vasopressor Calculator',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          color.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spaceMd,
                                  vertical: AppTheme.spaceXs),
                              decoration: BoxDecoration(
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🩺 Internal Medicine • Critical Care',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Calculate drip rates and doses for shock medications',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCalculationTypeCard(),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildDrugSelectionCard(),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildInputCard(),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildCalculateButton(),
                        if (_results != null) ...[
                          const SizedBox(height: AppTheme.spaceLg),
                          _buildResultsCard(),
                        ],
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildNotesCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildCalculationTypeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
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
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'dose_to_rate',
                    label: Text('Dose → Rate'),
                    icon: Icon(Icons.trending_up, size: 18),
                  ),
                  ButtonSegment<String>(
                    value: 'rate_to_dose',
                    label: Text('Rate → Dose'),
                    icon: Icon(Icons.speed, size: 18),
                  ),
                ],
                selected: {_calculationType},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _calculationType = newSelection.first;
                    _results = null;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrugSelectionCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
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
            const SizedBox(height: AppTheme.spaceLg),
            DropdownButtonFormField<String>(
              initialValue: _selectedDrug,
              decoration: InputDecoration(
                labelText: 'Medication',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                prefixIcon: Icon(
                  Icons.medication,
                  color: _drugInfo[_selectedDrug]!['color'],
                ),
              ),
              isExpanded: true,
              menuMaxHeight: 200,
              items: _drugInfo.keys.map((drug) {
                final info = _drugInfo[drug]!;
                return DropdownMenuItem<String>(
                  value: drug,
                  child: Text(
                    info['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _onDrugChanged,
            ),
            const SizedBox(height: AppTheme.spaceMd),
            // Show selected drug details below dropdown
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: _drugInfo[_selectedDrug]!['color'].withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(
                  color: _drugInfo[_selectedDrug]!['color'].withValues(
                    alpha: 0.3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Range: ${_drugInfo[_selectedDrug]!['typical_dose_range']} ${_drugInfo[_selectedDrug]!['unit']}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _drugInfo[_selectedDrug]!['color'],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    _drugInfo[_selectedDrug]!['description'],
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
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
            const SizedBox(height: AppTheme.spaceLg),
            // Only show weight input for non-vasopressin drugs
            if (_selectedDrug != 'vasopressin') ...[
              _buildTextField(
                controller: _weightController,
                label: 'Patient Weight (kg)',
                icon: Icons.scale,
                keyboardType: TextInputType.number,
                hintText: 'Enter patient weight',
                helperText: 'Weight is required for dose calculations',
              ),
              const SizedBox(height: AppTheme.spaceLg),
            ],
            _buildTextField(
              controller: _drugAmountController,
              label: _selectedDrug == 'vasopressin'
                  ? 'Drug Amount (units)'
                  : 'Drug Amount (mg)',
              icon: Icons.medical_services,
              keyboardType: TextInputType.number,
              hintText: _selectedDrug == 'vasopressin'
                  ? 'e.g., 20 units'
                  : 'e.g., ${_drugInfo[_selectedDrug]!['concentration_mg']} mg',
              helperText: 'Total amount of drug in the solution',
            ),
            const SizedBox(height: AppTheme.spaceLg),
            _buildTextField(
              controller: _fluidVolumeController,
              label: 'Total Fluid Volume (ml)',
              icon: Icons.local_drink,
              keyboardType: TextInputType.number,
              hintText: 'e.g., 250 ml',
              helperText: 'Total volume of the diluted solution',
            ),
            const SizedBox(height: AppTheme.spaceLg),
            _buildTextField(
              controller: _doseController,
              label: _calculationType == 'dose_to_rate'
                  ? 'Desired Dose (${_getDoseUnit()})'
                  : 'Infusion Rate (ml/hr)',
              icon: _calculationType == 'dose_to_rate'
                  ? Icons.speed
                  : Icons.av_timer,
              keyboardType: TextInputType.number,
              hintText: _calculationType == 'dose_to_rate'
                  ? 'Enter desired dose'
                  : 'Enter infusion rate',
              helperText: _calculationType == 'dose_to_rate'
                  ? 'Target dose to achieve'
                  : 'Current pump rate in ml/hr',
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
    String? hintText,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        helperMaxLines: 2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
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
        padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceLg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
        elevation: 2,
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

    // Show loading state
    if (_results!.containsKey('loading')) {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            gradient: LinearGradient(
              colors: [
                AppTheme.accentBlue.withValues(alpha: 0.1),
                AppTheme.accentBlue.withValues(alpha: 0.15),
              ],
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: AppTheme.spaceLg),
                  Text(
                    'Calculating...',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Show error state
    if (_results!.containsKey('error') && _results!['error'] == true) {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            gradient: LinearGradient(
              colors: [
                AppTheme.errorColor.withValues(alpha: 0.1),
                AppTheme.errorColor.withValues(alpha: 0.15),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spaceSm),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        color: AppTheme.errorColor.withValues(alpha: 0.9),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: Text(
                        'Input Error',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.errorColor.withValues(alpha: 0.9),
                          fontFamily: 'Nyala',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceLg),
                Text(
                  _results!['message'] ??
                      'Please check your inputs and try again.',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.errorColor.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          gradient: LinearGradient(
            colors: [
              AppTheme.successColor.withValues(alpha: 0.1),
              AppTheme.successColor.withValues(alpha: 0.15),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceSm),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: AppTheme.successColor.withValues(alpha: 0.9),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: Text(
                      'Calculation Results',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.successColor.withValues(alpha: 0.9),
                        fontFamily: 'Nyala',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),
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
              const SizedBox(height: AppTheme.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(
                    color: AppTheme.warningColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.warningColor.withValues(alpha: 0.9),
                      size: 16,
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Expanded(
                      child: Text(
                        'Normal range: ${_drugInfo[_selectedDrug]!['typical_dose_range']} ${_getDoseUnit()}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.warningColor.withValues(alpha: 0.9),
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
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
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
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          color: AppTheme.warningColor.withValues(alpha: 0.1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceSm),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning,
                      color: AppTheme.warningColor.withValues(alpha: 0.9),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceMd),
                  Text(
                    'Important Clinical Notes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.warningColor.withValues(alpha: 0.9),
                      fontFamily: 'Nyala',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),
              _buildNote(
                '• Always verify calculations and concentrations before administration',
              ),
              _buildNote(
                '• Monitor vital signs, ECG, and end-organ perfusion continuously',
              ),
              _buildNote(
                '• Use central venous access for vasopressors when possible',
              ),
              _buildNote(
                '• Titrate to clinical response and hemodynamic goals',
              ),
              _buildNote(
                '• Consider fluid resuscitation before vasopressor initiation',
              ),
              _buildNote('• This calculator is for educational purposes only'),
              const SizedBox(height: AppTheme.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(
                    color: AppTheme.errorColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  '⚠️ CRITICAL: Always double-check calculations with pharmacy and follow institutional protocols. Vasopressors are high-alert medications.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.errorColor.withValues(alpha: 0.9),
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
      padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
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
