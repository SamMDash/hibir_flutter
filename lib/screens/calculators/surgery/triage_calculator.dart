import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class TriageCalculator extends StatefulWidget {
  const TriageCalculator({super.key});

  @override
  State<TriageCalculator> createState() => _TriageCalculatorState();
}

class _TriageCalculatorState extends State<TriageCalculator> {
  // TEWS Physiological Parameters
  int mobility = 0; // 0 = Walking, 1 = With help, 2 = Stretcher
  int rrScore = 0; // 0, 1, 2, 3
  int hrScore = 0; // 0, 1, 2, 3
  int sbpScore = 0; // 0, 1, 2, 3
  int tempScore = 0; // 0, 2
  int avpuScore = 0; // 0 = Alert, 1 = Voice, 2 = Pain, 3 = Unresponsive
  bool isTrauma = false; // +1 if trauma

  // Emergency Discriminators
  bool hasRedDiscriminator = false;
  bool hasOrangeDiscriminator = false;

  int get tewsScore {
    int score = mobility + rrScore + hrScore + sbpScore + tempScore + avpuScore;
    if (isTrauma) score += 1;
    return score;
  }

  String get triageColorCategory {
    if (hasRedDiscriminator || tewsScore >= 7) return 'RED (Immediate Priority)';
    if (hasOrangeDiscriminator || tewsScore >= 5) return 'ORANGE (Very Urgent)';
    if (tewsScore >= 3) return 'YELLOW (Urgent)';
    return 'GREEN (Non-Urgent / Delayed)';
  }

  Color get colorCode {
    if (hasRedDiscriminator || tewsScore >= 7) return const Color(0xFFDC2626); // Red
    if (hasOrangeDiscriminator || tewsScore >= 5) return const Color(0xFFEA580C); // Orange
    if (tewsScore >= 3) return const Color(0xFFEAB308); // Yellow
    return const Color(0xFF16A34A); // Green
  }

  String get targetWaitingTime {
    if (hasRedDiscriminator || tewsScore >= 7) return 'IMMEDIATE (0 minutes) — Resuscitation Room';
    if (hasOrangeDiscriminator || tewsScore >= 5) return 'Target: < 15 minutes — Procedure Room';
    if (tewsScore >= 3) return 'Target: < 60 minutes — Waiting Area Monitoring';
    return 'Target: < 240 minutes — Triage to Routine OPD';
  }

  void _reset() {
    setState(() {
      mobility = 0;
      rrScore = 0;
      hrScore = 0;
      sbpScore = 0;
      tempScore = 0;
      avpuScore = 0;
      isTrauma = false;
      hasRedDiscriminator = false;
      hasOrangeDiscriminator = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = tewsScore;
    final categoryText = triageColorCategory;
    final color = colorCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Triage (EHMI)'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Reset triage assessment',
          ),
        ],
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
                  AppTheme.surgeryColor.withValues(alpha: 0.1),
                  AppTheme.accentBlue.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDC2626), Color(0xFFEA580C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.emergency, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ethiopian Hospital Services Triage (EHMI / SATS) & TEWS',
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
                          'Step 1: Emergency High-Risk Discriminators',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Select any primary clinical danger signs present:',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'RED Flag Sign Present (Immediate Life Threat)',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                          ),
                          subtitle: const Text(
                            'Obstructed airway/stridor, severe respiratory failure, ongoing convulsion, unresponsive (P or U on AVPU), cardiac arrest, severe burn ≥ 20%, massive hemorrhage',
                            style: TextStyle(fontSize: 11.5),
                          ),
                          value: hasRedDiscriminator,
                          activeThumbColor: const Color(0xFFDC2626),
                          onChanged: (v) => setState(() => hasRedDiscriminator = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'ORANGE Flag Sign Present (High Urgency)',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFEA580C)),
                          ),
                          subtitle: const Text(
                            'Severe acute pain (score ≥ 7/10), acute poison ingestion, eye trauma, moderate burns, uncontrolled bleeding, fever with neutropenia',
                            style: TextStyle(fontSize: 11.5),
                          ),
                          value: hasOrangeDiscriminator,
                          activeThumbColor: const Color(0xFFEA580C),
                          onChanged: (v) => setState(() => hasOrangeDiscriminator = v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step 2: Triage Early Warning Score (TEWS)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 20),
                        const Text('1. Patient Mobility:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'Mobility',
                          selectedValue: mobility.toString(),
                          options: [
                            CalculatorOption(label: 'Walking (0 points)', value: '0'),
                            CalculatorOption(label: 'With help (1 point)', value: '1'),
                            CalculatorOption(label: 'Stretcher / Immobile (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => mobility = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        const Text('2. Respiratory Rate (breaths/min):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'Respiratory Rate',
                          selectedValue: rrScore.toString(),
                          options: [
                            CalculatorOption(label: '9–14 /min (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '15–20 /min (Mild elevation) (1 point)', value: '1'),
                            CalculatorOption(label: '21–29 /min OR ≤ 8 /min (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 30 /min (Severe tachypnea) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => rrScore = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        const Text('3. Heart Rate (beats/min):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'Heart Rate',
                          selectedValue: hrScore.toString(),
                          options: [
                            CalculatorOption(label: '51–100 bpm (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '41–50 bpm OR 101–110 bpm (1 point)', value: '1'),
                            CalculatorOption(label: '≤ 40 bpm OR 111–129 bpm (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 130 bpm (Severe tachycardia) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => hrScore = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        const Text('4. Systolic Blood Pressure (mmHg):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'Systolic BP',
                          selectedValue: sbpScore.toString(),
                          options: [
                            CalculatorOption(label: '101–199 mmHg (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '81–100 mmHg (1 point)', value: '1'),
                            CalculatorOption(label: '71–80 mmHg OR ≥ 200 mmHg (2 points)', value: '2'),
                            CalculatorOption(label: '≤ 70 mmHg (Severe hypotension / shock) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => sbpScore = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        const Text('5. Temperature (°C):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'Temperature',
                          selectedValue: tempScore.toString(),
                          options: [
                            CalculatorOption(label: '35.0°C – 38.4°C (Normal) (0 points)', value: '0'),
                            CalculatorOption(label: '< 35.0°C (Hypothermia) OR ≥ 38.5°C (High fever) (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => tempScore = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        const Text('6. Neurological (AVPU):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 4),
                        CalculatorOptionButton(
                          placeholder: 'AVPU',
                          selectedValue: avpuScore.toString(),
                          options: [
                            CalculatorOption(label: 'Alert (A) (0 points)', value: '0'),
                            CalculatorOption(label: 'Voice response (V) (1 point)', value: '1'),
                            CalculatorOption(label: 'Pain response (P) (2 points)', value: '2'),
                            CalculatorOption(label: 'Unresponsive (U) (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => avpuScore = int.parse(v)),
                        ),
                        const SizedBox(height: 14),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Trauma Patient? (+1 point to TEWS)'),
                          value: isTrauma,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => isTrauma = v ?? false),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Triage result card
                Card(
                  elevation: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.15),
                          color.withValues(alpha: 0.04),
                        ],
                      ),
                      border: Border.all(color: color, width: 2),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.flash_on, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    categoryText,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: color,
                                    ),
                                  ),
                                  Text(
                                    'TEWS Score: $score',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.schedule, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  targetWaitingTime,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 24),
                        const Text(
                          'Ethiopian Hospital Protocol:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasRedDiscriminator || score >= 7
                              ? '• Transfer immediately to Resuscitation Room.\n'
                                '• Call emergency physician / senior medical officer immediately.\n'
                                '• Establish airway, oxygen, 2 wide-bore IV lines, and monitor cardiac rhythm.\n'
                                '• Continuous nursing observation.'
                              : (hasOrangeDiscriminator || score >= 5
                                  ? '• Place patient in Major Treatment / Procedure area.\n'
                                  : '• Re-triage patient every 30–60 minutes in waiting area. If physiological parameters deteriorate, upgrade triage tier immediately.'),
                          style: const TextStyle(fontSize: 12.5, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
