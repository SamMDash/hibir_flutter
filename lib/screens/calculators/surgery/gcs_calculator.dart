import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class GcsCalculator extends StatefulWidget {
  const GcsCalculator({super.key});

  @override
  State<GcsCalculator> createState() => _GcsCalculatorState();
}

class _GcsCalculatorState extends State<GcsCalculator> {
  bool isPediatric = false;

  int? eyeScore;
  int? verbalScore;
  int? motorScore;
  int pupilUnreactiveCount = 0;

  bool get isComplete =>
      eyeScore != null && verbalScore != null && motorScore != null;

  int? get totalGcs =>
      isComplete ? (eyeScore! + verbalScore! + motorScore!) : null;
  int? get gcsP => totalGcs != null ? totalGcs! - pupilUnreactiveCount : null;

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
      eyeScore = null;
      verbalScore = null;
      motorScore = null;
      pupilUnreactiveCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final currentGcs = totalGcs;
    final color =
        currentGcs != null ? getSeverityColor(currentGcs) : cs.primary;
    final surgeryColor = AppTheme.surgeryColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.surgeryColor,
        child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamilyFallback: AppTheme.fontFallback,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Collapsible SliverAppBar Header ───────────────────────
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _reset,
                    tooltip: 'Reset GCS assessment',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Glasgow Coma Scale',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: HibirGlassSurface(
                    padding: EdgeInsets.zero,
                    radius: AppTheme.radiusXl,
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
                                color: surgeryColor.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🔪 Surgery • Trauma & Neuro',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: surgeryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'GCS & GCS-Pupil (GCS-P) Assessment',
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
              ResponsiveSliverPadding(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg,
                    AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      HibirGlassSurface(
                        padding: const EdgeInsets.all(4),
                        radius: 20,
                        child: SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(
                                value: false,
                                label: Text('Adult GCS'),
                                icon: Icon(Icons.person, size: 16),
                              ),
                              ButtonSegment(
                                value: true,
                                label: Text('Pediatric GCS (< 5 Yrs)'),
                                icon: Icon(Icons.child_care, size: 16),
                              ),
                            ],
                            selected: {isPediatric},
                            onSelectionChanged: (s) =>
                                setState(() => isPediatric = s.first),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Neurological Assessment (E-V-M)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: AppTheme.spaceXl),
                          const Text('1. Eye Opening Response (E):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          const SizedBox(height: AppTheme.spaceSm),
                          CalculatorOptionButton(
                            placeholder: 'Eye Response',
                            selectedValue: eyeScore?.toString(),
                            options: [
                              CalculatorOption(label: 'Spontaneous (4 points)', value: '4'),
                              CalculatorOption(label: 'To verbal sound/speech (3 points)', value: '3'),
                              CalculatorOption(label: 'To pressure/pain stimulation (2 points)', value: '2'),
                              CalculatorOption(label: 'None (1 point)', value: '1'),
                            ],
                            onSelected: (v) => setState(() => eyeScore = int.parse(v)),
                          ),
                          const SizedBox(height: AppTheme.spaceLg),
                          const Text('2. Verbal Response (V):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          const SizedBox(height: AppTheme.spaceSm),
                          CalculatorOptionButton(
                            placeholder: 'Verbal Response',
                            selectedValue: verbalScore?.toString(),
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
                          const SizedBox(height: AppTheme.spaceLg),
                          const Text('3. Motor Response (M):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          const SizedBox(height: AppTheme.spaceSm),
                          CalculatorOptionButton(
                            placeholder: 'Motor Response',
                            selectedValue: motorScore?.toString(),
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
                          const Divider(height: AppTheme.spaceXl),
                          const Text('4. Pupil Reactivity to Light (GCS-P Extension):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                          const SizedBox(height: AppTheme.spaceXs),
                          Text('Light reflex in both pupils:', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          const SizedBox(height: AppTheme.spaceSm),
                          HibirGlassSurface(
                            padding: const EdgeInsets.all(4),
                            radius: 20,
                            child: SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 0, label: Text('Both React (0)')),
                                ButtonSegment(value: 1, label: Text('One Reacts (-1)')),
                                ButtonSegment(value: 2, label: Text('Neither Reacts (-2)')),
                              ],
                              selected: {pupilUnreactiveCount},
                              onSelectionChanged: (s) =>
                                  setState(() => pupilUnreactiveCount = s.first),
                            ),
                          ),
                        ],
                      ),
                      if (isComplete && currentGcs != null) ...[
                        const SizedBox(height: AppTheme.spaceLg),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            color: color.withValues(alpha: 0.1),
                            border: Border.all(
                              color: color.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.monitor_heart, color: color, size: 26),
                                  const SizedBox(width: AppTheme.spaceMd),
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
                              if (pupilUnreactiveCount > 0 && gcsP != null) ...[
                                const SizedBox(height: AppTheme.spaceXs),
                                Text(
                                  'GCS-P: $gcsP (Pupil Reactivity Score = -$pupilUnreactiveCount)',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: color, fontSize: 14),
                                ),
                              ],
                              const SizedBox(height: AppTheme.spaceSm),
                              Text(
                                getSeverityInterpretation(currentGcs),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                              const Divider(height: AppTheme.spaceXl),
                              _buildTbiRecommendations(context, currentGcs),
                            ],
                          ),
                        ),
                      ],
                    ],
            ),
          ),
        ),
      ],
    ),
  ),
),
      ),
);
}

  Widget _buildTbiRecommendations(BuildContext context, int score) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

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
            Icon(Icons.emergency, size: 18, color: cs.primary),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              'Emergency Trauma Management Guide:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: cs.primary),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Container(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: cs.outlineVariant),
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
