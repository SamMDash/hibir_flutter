import 'package:flutter/material.dart';
import '../../../widgets/calculator_widgets.dart';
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

  bool _showRuleOfNines = false;

  void calculateFluidResuscitation() {
    final weightValue = double.tryParse(_weightController.text);
    final burnAreaValue = double.tryParse(_burnAreaController.text);

    if (weightValue == null ||
        burnAreaValue == null ||
        weightValue <= 0 ||
        burnAreaValue <= 0) {
      setState(() {
        totalCrystalloid = null;
        rateFirst8Hours = null;
        rateNext16Hours = null;
      });
      return;
    }

    setState(() {
      // Parkland Formula: 4 mL * Weight (kg) * % TBSA (2nd & 3rd degree burns)
      totalCrystalloid = 4 * weightValue * burnAreaValue;
      // 50% given in first 8 hours (divided by 8)
      rateFirst8Hours = (totalCrystalloid! * 0.5) / 8;
      // 50% given in next 16 hours (divided by 16)
      rateNext16Hours = (totalCrystalloid! * 0.5) / 16;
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
    final weightVal = double.tryParse(_weightController.text) ?? 0;
    final isPediatric = weightVal > 0 && weightVal < 30;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Burn Resuscitation (Parkland)'),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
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
                    gradient: const LinearGradient(
                      colors: [AppTheme.errorColor, AppTheme.warningColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Parkland Burn Resuscitation & Fluid Titration',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Nyala',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Patient Information',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Patient Weight (kg)',
                            hintText: 'e.g., 65',
                            prefixIcon: Icon(Icons.monitor_weight_outlined),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _burnAreaController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                'Burn Area % TBSA (2nd & 3rd degree only)',
                            hintText: 'e.g., 25',
                            prefixIcon: const Icon(Icons.percent),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showRuleOfNines
                                    ? Icons.visibility_off
                                    : Icons.help_outline,
                              ),
                              tooltip: 'Rule of Nines Reference',
                              onPressed: () {
                                setState(() {
                                  _showRuleOfNines = !_showRuleOfNines;
                                });
                              },
                            ),
                          ),
                          onChanged: (_) => calculateFluidResuscitation(),
                        ),
                        if (_showRuleOfNines) ...[
                          const SizedBox(height: 12),
                          _buildRuleOfNinesGuide(context),
                        ],
                        const SizedBox(height: 20),
                        CalculatorActionRow(
                          onCalculate: calculateFluidResuscitation,
                          onReset: _clearAll,
                        ),
                      ],
                    ),
                  ),
                ),
                if (totalCrystalloid != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                            AppTheme.accentBlue.withValues(alpha: 0.03),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.water_drop,
                                color: AppTheme.primaryColor,
                                size: 26,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Resuscitation Fluid (Ringer\'s Lactate)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildFluidMetric(
                            title: 'Total 24-Hour Fluid (Parkland)',
                            value: '${totalCrystalloid!.toStringAsFixed(0)} mL',
                            subtitle:
                                '4 mL × ${weightVal.toStringAsFixed(1)} kg × ${_burnAreaController.text}% TBSA',
                            isPrimary: true,
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _buildFluidRateCard(
                                  title: 'First 8 Hours',
                                  totalMl: totalCrystalloid! * 0.5,
                                  ratePerHour: rateFirst8Hours!,
                                  color: AppTheme.errorColor,
                                  subtitle: '50% of total from burn time',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFluidRateCard(
                                  title: 'Next 16 Hours',
                                  totalMl: totalCrystalloid! * 0.5,
                                  ratePerHour: rateNext16Hours!,
                                  color: AppTheme.accentTeal,
                                  subtitle: 'Remaining 50%',
                                ),
                              ),
                            ],
                          ),
                          if (isPediatric) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.pediatricsColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppTheme.pediatricsColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.child_care,
                                        size: 18,
                                        color: AppTheme.pediatricsColor,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Pediatric Patient Alert (< 30 kg)',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: AppTheme.pediatricsColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Children have smaller glycogen stores and risk hypoglycemia! In addition to Ringer\'s Lactate resuscitation, add maintenance fluid containing 5% Dextrose (e.g., D5W in 0.45% Saline) via Holliday-Segar formula.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Divider(height: 28),
                          _buildClinicalTargetsSection(context, isPediatric),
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

  Widget _buildRuleOfNinesGuide(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.greyLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderColorLight),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rule of Nines (% TBSA for Adults):',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          SizedBox(height: 6),
          Text(
            '• Head & Neck: 9% (4.5% anterior, 4.5% posterior)\n'
            '• Anterior Trunk (Chest & Abdomen): 18%\n'
            '• Posterior Trunk (Upper & Lower Back): 18%\n'
            '• Each Upper Extremity: 9% (4.5% front, 4.5% back)\n'
            '• Each Lower Extremity: 18% (9% anterior, 9% posterior)\n'
            '• Perineum / Genitalia: 1%\n'
            '• Patient\'s Palm (with fingers): ~1% TBSA (useful for scattered burns)',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
          SizedBox(height: 4),
          Text(
            'Note: 1st degree burns (sunburn/superficial erythema without blisters) are NOT counted in TBSA.',
            style: TextStyle(
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
              color: AppTheme.greyDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFluidMetric({
    required String title,
    required String value,
    required String subtitle,
    bool isPrimary = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isPrimary ? 15 : 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: isPrimary ? 24 : 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _buildFluidRateCard({
    required String title,
    required double totalMl,
    required double ratePerHour,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${ratePerHour.toStringAsFixed(0)} mL/hr',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            'Total: ${totalMl.toStringAsFixed(0)} mL',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildClinicalTargetsSection(BuildContext context, bool isPediatric) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.monitor_heart, size: 20, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Text(
              'Resuscitation Endpoints & Monitoring',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          isPediatric
              ? '• Target Urine Output: 1.0 – 1.5 mL/kg/hr.\n'
                    '• Titration: Adjust fluid infusion rate up or down by 20–30% each hour based on hourly urine output.\n'
                    '• Timing: The 8-hour window is calculated from TIME OF BURN, not time of hospital arrival!\n'
                    '• Analgesia: IV Morphine (0.1 mg/kg) or Tramadol. Avoid IM injections in burns.\n'
                    '• Tetanus Prophylaxis: Tetanus Toxoid 0.5 mL IM + Tetanus Antitoxin (TAT 1500–3000 IU) if contaminated.'
              : '• Target Urine Output: 0.5 – 1.0 mL/kg/hr (approx. 30–50 mL/hr in an adult).\n'
                    '• In electrical burns with myoglobinuria: Aim for 1.5 – 2.0 mL/kg/hr (75–100 mL/hr) until urine clears.\n'
                    '• Titration: Adjust fluid infusion rate up or down by 20–30% each hour based on hourly urine output.\n'
                    '• Timing: The 8-hour window starts from TIME OF BURN INJURY, not hospital arrival!\n'
                    '• Avoid fluid creep: Over-resuscitation causes pulmonary edema and abdominal compartment syndrome.',
          style: const TextStyle(fontSize: 12, height: 1.4),
        ),
      ],
    );
  }
}
