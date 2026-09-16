import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class GcsCalculator extends StatefulWidget {
  const GcsCalculator({super.key});

  @override
  State<GcsCalculator> createState() => _GcsCalculatorState();
}

class _GcsCalculatorState extends State<GcsCalculator> {
  bool isPediatric = false;

  int eyeScore = 4;
  int verbalScore = 5;
  int motorScore = 6;
  int pupilUnreactiveCount = 0; // 0: Both react, 1: One reacts, 2: Neither reacts

  int get totalGcs => eyeScore + verbalScore + motorScore;
  int get gcsP => totalGcs - pupilUnreactiveCount;

  String getSeverityInterpretation(int gcs) {
    if (gcs <= 8) return 'Severe Brain Injury (GCS ≤ 8) — Immediate Intubation Indicated';
    if (gcs <= 12) return 'Moderate Brain Injury (GCS 9–12) — Urgent Imaging & Close Monitoring';
    return 'Mild Brain Injury (GCS 13–15)';
  }

  Color getSeverityColor(int gcs) {
    if (gcs <= 8) return AppTheme.errorColor;
    if (gcs <= 12) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  void _reset() {
    setState(() {
      eyeScore = 4;
      verbalScore = 5;
      motorScore = 6;
      pupilUnreactiveCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentGcs = totalGcs;
    final color = getSeverityColor(currentGcs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Glasgow Coma Scale (GCS)'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Reset to normal (15)',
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
                      colors: [Color(0xFFDC2626), Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.psychology, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Glasgow Coma Scale & GCS-Pupil (GCS-P) Assessment',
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
                    ButtonSegment(value: false, label: Text('Adult GCS'), icon: Icon(Icons.person, size: 16)),
                    ButtonSegment(value: true, label: Text('Pediatric GCS (< 5 Yrs)'), icon: Icon(Icons.child_care, size: 16)),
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
                          'Neurological Assessment (E-V-M)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 20),
                        // 1. Eye Opening
                        const Text('1. Eye Opening Response (E):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        const SizedBox(height: 6),
                        CalculatorOptionButton(
                          placeholder: 'Eye Response',
                          selectedValue: eyeScore.toString(),
                          options: [
                            CalculatorOption(label: 'Spontaneous (4 points)', value: '4'),
                            CalculatorOption(label: 'To verbal sound/speech (3 points)', value: '3'),
                            CalculatorOption(label: 'To pressure/pain stimulation (2 points)', value: '2'),
                            CalculatorOption(label: 'None (1 point)', value: '1'),
                          ],
                          onSelected: (v) => setState(() => eyeScore = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        // 2. Verbal Response
                        const Text('2. Verbal Response (V):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        const SizedBox(height: 6),
                        CalculatorOptionButton(
                          placeholder: 'Verbal Response',
                          selectedValue: verbalScore.toString(),
                          options: isPediatric
                              ? [
                                  CalculatorOption(label: 'Smiles, coos, cries appropriately (5 points)', value: '5'),
                                  CalculatorOption(label: 'Irritable cry, consolable (4 points)', value: '4'),
                                  CalculatorOption(label: 'Cries persistently to pain, inconsolable (3 points)', value: '3'),
                                  CalculatorOption(label: 'Moaning or restless to pain (2 points)', value: '2'),
                                  CalculatorOption(label: 'No verbal response (1 point)', value: '1'),
                                ]
                              : [
                                  CalculatorOption(label: 'Oriented to person, place, time (5 points)', value: '5'),
                                  CalculatorOption(label: 'Confused conversation (4 points)', value: '4'),
                                  CalculatorOption(label: 'Inappropriate words (3 points)', value: '3'),
                                  CalculatorOption(label: 'Incomprehensible sounds/groaning (2 points)', value: '2'),
                                  CalculatorOption(label: 'No verbal response (1 point)', value: '1'),
                                ],
                          onSelected: (v) => setState(() => verbalScore = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        // 3. Motor Response
                        const Text('3. Motor Response (M):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        const SizedBox(height: 6),
                        CalculatorOptionButton(
                          placeholder: 'Motor Response',
                          selectedValue: motorScore.toString(),
                          options: isPediatric
                              ? [
                                  CalculatorOption(label: 'Normal spontaneous purposeful movements (6 points)', value: '6'),
                                  CalculatorOption(label: 'Localizes / withdraws to touch (5 points)', value: '5'),
                                  CalculatorOption(label: 'Withdraws from painful stimulus (4 points)', value: '4'),
                                  CalculatorOption(label: 'Abnormal flexion (decorticate posturing) (3 points)', value: '3'),
                                  CalculatorOption(label: 'Extension response (decerebrate posturing) (2 points)', value: '2'),
                                  CalculatorOption(label: 'No motor response / flaccid (1 point)', value: '1'),
                                ]
                              : [
                                  CalculatorOption(label: 'Obeys 2-step motor commands (6 points)', value: '6'),
                                  CalculatorOption(label: 'Localizes to pain (brings hand above clavicle) (5 points)', value: '5'),
                                  CalculatorOption(label: 'Normal flexion / withdrawal to pain (4 points)', value: '4'),
                                  CalculatorOption(label: 'Abnormal flexion (decorticate rigidity) (3 points)', value: '3'),
                                  CalculatorOption(label: 'Extensor response (decerebrate rigidity) (2 points)', value: '2'),
                                  CalculatorOption(label: 'No motor response / flaccid (1 point)', value: '1'),
                                ],
                          onSelected: (v) => setState(() => motorScore = int.parse(v)),
                        ),
                        const Divider(height: 28),
                        // 4. Pupils (GCS-P)
                        const Text('4. Pupil Reactivity to Light (GCS-P Extension):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        const SizedBox(height: 4),
                        const Text('Light reflex in both pupils:', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        const SizedBox(height: 6),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text('Both React (0)')),
                            ButtonSegment(value: 1, label: Text('One Reacts (-1)')),
                            ButtonSegment(value: 2, label: Text('Neither Reacts (-2)')),
                          ],
                          selected: {pupilUnreactiveCount},
                          onSelectionChanged: (s) => setState(() => pupilUnreactiveCount = s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.12),
                          color.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.monitor_heart, color: color, size: 26),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'GCS: $totalGcs / 15  (E$eyeScore V$verbalScore M$motorScore)',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (pupilUnreactiveCount > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            'GCS-P: $gcsP (Pupil Reactivity Score = -$pupilUnreactiveCount)',
                            style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 14),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          getSeverityInterpretation(currentGcs),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildTbiRecommendations(context, currentGcs),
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

  Widget _buildTbiRecommendations(BuildContext context, int score) {
    final theme = Theme.of(context);

    String actionPlan;
    if (score <= 8) {
      actionPlan =
          '• AIRWAY EMERGENCY: "GCS ≤ 8 = INTUBATE!" Patient cannot protect airway.\n'
          '• Perform rapid sequence intubation (RSI) with in-line cervical spine stabilization.\n'
          '• Oxygenation & Ventilation: Maintain SpO2 ≥ 95% and PaCO2 35–40 mmHg (avoid aggressive hyperventilation).\n'
          '• Hemodynamics: Target Systolic BP ≥ 100 mmHg (or MAP ≥ 80 mmHg) with IV Normal Saline. Hypotension doubles mortality!\n'
          '• Elevated ICP Signs (fixed dilated pupil, Cushing triad): Elevate head of bed 30°, give Mannitol 20% 0.5–1 g/kg IV over 20 min OR 3% Hypertonic Saline.\n'
          '• Urgent non-contrast head CT scan and Emergency Neurosurgical Consultation.';
    } else if (score <= 12) {
      actionPlan =
          '• Moderate Traumatic Brain Injury:\n'
          '• Hospital admission and urgent non-contrast Head CT scan.\n'
          '• Neurological checks (GCS, pupil reactivity, motor examination) every 30 minutes for first 2 hours, then hourly.\n'
          '• Maintain cervical spine immobilization until cleared.\n'
          '• If GCS drops by ≥ 2 points, immediately reassess airway and repeat emergency head CT.';
    } else {
      actionPlan =
          '• Mild Traumatic Brain Injury:\n'
          '• Indications for Head CT (Canadian CT Head Rule): GCS < 15 at 2 hours post-injury, suspected open/depressed skull fracture, any sign of basilar skull fracture (hemotympanum, raccoon eyes, Battle sign, CSF leak), vomiting ≥ 2 episodes, age ≥ 65 years, retrograde amnesia > 30 min, dangerous mechanism.\n'
          '• If discharged: Provide clear written concussion return instructions to caregiver (worsening headache, vomiting, confusion, seizure).';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.emergency, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Emergency Trauma Management Guide:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: theme.colorScheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Text(
            actionPlan,
            style: const TextStyle(fontSize: 12.5, height: 1.45),
          ),
        ),
      ],
    );
  }
}
