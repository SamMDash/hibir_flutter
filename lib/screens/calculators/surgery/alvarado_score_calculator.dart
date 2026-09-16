import 'package:flutter/material.dart';
import '../../../constants/theme.dart';

class AlvaradoScoreCalculator extends StatefulWidget {
  const AlvaradoScoreCalculator({super.key});

  @override
  State<AlvaradoScoreCalculator> createState() => _AlvaradoScoreCalculatorState();
}

class _AlvaradoScoreCalculatorState extends State<AlvaradoScoreCalculator> {
  // Symptoms (M-A-N)
  bool migration = false; // +1
  bool anorexia = false; // +1
  bool nauseaVomiting = false; // +1

  // Signs (T-R-E)
  bool rlqTenderness = false; // +2
  bool reboundTenderness = false; // +1
  bool elevatedTemp = false; // +1

  // Laboratory (L-S)
  bool leukocytosis = false; // +2
  bool shiftToLeft = false; // +1

  int calculateTotal() {
    int total = 0;
    if (migration) total += 1;
    if (anorexia) total += 1;
    if (nauseaVomiting) total += 1;
    if (rlqTenderness) total += 2;
    if (reboundTenderness) total += 1;
    if (elevatedTemp) total += 1;
    if (leukocytosis) total += 2;
    if (shiftToLeft) total += 1;
    return total;
  }

  String getRiskLevel(int score) {
    if (score >= 7) return 'High Probability of Acute Appendicitis (Score 7–10)';
    if (score >= 5) return 'Intermediate Probability / Compatible (Score 5–6)';
    return 'Low Probability of Appendicitis (Score 1–4)';
  }

  Color getScoreColor(int score) {
    if (score >= 7) return AppTheme.errorColor;
    if (score >= 5) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  void _reset() {
    setState(() {
      migration = false;
      anorexia = false;
      nauseaVomiting = false;
      rlqTenderness = false;
      reboundTenderness = false;
      elevatedTemp = false;
      leukocytosis = false;
      shiftToLeft = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = calculateTotal();
    final color = getScoreColor(total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alvarado Appendicitis Score'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
            tooltip: 'Reset checklist',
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
                      colors: [AppTheme.surgeryColor, Color(0xFFE11D48)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.healing, color: Colors.white, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Alvarado (MANTRELS) Acute Appendicitis Decision Aid',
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
                          'Symptoms',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 16),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Migration of pain to Right Lower Quadrant (RLQ) (+1)'),
                          value: migration,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => migration = v ?? false),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Anorexia or acetone in urine (+1)'),
                          value: anorexia,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => anorexia = v ?? false),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Nausea or Vomiting (+1)'),
                          value: nauseaVomiting,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => nauseaVomiting = v ?? false),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Physical Signs',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 16),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Tenderness in Right Lower Quadrant (RLQ) (+2)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          value: rlqTenderness,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => rlqTenderness = v ?? false),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Rebound tenderness in RLQ (+1)'),
                          value: reboundTenderness,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => reboundTenderness = v ?? false),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Elevated temperature (≥ 37.3°C / 99.1°F) (+1)'),
                          value: elevatedTemp,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => elevatedTemp = v ?? false),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Laboratory Findings',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(height: 16),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Leukocytosis (WBC > 10,000 /µL) (+2)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          value: leukocytosis,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => leukocytosis = v ?? false),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Shift of neutrophils to left (> 75%) (+1)'),
                          value: shiftToLeft,
                          activeColor: AppTheme.surgeryColor,
                          onChanged: (v) => setState(() => shiftToLeft = v ?? false),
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
                            Icon(Icons.assessment, color: color, size: 26),
                            const SizedBox(width: 10),
                            Text(
                              'Alvarado Score: $total / 10',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          getRiskLevel(total),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildSurgicalGuidance(context, total),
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

  Widget _buildSurgicalGuidance(BuildContext context, int score) {
    final theme = Theme.of(context);

    String recommendation;
    if (score >= 7) {
      recommendation =
          '• High probability of acute appendicitis (~75–95%).\n'
          '• Immediate Surgical Consultation (Surgeon or IESO).\n'
          '• Keep NPO (nil per os) and initiate IV hydration (Ringer\'s Lactate or Normal Saline).\n'
          '• Pre-operative IV Antibiotic Prophylaxis (Ethiopian STG): Ceftriaxone 1–2 g IV + Metronidazole 500 mg IV (or Ampicillin + Gentamicin + Metronidazole).\n'
          '• Proceed with emergency appendectomy.';
    } else if (score >= 5) {
      recommendation =
          '• Intermediate / Equivocal probability (~30–50%).\n'
          '• Hospital admission for active observation and serial physical examinations every 4–6 hours.\n'
          '• Abdominal ultrasound (graded compression) to visualize non-compressible blind-ended tubular structure > 6 mm diameter.\n'
          '• Avoid analgesics that mask peritoneal signs until surgical assessment is complete.';
    } else {
      recommendation =
          '• Low probability of acute appendicitis (< 5%).\n'
          '• Appendicitis is unlikely. Look for alternative causes (mesenteric lymphadenitis, UTI, PID, gastroenteritis).\n'
          '• Can be safely discharged with clear warning signs to return if pain worsens, shifts to RLQ, or vomiting occurs.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.medical_services, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Ethiopian STG Surgical Recommendations:',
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
            recommendation,
            style: const TextStyle(fontSize: 12.5, height: 1.45),
          ),
        ),
      ],
    );
  }
}
