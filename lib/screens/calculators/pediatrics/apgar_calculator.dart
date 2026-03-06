import 'package:flutter/material.dart';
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
    return Scaffold(
      appBar: AppBar(title: const Text('APGAR Score'), elevation: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.03),
              AppTheme.cardLight,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF6366F1,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.baby_changing_station,
                              size: 48,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'APGAR Score',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                              fontFamily: 'Nyala',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          color: Colors.transparent,
                        ),
                        child: _buildNoteCard(),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(16)),
                          color: Colors.transparent,
                        ),
                        child: _buildInputCard(),
                      ),
                    ],
                  ),
                ),
                if (_totalScore != null)
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.cardLight,
                          AppTheme.accentBlue,
                          AppTheme.primaryLight,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentBlue.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: _buildResultsCard(),
                  ),
                if (_totalScore != null)
                  Container(
                    width: double.infinity,
                    color: AppTheme.cardLight,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildInfoCard(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withValues(alpha: 0.1),
          border: Border.all(
            color: AppTheme.warningColor.withValues(alpha: 0.25),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(16),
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
                const SizedBox(width: 8),
                Text(
                  'Important Note',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.warningColor.withValues(alpha: 0.9),
                    fontFamily: 'Nyala',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'APGAR score is typically assessed at 1 and 5 minutes after birth. Each parameter is scored from 0-2 points. Total score ranges from 0-10. This assessment is critical for immediate newborn care decisions.',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title section
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.medical_services,
                  color: AppTheme.primaryColor.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Newborn Assessment',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Evaluate five key parameters of newborn health',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              fontFamily: 'Nyala',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          CalculatorOptionButton(
            selectedValue: _heartRate,
            placeholder: "Select Heart Rate",
            options: heartRateOptions,
            onSelected: (value) => setState(() => _heartRate = value),
          ),
          const SizedBox(height: 16),

          CalculatorOptionButton(
            selectedValue: _respiratoryEffort,
            placeholder: "Select Respiratory Effort",
            options: respiratoryOptions,
            onSelected: (value) => setState(() => _respiratoryEffort = value),
          ),
          const SizedBox(height: 16),

          CalculatorOptionButton(
            selectedValue: _muscleTone,
            placeholder: "Select Muscle Tone",
            options: muscleToneOptions,
            onSelected: (value) => setState(() => _muscleTone = value),
          ),
          const SizedBox(height: 16),

          CalculatorOptionButton(
            selectedValue: _reflex,
            placeholder: "Select Reflex Response",
            options: reflexOptions,
            onSelected: (value) => setState(() => _reflex = value),
          ),
          const SizedBox(height: 16),

          CalculatorOptionButton(
            selectedValue: _skinColor,
            placeholder: "Select Skin Color",
            options: skinColorOptions,
            onSelected: (value) => setState(() => _skinColor = value),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _calculate,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calculate Score'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    foregroundColor: AppTheme.cardLight,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: _clearAll,
                icon: const Icon(Icons.refresh),
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.greyMedium.withValues(alpha: 0.25),
                  foregroundColor: AppTheme.greyDark,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard() {
    final score = _totalScore!;
    final interpretation = _getApgarInterpretation(score);
    final detailedInterpretation = _getDetailedInterpretation(score);

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and title - matching ObGyn style
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getResultColor(score),
                      _getResultColor(score).withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _getResultColor(score).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.baby_changing_station,
                  color: AppTheme.cardLight,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APGAR Assessment',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(score),
                        letterSpacing: -0.5,
                        fontFamily: 'Nyala',
                      ),
                    ),
                    Text(
                      'Newborn Evaluation Results',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Nyala',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // Main Results
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getResultColor(score).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _getResultColor(score).withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildResultRow(
                  'Total APGAR Score',
                  '$score / 10',
                  isHighlight: true,
                ),
                const Divider(),
                _buildResultRow(
                  'Interpretation',
                  interpretation,
                  isHighlight: true,
                  textColor: _getResultColor(score),
                ),
                const Divider(),
                _buildResultRow(
                  'Heart Rate',
                  _getOptionText(heartRateOptions, _heartRate!),
                ),
                _buildResultRow(
                  'Respiratory Effort',
                  _getOptionText(respiratoryOptions, _respiratoryEffort!),
                ),
                _buildResultRow(
                  'Muscle Tone',
                  _getOptionText(muscleToneOptions, _muscleTone!),
                ),
                _buildResultRow(
                  'Reflex Response',
                  _getOptionText(reflexOptions, _reflex!),
                ),
                _buildResultRow(
                  'Skin Color',
                  _getOptionText(skinColorOptions, _skinColor!),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Clinical Interpretation
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getResultColor(score).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(width: 8),
                    Text(
                      'Clinical Assessment',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getResultColor(score),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  detailedInterpretation,
                  style: const TextStyle(fontSize: 13, height: 1.4),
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
    String label,
    String value, {
    bool isHighlight = false,
    Color? textColor,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
                            ? AppTheme.accentBlue.withValues(alpha: 0.9)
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
                            ? AppTheme.accentBlue.withValues(alpha: 0.9)
                            : null),
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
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

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        border: Border.all(
          color: AppTheme.primaryColor.withValues(alpha: 0.25),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: AppTheme.primaryColor.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Text(
                'APGAR Score Reference',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor.withValues(alpha: 0.9),
                  fontFamily: 'Nyala',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
