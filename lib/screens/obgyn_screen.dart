import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/theme.dart';
import '../models/ethiopian_date.dart';
import '../utils/ga_calculator.dart';
import '../widgets/ethiopian_calendar_picker.dart';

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

class ObGynView extends StatelessWidget {
  const ObGynView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ObGyn Calculator')),
      body: Consumer<ObGynProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.pregnant_woman),
                  title: const Text('Gestational age & EDD'),
                  subtitle: const Text('Date by LNMP or early ultrasound'),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today),
                          const SizedBox(width: 8),
                          Text(
                            'Last Normal Menstrual Period',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      EthiopianCalendarPicker(
                        buttonText: 'Select LNMP Date',
                        showSelectedDate: true,
                        initialDate: provider.lnmp ?? EthiopianDate.now(),
                        onDateSelected: (date) => provider.setLnmp(date),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.medical_services),
                          const SizedBox(width: 8),
                          Text(
                            'Early Ultrasound',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      EthiopianCalendarPicker(
                        buttonText: 'Select U/S Date',
                        showSelectedDate: true,
                        initialDate: provider.usDate ?? EthiopianDate.now(),
                        onDateSelected: (date) => provider.setUsDate(date),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: provider.usWeeks,
                              decoration: const InputDecoration(
                                labelText: 'Weeks',
                              ),
                              items: List.generate(45, (i) => i)
                                  .map(
                                    (i) => DropdownMenuItem(
                                      value: i,
                                      child: Text('$i'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) provider.setUsWeeks(v);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: provider.usDays,
                              decoration: const InputDecoration(
                                labelText: 'Days',
                              ),
                              items: List.generate(7, (i) => i)
                                  .map(
                                    (i) => DropdownMenuItem(
                                      value: i,
                                      child: Text('$i'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) provider.setUsDays(v);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (provider.results != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Header with icon and title
                        Row(
                          children: [
                            const Icon(Icons.pregnant_woman),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pregnancy Results',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  Text(
                                    (provider.lnmp != null &&
                                            provider.usDate != null)
                                        ? 'Based on LNMP and early U/S'
                                        : (provider.usDate != null)
                                        ? 'Based on early U/S'
                                        : 'Based on your LNMP date',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        if (provider.results!.containsKey('error')) ...[
                          ListTile(
                            leading: const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                            ),
                            title: Text(provider.results!['error']!),
                          ),
                        ] else ...[
                          // Show results: LNMP and/or U/S based
                          if (provider.lnmp != null &&
                              provider.usDate != null) ...[
                            // Both selected: LNMP card then U/S card
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'LNMP-based',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      provider.results!['lnmp_currentGA'] ??
                                          'N/A',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoCard(
                                            'EDD (LNMP)',
                                            provider.results!['lnmp_edd'] ??
                                                'N/A',
                                            Icons.event,
                                            const Color(0xFF7C3AED),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildInfoCard(
                                            'Conception (LNMP)',
                                            provider.results!['lnmp_conceptionDate'] ??
                                                'N/A',
                                            Icons.favorite,
                                            const Color(0xFFEC4899),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'U/S-based',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF059669),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      provider.results!['us_currentGA'] ??
                                          'N/A',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoCard(
                                            'EDD (U/S)',
                                            provider.results!['us_edd'] ??
                                                'N/A',
                                            Icons.event,
                                            const Color(0xFF7C3AED),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _buildInfoCard(
                                            'Conception (U/S)',
                                            provider.results!['us_conceptionDate'] ??
                                                'N/A',
                                            Icons.favorite,
                                            const Color(0xFFEC4899),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (provider.results!.containsKey('recommendation'))
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.yellow.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.yellow.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        color: Colors.orange.shade700,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          provider.results!['recommendation'] ??
                                              '',
                                          style: TextStyle(
                                            color: Colors.orange.shade800,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ] else if (provider.usDate != null) ...[
                            // Only U/S selected
                            ListTile(
                              leading: const Icon(Icons.medical_services),
                              title: const Text(
                                'Current Gestational Age (U/S)',
                              ),
                              subtitle: Text(
                                '${provider.results!['us_currentGA'] ?? 'N/A'} • ${provider.results!['us_currentStage'] ?? 'N/A'}',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'EDD (U/S)',
                                    provider.results!['us_edd'] ?? 'N/A',
                                    Icons.event,
                                    const Color(0xFF7C3AED),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInfoCard(
                                    'Conception (U/S)',
                                    provider.results!['us_conceptionDate'] ??
                                        'N/A',
                                    Icons.favorite,
                                    const Color(0xFFEC4899),
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            // Only LNMP selected (default)
                            ListTile(
                              leading: const Icon(Icons.calendar_today),
                              title: const Text(
                                'Current Gestational Age (LNMP)',
                              ),
                              subtitle: Text(
                                '${provider.results!['lnmp_currentGA'] ?? provider.results!['currentGA'] ?? 'N/A'} • ${provider.results!['lnmp_currentStage'] ?? provider.results!['currentStage'] ?? 'N/A'}',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'EDD (LNMP)',
                                    provider.results!['lnmp_edd'] ??
                                        provider.results!['edd'] ??
                                        'N/A',
                                    Icons.event,
                                    const Color(0xFF7C3AED),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildInfoCard(
                                    'Conception (LNMP)',
                                    provider.results!['lnmp_conceptionDate'] ??
                                        provider.results!['conceptionDate'] ??
                                        'N/A',
                                    Icons.favorite,
                                    const Color(0xFFEC4899),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                    letterSpacing: 0.5,
                    fontFamily: 'Nyala',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
              fontFamily: 'Nyala',
            ),
          ),
        ],
      ),
    );
  }
}

class ObGynProvider extends ChangeNotifier {
  EthiopianDate? _lnmp;

  EthiopianDate? _usDate;
  int _usWeeks = 0;
  int _usDays = 0;
  Map<String, String>? _results;

  EthiopianDate? get lnmp => _lnmp;
  EthiopianDate? get usDate => _usDate;
  int get usWeeks => _usWeeks;
  int get usDays => _usDays;
  Map<String, String>? get results => _results;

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
}
