import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../widgets/calculator_widgets.dart';

class ApgarCalculator extends StatefulWidget {
  const ApgarCalculator({super.key});

  @override
  State<ApgarCalculator> createState() => _ApgarCalculatorState();
}

class _ApgarCalculatorState extends State<ApgarCalculator> {
  String? _heartRate;
  String? _respiratoryEffort;
  String? _muscleTone;
  String? _reflex;
  String? _skinColor;

  int? _totalScore;

  final List<CalculatorOption> heartRateOptions = [
    CalculatorOption(label: "Absent (0)", value: "0"),
    CalculatorOption(label: "< 100 bpm (1)", value: "1"),
    CalculatorOption(label: "≥ 100 bpm (2)", value: "2"),
  ];

  final List<CalculatorOption> respiratoryOptions = [
    CalculatorOption(label: "Absent (0)", value: "0"),
    CalculatorOption(label: "Slow, irregular (1)", value: "1"),
    CalculatorOption(label: "Good, crying (2)", value: "2"),
  ];

  final List<CalculatorOption> muscleToneOptions = [
    CalculatorOption(label: "Limp (0)", value: "0"),
    CalculatorOption(label: "Some flexion (1)", value: "1"),
    CalculatorOption(label: "Active motion (2)", value: "2"),
  ];

  final List<CalculatorOption> reflexOptions = [
    CalculatorOption(label: "No response (0)", value: "0"),
    CalculatorOption(label: "Grimace (1)", value: "1"),
    CalculatorOption(label: "Sneeze, cough, pulls away (2)", value: "2"),
  ];

  final List<CalculatorOption> skinColorOptions = [
    CalculatorOption(label: "Blue-gray, pale all over (0)", value: "0"),
    CalculatorOption(label: "Normal, except hands and feet (1)", value: "1"),
    CalculatorOption(label: "Normal over entire body (2)", value: "2"),
  ];

  void _calculate() {
    if (_heartRate == null ||
        _respiratoryEffort == null ||
        _muscleTone == null ||
        _reflex == null ||
        _skinColor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select all parameters')),
      );
      return;
    }

    final score =
        int.parse(_heartRate!) +
        int.parse(_respiratoryEffort!) +
        int.parse(_muscleTone!) +
        int.parse(_reflex!) +
        int.parse(_skinColor!);

    setState(() {
      _totalScore = score;
    });
  }

  String _getApgarInterpretation(int score) {
    if (score >= 7) return "Normal";
    if (score >= 4) return "Moderately depressed";
    return "Severely depressed";
  }

  String _getDetailedInterpretation(int score) {
    if (score >= 7) {
      return "Normal APGAR score indicating good neonatal adaptation. No immediate intervention required. Continue routine newborn care.";
    } else if (score >= 4) {
      return "Moderately depressed APGAR score. Newborn may require stimulation, oxygen, or assisted ventilation. Close monitoring recommended.";
    } else {
      return "Severely depressed APGAR score indicating significant neonatal depression. Immediate resuscitation measures required including ventilation and possible cardiac support.";
    }
  }

  Color _getResultColor(int score) {
    if (score >= 7) return AppTheme.successColor;
    if (score >= 4) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  void _onOptionSelected() {
    if (_heartRate != null &&
        _respiratoryEffort != null &&
        _muscleTone != null &&
        _reflex != null &&
        _skinColor != null) {
      _totalScore = int.parse(_heartRate!) +
          int.parse(_respiratoryEffort!) +
          int.parse(_muscleTone!) +
          int.parse(_reflex!) +
          int.parse(_skinColor!);
    }
  }

  void _clearAll() {
    setState(() {
      _heartRate = null;
      _respiratoryEffort = null;
      _muscleTone = null;
      _reflex = null;
      _skinColor = null;
      _totalScore = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = AppTheme.pediatricsColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.pediatricsColor,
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
                    onPressed: _clearAll,
                    tooltip: 'Reset',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'APGAR Score',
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
                                color: color.withAlpha(30),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '👶 Pediatrics • Neonatology',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Newborn assessment at 1 and 5 minutes post-delivery',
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
                      _buildNoteCard(theme, cs),
                      const SizedBox(height: AppTheme.spaceLg),
                      _buildInputCard(theme, cs),
                      if (_totalScore != null) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        _buildResultsCard(theme, cs),
                        const SizedBox(height: AppTheme.spaceLg),
                        _buildInfoCard(cs),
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

  Widget _buildNoteCard(ThemeData theme, ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.warningColor.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.warningColor.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Important Note',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.warningColor.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Text(
            'APGAR score is typically assessed at 1 and 5 minutes after birth. Each parameter is scored from 0-2 points. Total score ranges from 0-10. This assessment is critical for immediate newborn care decisions.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppTheme.spaceMd,
            runSpacing: AppTheme.spaceSm,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  Icons.medical_services,
                  color: cs.primary.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Text(
                'Newborn Assessment',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Evaluate five key parameters of newborn health',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceXl),

          CalculatorOptionButton(
            selectedValue: _heartRate,
            placeholder: "Select Heart Rate",
            options: heartRateOptions,
            onSelected: (value) => setState(() {
              _heartRate = value;
              _onOptionSelected();
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorOptionButton(
            selectedValue: _respiratoryEffort,
            placeholder: "Select Respiratory Effort",
            options: respiratoryOptions,
            onSelected: (value) => setState(() {
              _respiratoryEffort = value;
              _onOptionSelected();
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorOptionButton(
            selectedValue: _muscleTone,
            placeholder: "Select Muscle Tone",
            options: muscleToneOptions,
            onSelected: (value) => setState(() {
              _muscleTone = value;
              _onOptionSelected();
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorOptionButton(
            selectedValue: _reflex,
            placeholder: "Select Reflex Response",
            options: reflexOptions,
            onSelected: (value) => setState(() {
              _reflex = value;
              _onOptionSelected();
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),

          CalculatorOptionButton(
            selectedValue: _skinColor,
            placeholder: "Select Skin Color",
            options: skinColorOptions,
            onSelected: (value) => setState(() {
              _skinColor = value;
              _onOptionSelected();
            }),
          ),
          const SizedBox(height: AppTheme.spaceLg),
          CalculatorActionRow(onCalculate: _calculate, onReset: _clearAll),
        ],
      );
  }

  Widget _buildResultsCard(ThemeData theme, ColorScheme cs) {
    final score = _totalScore!;
    final interpretation = _getApgarInterpretation(score);
    final detailedInterpretation = _getDetailedInterpretation(score);
    final resultColor = _getResultColor(score);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: resultColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: resultColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: _getResultColor(score),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: const Icon(
                  Icons.baby_changing_station,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spaceLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APGAR Assessment',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(score),
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Newborn Evaluation Results',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spaceXxl),

          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: _getResultColor(score).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(
                color: _getResultColor(score).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  theme,
                  cs,
                  'Total APGAR Score',
                  '$score / 10',
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  theme,
                  cs,
                  'Interpretation',
                  interpretation,
                  isHighlight: true,
                  textColor: _getResultColor(score),
                ),
                const Divider(),
                _buildResultRow(
                  theme,
                  cs,
                  'Heart Rate',
                  _getOptionText(heartRateOptions, _heartRate!),
                ),
                _buildResultRow(
                  theme,
                  cs,
                  'Respiratory Effort',
                  _getOptionText(respiratoryOptions, _respiratoryEffort!),
                ),
                _buildResultRow(
                  theme,
                  cs,
                  'Muscle Tone',
                  _getOptionText(muscleToneOptions, _muscleTone!),
                ),
                _buildResultRow(
                  theme,
                  cs,
                  'Reflex Response',
                  _getOptionText(reflexOptions, _reflex!),
                ),
                _buildResultRow(
                  theme,
                  cs,
                  'Skin Color',
                  _getOptionText(skinColorOptions, _skinColor!),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceLg),

          Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: _getResultColor(score).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: _getResultColor(score).withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.medical_information,
                      color: _getResultColor(score),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      'Clinical Assessment',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(score),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  detailedInterpretation,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getOptionText(List<CalculatorOption> options, String value) {
    return options.firstWhere((option) => option.value == value).label;
  }

  Widget _buildResultRow(
    ThemeData theme,
    ColorScheme cs,
    String label,
    String value, {
    bool isHighlight = false,
    Color? textColor,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isHighlight ? 15 : 14,
                    fontWeight: isHighlight
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color:
                        textColor ??
                        (isHighlight
                            ? cs.primary.withValues(alpha: 0.9)
                            : null),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: isHighlight ? 15 : 14,
                    fontWeight: FontWeight.bold,
                    color:
                        textColor ??
                        (isHighlight
                            ? cs.primary.withValues(alpha: 0.9)
                            : null),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppTheme.spaceXs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(ColorScheme cs) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.1),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: cs.primary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'APGAR Score Reference',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: cs.primary.withValues(alpha: 0.9),
                  fontFamilyFallback: AppTheme.fontFallback,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),
          const Text(
            '• 7-10: Normal - No intervention needed\n'
            '• 4-6: Moderately depressed - May need stimulation and oxygen\n'
            '• 0-3: Severely depressed - Immediate resuscitation required\n\n'
            'APGAR is typically assessed at 1 and 5 minutes after birth, with additional assessments at 10, 15, and 20 minutes if initial scores are low.',
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}
