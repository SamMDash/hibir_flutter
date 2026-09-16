import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class BishopScoreCalculator extends StatefulWidget {
  const BishopScoreCalculator({super.key});

  @override
  State<BishopScoreCalculator> createState() => _BishopScoreCalculatorState();
}

class _BishopScoreCalculatorState extends State<BishopScoreCalculator> {
  // 5 components of Bishop Score
  int dilatation = 0; // 0: Closed, 1: 1-2 cm, 2: 3-4 cm, 3: >= 5 cm
  int effacement = 0; // 0: 0-30%, 1: 40-50%, 2: 60-70%, 3: >= 80%
  int station = 0; // 0: -3, 1: -2, 2: -1 or 0, 3: +1 or +2
  int consistency = 0; // 0: Firm, 1: Medium, 2: Soft
  int position = 0; // 0: Posterior, 1: Mid-position, 2: Anterior

  int calculateTotal() {
    return dilatation + effacement + station + consistency + position;
  }

  String getInterpretation(int score) {
    if (score >= 8) {
      return 'Favorable Cervix (High likelihood of successful vaginal delivery without prior ripening)';
    } else if (score >= 6) {
      return 'Moderately Favorable Cervix (Induction may proceed; evaluate clinical context)';
    } else {
      return 'Unfavorable Cervix (Cervical ripening indicated before oxytocin induction)';
    }
  }

  Color getScoreColor(int score) {
    if (score >= 8) return AppTheme.successColor;
    if (score >= 6) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  void _reset() {
    setState(() {
      dilatation = 0;
      effacement = 0;
      station = 0;
      consistency = 0;
      position = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalScore = calculateTotal();
    final scoreColor = getScoreColor(totalScore);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bishop Score (Induction)'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Reset to 0',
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
                  AppTheme.obgynColor.withValues(alpha: 0.1),
                  AppTheme.secondaryColor.withValues(alpha: 0.1),
                ],
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.obgynColor, Color(0xFFDB2777)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.pregnant_woman, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cervical Ripening & Induction of Labor Readiness',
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
                          'Cervical Assessment Parameters',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildSectionHeader('1. Cervical Dilatation'),
                        CalculatorOptionButton(
                          placeholder: 'Dilatation',
                          selectedValue: dilatation.toString(),
                          options: [
                            CalculatorOption(label: 'Closed (0 points)', value: '0'),
                            CalculatorOption(label: '1–2 cm (1 point)', value: '1'),
                            CalculatorOption(label: '3–4 cm (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 5 cm (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => dilatation = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionHeader('2. Cervical Effacement (Length)'),
                        CalculatorOptionButton(
                          placeholder: 'Effacement',
                          selectedValue: effacement.toString(),
                          options: [
                            CalculatorOption(label: '0–30% / length > 3 cm (0 points)', value: '0'),
                            CalculatorOption(label: '40–50% / length 2–3 cm (1 point)', value: '1'),
                            CalculatorOption(label: '60–70% / length 1–2 cm (2 points)', value: '2'),
                            CalculatorOption(label: '≥ 80% / length < 1 cm (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => effacement = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionHeader('3. Fetal Station (Relative to Ischial Spines)'),
                        CalculatorOptionButton(
                          placeholder: 'Station',
                          selectedValue: station.toString(),
                          options: [
                            CalculatorOption(label: '-3 (0 points)', value: '0'),
                            CalculatorOption(label: '-2 (1 point)', value: '1'),
                            CalculatorOption(label: '-1 or 0 (engaged) (2 points)', value: '2'),
                            CalculatorOption(label: '+1, +2 or below (3 points)', value: '3'),
                          ],
                          onSelected: (v) => setState(() => station = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionHeader('4. Cervical Consistency'),
                        CalculatorOptionButton(
                          placeholder: 'Consistency',
                          selectedValue: consistency.toString(),
                          options: [
                            CalculatorOption(label: 'Firm (like tip of nose) (0 points)', value: '0'),
                            CalculatorOption(label: 'Medium (like chin) (1 point)', value: '1'),
                            CalculatorOption(label: 'Soft (like lips) (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => consistency = int.parse(v)),
                        ),
                        const SizedBox(height: 16),
                        _buildSectionHeader('5. Cervical Position'),
                        CalculatorOptionButton(
                          placeholder: 'Position',
                          selectedValue: position.toString(),
                          options: [
                            CalculatorOption(label: 'Posterior (0 points)', value: '0'),
                            CalculatorOption(label: 'Mid-position (1 point)', value: '1'),
                            CalculatorOption(label: 'Anterior (2 points)', value: '2'),
                          ],
                          onSelected: (v) => setState(() => position = int.parse(v)),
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
                          scoreColor.withValues(alpha: 0.12),
                          scoreColor.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.assignment_turned_in, color: scoreColor, size: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Bishop Score: $totalScore / 13',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          getInterpretation(totalScore),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: scoreColor,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildInductionRecommendation(context, totalScore),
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

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
      ),
    );
  }

  Widget _buildInductionRecommendation(BuildContext context, int score) {
    final theme = Theme.of(context);
    final isFavorable = score >= 8;
    final isIntermediate = score >= 6 && score <= 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medical_information, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Ethiopian STG Clinical Action Guide',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: theme.colorScheme.primary,
              ),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isFavorable) ...[
                const Text(
                  'Favorable Cervix (Score ≥ 8):',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.successColor, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  '• Cervical ripening is NOT required.\n'
                  '• Proceed directly with Oxytocin infusion protocol or Amniotomy (artificial rupture of membranes).\n'
                  '• Oxytocin regimen: 5 IU in 500 mL Normal Saline or Ringer\'s Lactate (10 mU/mL). Start at 1–2 mU/min (2–4 drops/min); double rate every 30 minutes until 3–4 contractions per 10 minutes lasting 40–50 seconds.',
                  style: TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ] else if (isIntermediate) ...[
                const Text(
                  'Moderately Favorable Cervix (Score 6–7):',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.warningColor, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  '• Re-evaluate parity (multiparous women may succeed directly with oxytocin; nulliparous may benefit from ripening).\n'
                  '• If proceeding with induction, monitor progress closely with partograph once active labor is reached.',
                  style: TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ] else ...[
                const Text(
                  'Unfavorable Cervix (Score ≤ 5) — Ripening Required:',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.errorColor, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                const Text(
                  '• Cervical ripening is mandatory prior to oxytocin to prevent induction failure and uterine rupture.\n'
                  '• Option 1 (Pharmacological): Misoprostol 25 mcg (one-quarter of 100 mcg tablet) vaginally every 4–6 hours (max 4 doses), OR oral misoprostol 25 mcg solution q2h. Contraindicated in previous cesarean section!\n'
                  '• Option 2 (Mechanical): Foley catheter (size 16–18 Fr) balloon inflated with 30–50 mL sterile water beyond internal os, taped under gentle traction to inner thigh (preferred if previous uterine scar).\n'
                  '• Note: Wait at least 4 hours after last misoprostol dose before starting oxytocin infusion!',
                  style: TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
