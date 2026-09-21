import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants/theme.dart';
import 'package:provider/provider.dart';
import '../models/ethiopian_date.dart';
import '../utils/ga_calculator.dart';
import '../widgets/ethiopian_calendar_picker.dart';
import '../services/history_save_service.dart';
import '../data/calculator_registry.dart';
import 'history_screen.dart';
import 'calculators/obgyn/bishop_score_calculator.dart';
import 'calculators/obgyn/mgso4_protocol_calculator.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';

class ObGynScreen extends StatelessWidget {
  const ObGynScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ObGynProvider(),
      child: const ObGynView(),
    );
  }
}

class ObGynView extends StatefulWidget {
  const ObGynView({super.key});

  @override
  State<ObGynView> createState() => _ObGynViewState();
}

class _ObGynViewState extends State<ObGynView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('ObGyn Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Universal Clinical Search',
            onPressed: () => showSearch(
              context: context,
              delegate: UniversalSearchDelegate(context),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Dual Calendar Converter',
            onPressed: () => CalendarConverterSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const HistoryScreen(module: 'obgyn', moduleName: 'ObGyn'),
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<ObGynProvider>(
          builder: (context, provider, child) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.pregnant_woman),
                    title: const Text('Gestational Age & EDD Calculator'),
                    subtitle: const Text(
                      'Calculate based on LNMP or early ultrasound',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildNoteCard(context),
                const SizedBox(height: 12),
                // ── Additional ObGyn Calculators ──────────────────────────
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.assignment,
                      color: AppTheme.obgynColor,
                    ),
                    title: const Text('Bishop Score'),
                    subtitle: const Text(
                      'Cervical ripening & induction readiness',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BishopScoreCalculator(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.medical_services,
                      color: AppTheme.obgynColor,
                    ),
                    title: const Text('MgSO₄ Eclampsia Protocol'),
                    subtitle: const Text(
                      'Pritchard / Zuspan regimens, toxicity monitoring',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const MgSO4ProtocolCalculator(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // ── GA / EDD Calculator ────────────────────────────────────
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Patient Name (optional)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'e.g., Abeba Mekonnin',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: provider.setPatientName,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildCalculatorCard(
                  context,
                  icon: Icons.calendar_today,
                  title: 'Last Normal Menstrual Period',
                  child: Column(
                    children: [
                      EthiopianCalendarPicker(
                        buttonText: 'Select LNMP Date',
                        showSelectedDate: true,
                        initialDate: provider.lnmp ?? EthiopianDate.now(),
                        onDateSelected: (date) => provider.setLnmp(date),
                      ),
                      if (provider.lnmp != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.08,
                            ),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'LNMP: ${provider.lnmp}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _buildCalculatorCard(
                  context,
                  icon: Icons.medical_services,
                  title: 'Early Ultrasound Dating',
                  child: Column(
                    children: [
                      EthiopianCalendarPicker(
                        buttonText: 'Select U/S Date',
                        showSelectedDate: true,
                        initialDate: provider.usDate ?? EthiopianDate.now(),
                        onDateSelected: (date) => provider.setUsDate(date),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _showWeeksBottomSheet(context, provider),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppTheme.borderColorLight,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Weeks',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: AppTheme.greyDark),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${provider.usWeeks}w',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _showDaysBottomSheet(context, provider),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppTheme.borderColorLight,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Days',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: AppTheme.greyDark),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${provider.usDays}d',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (provider.usDate != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppTheme.warningColor.withValues(
                              alpha: 0.08,
                            ),
                            border: Border.all(
                              color: AppTheme.warningColor.withValues(
                                alpha: 0.15,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppTheme.warningColor.withValues(
                                  alpha: 0.8,
                                ),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'U/S: ${provider.usDate} at ${provider.usWeeks}w ${provider.usDays}d',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (provider.results != null) ...[
                  const SizedBox(height: 12),
                  _buildResultsCard(context, provider),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      shadowColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.warningColor.withValues(alpha: 0.1),
              AppTheme.warningColor.withValues(alpha: 0.15),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: AppTheme.warningColor.withValues(alpha: 0.9),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Important Note',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.warningColor.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '*Ethiopian calendar-based calculations. Use Ethiopian dates and early ultrasound dating for improved accuracy.',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: theme.colorScheme.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildResultsCard(BuildContext context, ObGynProvider provider) {
    final theme = Theme.of(context);

    if (provider.results!.containsKey('error')) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: AppTheme.errorColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  provider.results!['error']!,
                  style: TextStyle(
                    color: AppTheme.errorColor.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Results',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            provider.lnmp != null && provider.usDate != null
                                ? 'Based on LNMP & U/S'
                                : provider.usDate != null
                                ? 'Based on U/S'
                                : 'Based on LNMP',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (provider.lnmp != null)
                  _buildResultRow(
                    context,
                    'LNMP GA',
                    provider.results!['lnmp_currentGA'] ?? 'N/A',
                  ),
                if (provider.lnmp != null)
                  _buildResultRow(
                    context,
                    'LNMP EDD',
                    provider.results!['lnmp_edd'] ?? 'N/A',
                  ),
                if (provider.usDate != null) ...[
                  if (provider.lnmp != null) const SizedBox(height: 8),
                  _buildResultRow(
                    context,
                    'U/S GA',
                    provider.results!['us_currentGA'] ?? 'N/A',
                  ),
                  _buildResultRow(
                    context,
                    'U/S EDD',
                    provider.results!['us_edd'] ?? 'N/A',
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: provider.results == null
                ? null
                : () => provider.saveToHistory(context),
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Save to history'),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Show weeks picker
  void _showWeeksBottomSheet(BuildContext context, ObGynProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                'Select Weeks',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: 45,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text('$index weeks'),
                      selected: provider.usWeeks == index,
                      onTap: () {
                        provider.setUsWeeks(index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  // Show days picker
  void _showDaysBottomSheet(BuildContext context, ObGynProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                'Select Days',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text('$index days'),
                      selected: provider.usDays == index,
                      onTap: () {
                        provider.setUsDays(index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class ObGynProvider extends ChangeNotifier {
  String _patientName = '';
  EthiopianDate? _lnmp;

  EthiopianDate? _usDate;
  int _usWeeks = 0;
  int _usDays = 0;
  Map<String, String>? _results;

  String get patientName => _patientName;
  EthiopianDate? get lnmp => _lnmp;
  EthiopianDate? get usDate => _usDate;
  int get usWeeks => _usWeeks;
  int get usDays => _usDays;
  Map<String, String>? get results => _results;

  void setPatientName(String value) {
    _patientName = value.trim();
    notifyListeners();
  }

  void setLnmp(EthiopianDate date) {
    _lnmp = date;
    _results = null; // Clear previous results
    notifyListeners();
    // Auto-calculate when LNMP is set
    calculateGA();
  }

  void setUsDate(EthiopianDate date) {
    _usDate = date;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void setUsWeeks(int w) {
    _usWeeks = w;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void setUsDays(int d) {
    _usDays = d;
    _results = null;
    notifyListeners();
    calculateGA();
  }

  void calculateGA() {
    try {
      final Map<String, String> out = {};

      // LNMP-based (if LNMP provided)
      if (_lnmp != null) {
        final gaLnmp = GAUtils.calculateGA(_lnmp!, null);
        if (gaLnmp != null) {
          out['lnmp_currentGA'] = '${gaLnmp.weeks}w ${gaLnmp.daysInWeek}d';
          out['lnmp_edd'] = _lnmp!.addDays(280).toString();
          out['lnmp_conceptionDate'] = _lnmp!.addDays(14).toString();
          out['lnmp_currentStage'] = gaLnmp.trimester;
        } else {
          out['lnmp_error'] = 'Invalid LNMP date (cannot be in the future)';
        }
      }

      // U/S-based (if U/S provided)
      if (_usDate != null) {
        final gaUs = GAUtils.calculateGAFromUltrasound(
          _usDate!,
          _usWeeks,
          _usDays,
          null,
        );
        if (gaUs != null) {
          final eddUs = GAUtils.calculateEDDFromUltrasound(
            _usDate!,
            _usWeeks,
            _usDays,
          );
          final derivedLnmp = EthiopianDate.fromFixed(
            _usDate!.fixed - (_usWeeks * 7 + _usDays),
          );
          out['us_currentGA'] = '${gaUs.weeks}w ${gaUs.daysInWeek}d';
          out['us_edd'] = eddUs.toString();
          out['us_conceptionDate'] = derivedLnmp.addDays(14).toString();
          out['us_currentStage'] = gaUs.trimester;
        } else {
          out['us_error'] = 'Invalid ultrasound data';
        }
      }

      // Recommendation when both are provided and valid
      if (_lnmp != null &&
          _usDate != null &&
          !out.containsKey('lnmp_error') &&
          !out.containsKey('us_error')) {
        try {
          final gaLnmp = GAUtils.calculateGA(_lnmp!, null);
          if (gaLnmp != null) {
            // Calculate GA at ultrasound scan date from LNMP
            final gaAtScanFromLnmp = GAUtils.calculateGA(_lnmp!, _usDate);
            if (gaAtScanFromLnmp != null) {
              final lnmpGAAtScan =
                  gaAtScanFromLnmp.weeks * 7 + gaAtScanFromLnmp.daysInWeek;
              final usGAAtScan = _usWeeks * 7 + _usDays;

              // The difference between LNMP-based GA and US GA at scan date
              final diff = (lnmpGAAtScan - usGAAtScan).abs();

              // Use LNMP-based GA at scan to determine margin of error
              final margin = GAUtils.ultrasoundMarginDays(
                gaAtScanFromLnmp.weeks,
              );
              final parameter = GAUtils.getMeasurementParameter(
                gaAtScanFromLnmp.weeks,
              );

              // Build detailed recommendation
              if (diff > margin) {
                out['recommendation'] =
                    'Recommendation: Use Early Ultrasound dating\n\n'
                    'At early scan date:\n'
                    '• LNMP-based GA: ${gaAtScanFromLnmp.weeks}w ${gaAtScanFromLnmp.daysInWeek}d\n'
                    '• U/S-based GA: ${_usWeeks}w ${_usDays}d\n'
                    '• Difference: $diff days\n'
                    '• Margin of error: $margin days ($parameter)\n\n'
                    'Since the difference ($diff days) is GREATER than '
                    'the margin of error ($margin days), ultrasound dating should be used.';
              } else {
                out['recommendation'] =
                    'Recommendation: LNMP dating is acceptable\n\n'
                    'At early scan date:\n'
                    '• LNMP-based GA: ${gaAtScanFromLnmp.weeks}w ${gaAtScanFromLnmp.daysInWeek}d\n'
                    '• U/S-based GA: ${_usWeeks}w ${_usDays}d\n'
                    '• Difference: $diff days\n'
                    '• Margin of error: $margin days ($parameter)\n\n'
                    'Since the difference ($diff days) is LESS THAN OR EQUAL to '
                    'the margin of error ($margin days), both methods are concordant. LNMP dating can be used, '
                    'but if LNMP recall is uncertain, prefer ultrasound dating.';
              }
            }
          }
        } catch (e) {
          // ignore recommendation on error
        }
      }

      if (out.isEmpty) {
        out['error'] = 'Select LNMP and/or early U/S to calculate';
      }

      _results = out;
      notifyListeners();
    } catch (e) {
      _results = {'error': 'Error calculating: ${e.toString()}'};
      notifyListeners();
    }
  }

  Future<void> saveToHistory(BuildContext? context) async {
    if (_results == null || _results!.containsKey('error')) return;

    String summary;
    if (_lnmp != null && _usDate != null) {
      summary =
          'LNMP GA: ${_results!['lnmp_currentGA'] ?? 'N/A'}; U/S GA: ${_results!['us_currentGA'] ?? 'N/A'}';
    } else if (_usDate != null) {
      summary =
          'U/S GA: ${_results!['us_currentGA'] ?? 'N/A'}, EDD: ${_results!['us_edd'] ?? 'N/A'}';
    } else {
      summary =
          'LNMP GA: ${_results!['lnmp_currentGA'] ?? _results!['currentGA'] ?? 'N/A'}, EDD: ${_results!['lnmp_edd'] ?? _results!['edd'] ?? 'N/A'}';
    }

    await HistorySaveService.saveHistoryEntry(
      module: CalculatorModules.obgyn,
      calculatorId: 'obgyn_ga_edd',
      title: 'GA & EDD Calculation',
      summary: summary,
      patientName: _patientName.isEmpty ? null : _patientName,
      detailsJson: _serializeResults(),
      context: context,
      showSnackBar: true,
    );
  }

  String? _serializeResults() {
    if (_results == null || _results!.isEmpty) return null;
    try {
      return jsonEncode(_results);
    } catch (e) {
      return null;
    }
  }
}