import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/ethiopian_date.dart';
import '../../../utils/ga_calculator.dart';
import '../../../widgets/ethiopian_calendar_picker.dart';

class GADeliveryCalculator extends StatelessWidget {
  const GADeliveryCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => GADeliveryProvider(),
      child: const GADeliveryView(),
    );
  }
}

class GADeliveryView extends StatelessWidget {
  const GADeliveryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'GA at Delivery Calculator',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: -0.5,
            fontFamily: 'Nyala',
          ),
        ),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        shadowColor: Colors.purple.withOpacity(0.3),
      ),
      body: Consumer<GADeliveryProvider>(
        builder: (context, provider, child) {
          return ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header Card
                Card(
                  elevation: 8,
                  shadowColor: Colors.purple.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF7C3AED),
                          const Color(0xFF8B5CF6),
                          const Color(0xFFA78BFA),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.baby_changing_station,
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'GA at Delivery',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            letterSpacing: -0.5,
                            fontFamily: 'Nyala',
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Calculate gestational age at time of delivery',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Nyala',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // LNMP Section
                Card(
                  elevation: 4,
                  shadowColor: Colors.grey.withOpacity(0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.calendar_today,
                                  color: const Color(0xFF7C3AED),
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
                            'Select the first day of the last menstrual period',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Nyala',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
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
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // DOD Section
                Card(
                  elevation: 4,
                  shadowColor: Colors.grey.withOpacity(0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.event_available,
                                  color: const Color(0xFF7C3AED),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Date of Delivery',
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
                            'Select the actual date when the baby was delivered',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Nyala',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: EthiopianCalendarPicker(
                              buttonText: 'Select Delivery Date',
                              showSelectedDate: true,
                              initialDate: provider.dod ?? EthiopianDate.now(),
                              onDateSelected: (date) {
                                provider.setDod(date);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Results Section
                if (provider.results != null) ...[
                  const SizedBox(height: 32),
                  Card(
                    elevation: 8,
                    shadowColor: Colors.purple.withOpacity(0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            const Color(0xFFFAF5FF),
                            const Color(0xFFF3E8FF),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            // Header with icon and title
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF7C3AED),
                                        const Color(0xFF8B5CF6),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF7C3AED).withOpacity(0.3),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.baby_changing_station,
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
                                        'Delivery Analysis',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF7C3AED),
                                          letterSpacing: -0.5,
                                          fontFamily: 'Nyala',
                                        ),
                                      ),
                                      Text(
                                        'Gestational age at delivery',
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
                            
                            // GA at Delivery - Main highlight
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFF7C3AED),
                                    const Color(0xFF8B5CF6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF7C3AED).withOpacity(0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Gestational Age at Delivery',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Nyala',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${provider.results!.weeks}w ${provider.results!.daysInWeek}d',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -1,
                                      fontFamily: 'Nyala',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Delivery Classification (prominent)
                            if (provider.results!.isPreterm || provider.results!.isTerm || provider.results!.isPostterm) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      _getClassificationColor(provider.results!),
                                      _getClassificationColor(provider.results!).withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getClassificationColor(provider.results!).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _getClassificationIcon(provider.results!),
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Classification',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _getClassificationText(provider.results!),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -0.5,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _getClassificationDescription(provider.results!),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.9),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                            
                            // Other details in a grid
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoCard(
                                    'Expected Due Date',
                                    provider.lnmp!.addDays(280).toString(),
                                    Icons.event,
                                    const Color(0xFF059669),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildInfoCard(
                                    'Conception Date',
                                    provider.lnmp!.addDays(14).toString(),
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
                  ),
                ],
              ],
            ),
          ),
          );
        },
      ),
    );
  }

  Color _getClassificationColor(GACalculationResult result) {
    if (result.isTerm) return const Color(0xFF10B981);
    if (result.isPreterm) return const Color(0xFFF59E0B);
    if (result.isPostterm) return const Color(0xFFEF4444);
    return Colors.grey.shade600;
  }

  IconData _getClassificationIcon(GACalculationResult result) {
    if (result.isTerm) return Icons.check_circle;
    if (result.isPreterm) return Icons.warning;
    if (result.isPostterm) return Icons.error;
    return Icons.help;
  }

  String _getClassificationText(GACalculationResult result) {
    if (result.isTerm) return 'Term';
    if (result.isPreterm) return 'Preterm';
    if (result.isPostterm) return 'Post-term';
    return 'Unknown';
  }

  String _getClassificationDescription(GACalculationResult result) {
    if (result.isTerm) return '37-42 weeks gestation';
    if (result.isPreterm) return 'Less than 37 weeks';
    if (result.isPostterm) return 'More than 42 weeks';
    return '';
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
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
                  color: color.withOpacity(0.1),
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

class GADeliveryProvider extends ChangeNotifier {
  EthiopianDate? _lnmp;
  EthiopianDate? _dod;
  GACalculationResult? _results;

  EthiopianDate? get lnmp => _lnmp;
  EthiopianDate? get dod => _dod;
  GACalculationResult? get results => _results;

  void setLnmp(EthiopianDate date) {
    _lnmp = date;
    _results = null; // Clear previous results
    notifyListeners();
    // Auto-calculate if both dates are available
    if (_dod != null) {
      calculateGA();
    }
  }

  void setDod(EthiopianDate date) {
    _dod = date;
    _results = null; // Clear previous results
    notifyListeners();
    // Auto-calculate if both dates are available
    if (_lnmp != null) {
      calculateGA();
    }
  }

  void calculateGA() {
    if (_lnmp == null || _dod == null) return;

    try {
      final gaResults = GAUtils.calculateGA(_lnmp!, _dod);
      _results = gaResults;
      notifyListeners();
    } catch (e) {
      // Handle error
      notifyListeners();
    }
  }
}
