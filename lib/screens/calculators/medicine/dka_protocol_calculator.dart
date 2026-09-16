import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class DkaProtocolCalculator extends StatefulWidget {
  const DkaProtocolCalculator({super.key});

  @override
  State<DkaProtocolCalculator> createState() => _DkaProtocolCalculatorState();
}

class _DkaProtocolCalculatorState extends State<DkaProtocolCalculator> {
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _glucoseController = TextEditingController();
  final TextEditingController _potassiumController = TextEditingController();

  bool isPediatric = false;
  int insulinDeliveryMode = 0; // 0 = Low-Dose Hourly IM/SC (District Hospital standard), 1 = IV Infusion Pump

  double? get weight => double.tryParse(_weightController.text.trim());
  double? get glucose => double.tryParse(_glucoseController.text.trim());
  double? get potassium => double.tryParse(_potassiumController.text.trim());

  @override
  void dispose() {
    _weightController.dispose();
    _glucoseController.dispose();
    _potassiumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = weight;
    final glu = glucose;
    final k = potassium;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DKA Management Protocol'),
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
                  AppTheme.accentBlue.withValues(alpha: 0.1),
                  AppTheme.errorColor.withValues(alpha: 0.08),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFFDC2626)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.monitor_heart, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Diabetic Ketoacidosis (DKA) Fluid, Insulin & Potassium Protocol',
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
                const SizedBox(height: 14),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Adult DKA')),
                    ButtonSegment(value: true, label: Text('Pediatric DKA (< 15 Yrs)')),
                  ],
                  selected: {isPediatric},
                  onSelectionChanged: (s) => setState(() => isPediatric = s.first),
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
                          'Patient Clinical Values',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Patient Weight (kg) *',
                            hintText: 'e.g., 60',
                            prefixIcon: Icon(Icons.monitor_weight_outlined),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _glucoseController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Blood Glucose (mg/dL)',
                                  hintText: 'e.g., 420',
                                  prefixIcon: Icon(Icons.bloodtype_outlined),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _potassiumController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Serum K⁺ (mEq/L)',
                                  hintText: 'e.g., 4.2',
                                  prefixIcon: Icon(Icons.science_outlined),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Insulin Delivery Mode:',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Hourly IM/SC (Standard)')),
                            ButtonSegment(value: 1, label: Text('IV Infusion Pump')),
                          ],
                          selected: {insulinDeliveryMode},
                          onSelectionChanged: (s) => setState(() => insulinDeliveryMode = s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                if (w != null && w > 0) ...[
                  const SizedBox(height: 16),
                  _buildDKAActionCards(context, w, glu, k),
                ] else ...[
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Enter patient weight above to calculate exact fluid rates and insulin units.'),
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

  Widget _buildDKAActionCards(BuildContext context, double w, double? glu, double? k) {
    final theme = Theme.of(context);

    // Insulin calculations
    final hourlyInsulinUnits = (0.1 * w);

    // Potassium safety checks
    final bool isSevereHypokalemia = k != null && k < 3.3;
    final bool isNormalK = k != null && k >= 3.3 && k <= 5.2;
    final bool isHyperkalemia = k != null && k > 5.2;

    return Column(
      children: [
        // 1. Potassium Safety Alert
        if (isSevereHypokalemia) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.errorColor, width: 1.5),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning, color: AppTheme.errorColor, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CRITICAL ALERT: HOLD INSULIN!',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.errorColor),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Serum K⁺ is < 3.3 mEq/L! Giving insulin now will drive potassium into cells, causing fatal cardiac arrhythmias or arrest. Give IV Potassium Chloride 20–30 mEq/hr until K⁺ > 3.3 mEq/L before starting insulin.',
                        style: TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2. Fluid Resuscitation Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.water_drop, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      '1. IV Fluid Resuscitation Protocol',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                if (isPediatric) ...[
                  const Text(
                    'Pediatric DKA Fluid (Caution: Avoid Cerebral Edema!):',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• Initial Bolus: 10 mL/kg of 0.9% Normal Saline (${(10 * w).toStringAsFixed(0)} mL) infused over 1 hour. Do NOT give rapid boluses unless in profound shock!\n'
                    '• Deficit & Maintenance: Calculate remaining deficit plus maintenance; rehydrate slowly over 48 hours.\n'
                    '• Switch to 5% Dextrose in 0.45% Saline when glucose drops < 250–300 mg/dL.',
                    style: const TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                ] else ...[
                  const Text(
                    'Adult DKA Fluid (0.9% Normal Saline):',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '• Hour 1: 1000 mL (1 Liter) of 0.9% Normal Saline infused over the first hour.\n'
                    '• Hours 2–4: 500 mL/hour of 0.9% Normal Saline (or 0.45% Saline if corrected Na is normal/high).\n'
                    '• Subsequent Hours: 250–500 mL/hour according to hydration state and urine output.\n'
                    '• Transition: When blood glucose drops < 200–250 mg/dL, change to 5% Dextrose in 0.45% Saline at 150–250 mL/hr.',
                    style: TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 3. Regular Insulin Protocol Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.medication, color: AppTheme.accentTeal),
                    const SizedBox(width: 8),
                    Text(
                      '2. Regular (Soluble) Insulin Protocol',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentTeal,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Hourly Dose (0.1 Units/kg):', style: TextStyle(fontSize: 12)),
                          Text(
                            '${hourlyInsulinUnits.toStringAsFixed(1)} Units',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.accentTeal),
                          ),
                          Text('of Regular Insulin (Soluble / Actrapid)', style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Administration:', style: TextStyle(fontSize: 12)),
                          Text(
                            insulinDeliveryMode == 0 ? 'Hourly IM / SC' : 'IV Infusion Rate',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  insulinDeliveryMode == 0
                      ? '• Low-Dose IM/SC Protocol (Ethiopian District Hospital Standard):\n'
                        '  - Administer ${hourlyInsulinUnits.toStringAsFixed(1)} Units Regular Insulin deep IM (deltoid or thigh) every hour.\n'
                        '  - Target glucose decline: 50–70 mg/dL per hour.\n'
                        '  - If glucose does not decrease by at least 50 mg/dL in the first 2 hours, double the hourly insulin dose.'
                      : '• Continuous IV Infusion Protocol:\n'
                        '  - Mix 50 units Regular Insulin in 50 mL 0.9% Normal Saline (1 Unit/mL concentration).\n'
                        '  - Infusion rate: ${hourlyInsulinUnits.toStringAsFixed(1)} mL/hour on infusion pump.\n'
                        '  - Check capillary blood glucose every 1 hour.',
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 4. Potassium Replacement Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: AppTheme.warningColor),
                    const SizedBox(width: 8),
                    Text(
                      '3. Potassium Replacement Rules',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.warningColor,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Text(
                  k == null
                      ? '• Awaiting Serum Potassium: Check urine output first! Once patient produces urine (≥ 30–50 mL/hr), add 20–30 mEq Potassium Chloride (KCl) per liter of IV fluid to prevent hypokalemia.'
                      : (isNormalK
                          ? '• K⁺ is 3.3–5.2 mEq/L (Normal/Adequate): Add 20–30 mEq KCl to each liter of IV fluids once urine output is confirmed. Goal: maintain serum K⁺ between 4.0–5.0 mEq/L.'
                          : (isHyperkalemia
                              ? '• K⁺ is > 5.2 mEq/L (High): Do NOT add potassium to IV fluids. Recheck serum K⁺ every 2 hours.'
                              : '• K⁺ is < 3.3 mEq/L: Give 20–30 mEq/hr IV piggyback until K⁺ > 3.3 mEq/L. HOLD INSULIN!')),
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
