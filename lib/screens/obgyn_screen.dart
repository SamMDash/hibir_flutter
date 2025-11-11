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
      backgroundColor: AppTheme.surfaceLight,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.03),
              AppTheme.surfaceLight,
            ],
          ),
        ),
        child: Consumer<ObGynProvider>(
          builder: (context, provider, child) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  // Main content with padding
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.pregnant_woman,
                                  size: 48,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'ObGyn Calculator',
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
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Method selection and LNMP / Ultrasound Sections
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.transparent,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                // Inputs: LNMP (left) and Early U/S (right)
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF1E40AF).withValues(alpha: 0.1),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.calendar_today,
                                                  color: const Color(0xFF1E40AF),
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Last Normal Menstrual Period',
                                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF1F2937),
                                                  fontSize: 18,
                                                  fontFamily: 'Nyala',
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Select the first day of your last menstrual period',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nyala',
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 12),
                                          Center(
                                            child: EthiopianCalendarPicker(
                                              buttonText: 'Select LNMP Date',
                                              showSelectedDate: true,
                                              initialDate: provider.lnmp ?? EthiopianDate.now(),
                                              onDateSelected: (date) {
                                                provider.setLnmp(date);
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF1E40AF).withValues(alpha: 0.1),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.medical_services,
                                                  color: const Color(0xFF1E40AF),
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Early Ultrasound',
                                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF1F2937),
                                                  fontSize: 18,
                                                  fontFamily: 'Nyala',
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Select the ultrasound date and enter GA at scan (weeks + days)',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nyala',
                                            ),
                                            textAlign: TextAlign.center,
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
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Column(
                                                children: [
                                                  const Text('Weeks'),
                                                  const SizedBox(height: 8),
                                                  DropdownButton<int>(
                                                    value: provider.usWeeks,
                                                    items: List.generate(45, (i) => i).map((i) => DropdownMenuItem(value: i, child: Text('$i'))).toList(),
                                                    onChanged: (v) {
                                                      if (v != null) provider.setUsWeeks(v);
                                                    },
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(width: 24),
                                              Column(
                                                children: [
                                                  const Text('Days'),
                                                  const SizedBox(height: 8),
                                                  DropdownButton<int>(
                                                    value: provider.usDays,
                                                    items: List.generate(7, (i) => i).map((i) => DropdownMenuItem(value: i, child: Text('$i'))).toList(),
                                                    onChanged: (v) {
                                                      if (v != null) provider.setUsDays(v);
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Full width results section - no padding
                  if (provider.results != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            const Color(0xFFF0FDF4),
                            const Color(0xFFECFDF5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Header with icon and title
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF10B981),
                                        const Color(0xFF059669),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF10B981).withValues(alpha: 0.3),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.pregnant_woman,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Pregnancy Results',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF059669),
                                          letterSpacing: -0.5,
                                          fontFamily: 'Nyala',
                                        ),
                                      ),
                                      Text(
                                        (provider.lnmp != null && provider.usDate != null)
                                            ? 'Based on LNMP and early U/S'
                                            : (provider.usDate != null)
                                                ? 'Based on early U/S'
                                                : 'Based on your LNMP date',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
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
                            
                            if (provider.results!.containsKey('error')) ...[
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.error_outline,
                                        color: Colors.red.shade600,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        provider.results!['error']!,
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          fontFamily: 'Nyala',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else ...[
                              // Show results: LNMP and/or U/S based
                              if (provider.lnmp != null && provider.usDate != null) ...[
                                // Both selected: show LNMP card then U/S card
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.blue.withValues(alpha: 0.04)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('LNMP-based', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['lnmp_currentGA'] ?? 'N/A', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(child: _buildInfoCard('EDD (LNMP)', provider.results!['lnmp_edd'] ?? 'N/A', Icons.event, const Color(0xFF7C3AED))),
                                          const SizedBox(width: 12),
                                          Expanded(child: _buildInfoCard('Conception (LNMP)', provider.results!['lnmp_conceptionDate'] ?? 'N/A', Icons.favorite, const Color(0xFFEC4899))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green.withValues(alpha: 0.04)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('U/S-based', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF059669))),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['us_currentGA'] ?? 'N/A', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(child: _buildInfoCard('EDD (U/S)', provider.results!['us_edd'] ?? 'N/A', Icons.event, const Color(0xFF7C3AED))),
                                          const SizedBox(width: 12),
                                          Expanded(child: _buildInfoCard('Conception (U/S)', provider.results!['us_conceptionDate'] ?? 'N/A', Icons.favorite, const Color(0xFFEC4899))),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Recommendation card (when both LNMP and U/S provided)
                                if (provider.lnmp != null && provider.usDate != null && provider.results!.containsKey('recommendation')) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.yellow.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.yellow.shade200),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.info_outline, color: Colors.orange.shade700),
                                        const SizedBox(width: 12),
                                        Expanded(child: Text(provider.results!['recommendation'] ?? '', style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w600))),
                                      ],
                                    ),
                                  ),
                                ],
                              ] else if (provider.usDate != null) ...[
                                // Only U/S selected
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF059669),
                                        const Color(0xFF10B981),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    children: [
                                      Text('Current Gestational Age (U/S)', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Nyala')),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['us_currentGA'] ?? 'N/A', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['us_currentStage'] ?? 'N/A', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(children: [Expanded(child: _buildInfoCard('EDD (U/S)', provider.results!['us_edd'] ?? 'N/A', Icons.event, const Color(0xFF7C3AED))), const SizedBox(width: 12), Expanded(child: _buildInfoCard('Conception (U/S)', provider.results!['us_conceptionDate'] ?? 'N/A', Icons.favorite, const Color(0xFFEC4899)))]),
                              ] else ...[
                                // Only LNMP selected (default)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF1E40AF),
                                        const Color(0xFF3B82F6),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Column(
                                    children: [
                                      Text('Current Gestational Age (LNMP)', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Nyala')),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['lnmp_currentGA'] ?? provider.results!['currentGA'] ?? 'N/A', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Text(provider.results!['lnmp_currentStage'] ?? provider.results!['currentStage'] ?? 'N/A', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 16, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(children: [Expanded(child: _buildInfoCard('EDD (LNMP)', provider.results!['lnmp_edd'] ?? provider.results!['edd'] ?? 'N/A', Icons.event, const Color(0xFF7C3AED))), const SizedBox(width: 12), Expanded(child: _buildInfoCard('Conception (LNMP)', provider.results!['lnmp_conceptionDate'] ?? provider.results!['conceptionDate'] ?? 'N/A', Icons.favorite, const Color(0xFFEC4899)))]),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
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
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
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
        final gaUs = GAUtils.calculateGAFromUltrasound(_usDate!, _usWeeks, _usDays, null);
        if (gaUs != null) {
          final eddUs = GAUtils.calculateEDDFromUltrasound(_usDate!, _usWeeks, _usDays);
          final derivedLnmp = EthiopianDate.fromFixed(_usDate!.fixed - (_usWeeks * 7 + _usDays));
          out['us_currentGA'] = '${gaUs.weeks}w ${gaUs.daysInWeek}d';
          out['us_edd'] = eddUs.toString();
          out['us_conceptionDate'] = derivedLnmp.addDays(14).toString();
          out['us_currentStage'] = gaUs.trimester;
        } else {
          out['us_error'] = 'Invalid ultrasound data';
        }
      }

      // Recommendation when both are provided and valid
      if (_lnmp != null && _usDate != null && !out.containsKey('lnmp_error') && !out.containsKey('us_error')) {
        try {
          final gaLnmp = GAUtils.calculateGA(_lnmp!, null);
          if (gaLnmp != null) {
            final lnmpTotal = gaLnmp.weeks * 7 + gaLnmp.daysInWeek;
            final usTotal = _usWeeks * 7 + _usDays;
            final diff = (lnmpTotal - usTotal).abs();
            final margin = GAUtils.ultrasoundMarginDays(_usWeeks, _usDays);
            if (diff > margin) {
              out['recommendation'] = 'Recommendation: prefer U/S dating — discrepancy of $diff days exceeds the expected U/S margin of $margin days for a scan at ${_usWeeks}w ${_usDays}d.';
            } else {
              out['recommendation'] = 'Recommendation: LNMP and U/S are concordant (discrepancy $diff days ≤ margin $margin days). Either method is acceptable; if LNMP recall is unreliable prefer U/S.';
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
      _results = {
        'error': 'Error calculating: ${e.toString()}',
      };
      notifyListeners();
    }
  }
}