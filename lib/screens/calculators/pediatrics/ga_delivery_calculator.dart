import 'package:flutter/material.dart';
import '../../../constants/theme.dart';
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
      appBar: AppBar(title: const Text('GA at Delivery'), elevation: 0),
      body: Consumer<GADeliveryProvider>(
        builder: (context, provider, child) {
          return ScrollConfiguration(
            behavior: ScrollConfiguration.of(
              context,
            ).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Main content with padding
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Header Section - matching pediatrics screen style
                        const SizedBox(height: 40),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.pediatricsColor.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.baby_changing_station,
                                  size: 48,
                                  color: AppTheme.pediatricsColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'GA at Delivery',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.pediatricsColor,
                                  fontFamily: 'Nyala',
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Calculate gestational age at time of delivery\nbased on LNMP and delivery date',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.textPrimary,
                                  fontFamily: 'Nyala',
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // LNMP and DOD Section - Side by Side
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // LNMP Section - transparent background
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.transparent,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    children: [
                                      EthiopianCalendarPicker(
                                        buttonText: 'Select LNMP',
                                        showSelectedDate: true,
                                        initialDate:
                                            provider.lnmp ??
                                            EthiopianDate.now(),
                                        onDateSelected: (date) {
                                          provider.setLnmp(date);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 16),

                            // DOD Section - transparent background
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.transparent,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    children: [
                                      EthiopianCalendarPicker(
                                        buttonText: 'Select DoD',
                                        showSelectedDate: true,
                                        initialDate:
                                            provider.dod ?? EthiopianDate.now(),
                                        onDateSelected: (date) {
                                          provider.setDod(date);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Results Section - Full width with no bottom border radius
                  if (provider.results != null) ...[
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
                            AppTheme.cardLight,
                            AppTheme.surfaceLight,
                            AppTheme.primaryLight,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.pediatricsColor.withValues(
                              alpha: 0.15,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, -5),
                          ),
                        ],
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
                                        AppTheme.pediatricsColor,
                                        AppTheme.pediatricsColor.withValues(
                                          alpha: 0.8,
                                        ),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF7C3AED,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.baby_changing_station,
                                    color: AppTheme.cardLight,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Delivery Analysis',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.pediatricsColor,
                                          letterSpacing: -0.5,
                                          fontFamily: 'Nyala',
                                        ),
                                      ),
                                      Text(
                                        'Gestational age at delivery',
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

                            // GA at Delivery - Main highlight
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primaryColor,
                                    AppTheme.secondaryColor,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF37474F,
                                    ).withValues(alpha: 0.3),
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
                                      color: AppTheme.cardLight.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: 'Nyala',
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${provider.results!.weeks}w ${provider.results!.daysInWeek}d',
                                    style: const TextStyle(
                                      color: AppTheme.cardLight,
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
                            if (provider.results!.isPreterm ||
                                provider.results!.isTerm ||
                                provider.results!.isPostterm) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      _getClassificationColor(
                                        provider.results!,
                                      ),
                                      _getClassificationColor(
                                        provider.results!,
                                      ).withValues(alpha: 0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getClassificationColor(
                                        provider.results!,
                                      ).withValues(alpha: 0.3),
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
                                        color: AppTheme.cardLight.withValues(
                                          alpha: 0.2,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _getClassificationIcon(
                                          provider.results!,
                                        ),
                                        color: AppTheme.cardLight,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Classification',
                                            style: TextStyle(
                                              color: AppTheme.cardLight
                                                  .withValues(alpha: 0.9),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _getClassificationText(
                                              provider.results!,
                                            ),
                                            style: const TextStyle(
                                              color: AppTheme.cardLight,
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -0.5,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _getClassificationDescription(
                                              provider.results!,
                                            ),
                                            style: TextStyle(
                                              color: AppTheme.cardLight
                                                  .withValues(alpha: 0.9),
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'Nyala',
                                            ),
                                          ),
                                          if (_getViabilityStatus(
                                            provider.results!,
                                          ).isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.cardLight
                                                    .withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                _getViabilityStatus(
                                                  provider.results!,
                                                ),
                                                style: TextStyle(
                                                  color: AppTheme.cardLight,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily: 'Nyala',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Clinical Information Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardLight,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF6B7280,
                                    ).withValues(alpha: 0.2),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF6B7280,
                                      ).withValues(alpha: 0.05),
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
                                            color: const Color(
                                              0xFF6B7280,
                                            ).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.info_outline,
                                            color: AppTheme.textSecondary,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'Clinical Information',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textPrimary,
                                            fontFamily: 'Nyala',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    _buildClinicalInfo(provider.results!),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],

                            // Medical Standards Reference
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(
                                    0xFF6B7280,
                                  ).withValues(alpha: 0.2),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.library_books,
                                        color: AppTheme.textSecondary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Medical Standards Reference',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textPrimary,
                                          fontFamily: 'Nyala',
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Classifications based on:\n'
                                    '• ACOG Committee Opinion No. 579 (2013) - Definition of Term Pregnancy\n'
                                    '• WHO Guidelines on Preterm Birth Classification\n'
                                    '• Standard obstetric and neonatal care protocols',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                      height: 1.5,
                                      fontFamily: 'Nyala',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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
    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
        return AppTheme.errorColor; // Muted red from your theme
      case 'Extremely Preterm':
        return AppTheme.warningColor; // Muted brown from your theme
      case 'Very Preterm':
        return AppTheme.warningColor; // Muted brown from your theme
      case 'Moderate Preterm':
        return AppTheme.accentBlue; // Muted blue from your theme
      case 'Late Preterm':
        return AppTheme.secondaryColor; // Secondary color from your theme
      case 'Early Term':
        return AppTheme.successColor; // Muted green from your theme
      case 'Full Term':
        return AppTheme.successColor; // Muted green from your theme
      case 'Late Term':
        return AppTheme.primaryColor; // Primary color from your theme
      case 'Postterm':
        return AppTheme.primaryColor; // Primary color from your theme
      default:
        return AppTheme.textSecondary; // Grey - pending
    }
  }

  IconData _getClassificationIcon(GACalculationResult result) {
    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
      case 'Extremely Preterm':
        return Icons.local_hospital; // Critical care needed
      case 'Very Preterm':
        return Icons.warning_amber; // High attention needed
      case 'Moderate Preterm':
      case 'Late Preterm':
        return Icons.watch_later; // Monitoring needed
      case 'Early Term':
      case 'Full Term':
        return Icons.check_circle; // Good outcome
      case 'Late Term':
        return Icons.schedule; // Watch timing
      case 'Postterm':
        return Icons.alarm; // Action may be needed
      default:
        return Icons.help;
    }
  }

  String _getClassificationText(GACalculationResult result) {
    return result.detailedClassification.isNotEmpty
        ? result.detailedClassification
        : 'Classification Pending';
  }

  String _getClassificationDescription(GACalculationResult result) {
    return result.classificationDescription.isNotEmpty
        ? result.classificationDescription
        : 'Gestational age classification';
  }

  Widget _buildClinicalInfo(GACalculationResult result) {
    String clinicalInfo = '';
    String recommendations = '';

    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
        clinicalInfo =
            'Deliveries before 22 weeks are typically considered previable. Intensive care decisions should be individualized.';
        recommendations =
            'Palliative care consultation, family counseling, multidisciplinary team approach.';
        break;
      case 'Extremely Preterm':
        clinicalInfo =
            'High risk for severe complications including respiratory distress syndrome, intraventricular hemorrhage, and necrotizing enterocolitis.';
        recommendations =
            'Immediate NICU care, surfactant therapy, respiratory support, careful monitoring.';
        break;
      case 'Very Preterm':
        clinicalInfo =
            'Significant risk for respiratory and neurological complications. Improved survival rates with specialized care.';
        recommendations =
            'NICU admission, respiratory support, feeding assistance, developmental follow-up.';
        break;
      case 'Moderate Preterm':
        clinicalInfo =
            'Moderate risk for respiratory issues and feeding difficulties. Generally good prognosis with appropriate care.';
        recommendations =
            'Special care nursery or NICU, feeding support, monitor for apnea and temperature instability.';
        break;
      case 'Late Preterm':
        clinicalInfo =
            'Often appears term-like but has increased risk for feeding problems, jaundice, temperature instability, and respiratory issues.';
        recommendations =
            'Close monitoring for first 48-72 hours, lactation support, bilirubin screening, temperature regulation.';
        break;
      case 'Early Term':
        clinicalInfo =
            'Slightly increased risk for respiratory complications and NICU admission compared to full-term deliveries.';
        recommendations =
            'Standard newborn care with attention to feeding establishment and respiratory status.';
        break;
      case 'Full Term':
        clinicalInfo =
            'Optimal timing for delivery with lowest risk for neonatal complications and best outcomes.';
        recommendations =
            'Standard newborn care, routine monitoring, support for breastfeeding establishment.';
        break;
      case 'Late Term':
        clinicalInfo =
            'Slightly increased risk for macrosomia, oligohydramnios, and meconium aspiration.';
        recommendations =
            'Increased fetal surveillance, consider induction if post-dates, monitor for macrosomia.';
        break;
      case 'Postterm':
        clinicalInfo =
            'Increased risk for stillbirth, macrosomia, oligohydramnios, and meconium aspiration syndrome.';
        recommendations =
            'Immediate delivery consideration, fetal monitoring, preparation for possible complications.';
        break;
      default:
        clinicalInfo =
            'Classification pending - ensure accurate gestational age dating.';
        recommendations =
            'Verify dates with ultrasound if available, clinical assessment.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clinical Significance:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            fontFamily: 'Nyala',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          clinicalInfo,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
            height: 1.5,
            fontFamily: 'Nyala',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Recommendations:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            fontFamily: 'Nyala',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          recommendations,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSecondary,
            height: 1.5,
            fontFamily: 'Nyala',
          ),
        ),
      ],
    );
  }

  String _getViabilityStatus(GACalculationResult result) {
    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
        return 'Previable';
      case 'Extremely Preterm':
        return 'Survival with intensive care';
      case 'Very Preterm':
        return 'Good survival with NICU care';
      case 'Moderate Preterm':
      case 'Late Preterm':
        return 'Good prognosis';
      default:
        return '';
    }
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
