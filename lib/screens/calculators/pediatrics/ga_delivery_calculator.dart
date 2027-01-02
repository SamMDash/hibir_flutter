import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import '../../../constants/theme.dart';
import '../../../models/ethiopian_date.dart';
import '../../../utils/ga_calculator.dart';
import '../../../widgets/obstetric_calendar_date_picker.dart';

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
          child: Consumer<GADeliveryProvider>(
            builder: (context, provider, child) {
              return CustomScrollView(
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
                        onPressed: () => provider.reset(),
                        tooltip: 'Reset',
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      titlePadding: const EdgeInsets.fromLTRB(
                          60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                      title: Text(
                        'GA at Delivery',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      background: HibirHeaderBackdrop(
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
                                '👶 Pediatrics • Gestational Age',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Gestational age at delivery based on LNMP and DoD',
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
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTheme.spaceMd),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Calendar system',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                )),
                            const SizedBox(height: AppTheme.spaceSm),
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text('Ethiopian'),
                                  icon: Icon(Icons.calendar_month_rounded),
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text('Gregorian'),
                                  icon: Icon(Icons.calendar_today_rounded),
                                ),
                              ],
                              selected: {provider.useGregorianCalendar},
                              onSelectionChanged: (selection) =>
                                  provider.setCalendarSystem(selection.first),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              provider.useGregorianCalendar
                                  ? 'Enter dates using the Gregorian calendar.'
                                  : 'Enter dates using the Ethiopian calendar (ዓ.ም.).',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceLg),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ObstetricCalendarDatePicker(
                            useGregorian: provider.useGregorianCalendar,
                            buttonText: provider.lnmp == null
                                ? 'Select LNMP'
                                : 'Change LNMP',
                            initialDate: provider.lnmp,
                            onDateSelected: provider.setLnmp,
                          ),
                          if (provider.lnmp != null) ...[
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'LNMP: ${_formatDate(provider.lnmp!, provider.useGregorianCalendar)}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppTheme.spaceLg),
                          ObstetricCalendarDatePicker(
                            useGregorian: provider.useGregorianCalendar,
                            buttonText: provider.dod == null
                                ? 'Select Date of Delivery'
                                : 'Change Date of Delivery',
                            initialDate: provider.dod,
                            onDateSelected: provider.setDod,
                          ),
                          if (provider.dod != null) ...[
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Date of delivery: ${_formatDate(provider.dod!, provider.useGregorianCalendar)}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (provider.results != null) ...[
                        const SizedBox(height: AppTheme.spaceXl),
                        _buildResultsCard(context, provider.results!),
                      ],
                      const SizedBox(height: AppTheme.spaceLg),
                      _buildInfoCard(cs),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
        ),
      ),
      ),
    );
  }

  String _formatDate(EthiopianDate date, bool gregorian) {
    if (!gregorian) return date.toString();
    final value = date.toGregorian();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${value.day.toString().padLeft(2, '0')} ${months[value.month - 1]} ${value.year}';
  }

  Widget _buildResultsCard(
    BuildContext context,
    GACalculationResult result,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return HibirGlassSurface(
      radius: AppTheme.radiusXl,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      accentColor: cs.primary,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                ),
                child: Icon(
                  Icons.baby_changing_station,
                  color: cs.surface,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppTheme.spaceLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Analysis',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Gestational age at delivery',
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
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceXl),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              border: Border.all(color: cs.primary, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  'Gestational Age at Delivery',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: cs.primary.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  '${result.weeks}w ${result.daysInWeek}d',
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.spaceXl),

          if (result.isPreterm || result.isTerm || result.isPostterm) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceXl),
              decoration: BoxDecoration(
                color: _getClassificationColor(result).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                border: Border.all(
                  color: _getClassificationColor(result),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceLg),
                    decoration: BoxDecoration(
                      color: _getClassificationColor(result),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Icon(
                      _getClassificationIcon(result),
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceLg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Classification',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: _getClassificationColor(result),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          _getClassificationText(result),
                          style: TextStyle(
                            color: _getClassificationColor(result),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          _getClassificationDescription(result),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (_getViabilityStatus(result).isNotEmpty) ...[
                          const SizedBox(height: AppTheme.spaceSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceMd,
                              vertical: AppTheme.spaceSm,
                            ),
                            decoration: BoxDecoration(
                              color: _getClassificationColor(result).withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                            ),
                            child: Text(
                              _getViabilityStatus(result),
                              style: TextStyle(
                                color: _getClassificationColor(result),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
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

            const SizedBox(height: AppTheme.spaceLg),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTheme.spaceXl),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: cs.outlineVariant,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppTheme.spaceSm),
                        decoration: BoxDecoration(
                          color: cs.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: Icon(
                          Icons.info_outline,
                          color: cs.secondary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceMd),
                      Text(
                        'Clinical Information',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceLg),
                  _buildClinicalInfo(result, theme, cs),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceXl),
          ],

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: cs.outlineVariant,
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
                      color: cs.onSurfaceVariant,
                      size: 16,
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(
                      'Medical Standards Reference',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Text(
                  'Classifications based on:\n'
                  '• ACOG Committee Opinion No. 579 (2013) - Definition of Term Pregnancy\n'
                  '• WHO Guidelines on Preterm Birth Classification\n'
                  '• Standard obstetric and neonatal care protocols',
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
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
          Wrap(
            spacing: AppTheme.spaceSm,
            runSpacing: AppTheme.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.medical_information,
                color: cs.primary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Text(
                'Gestational Age Classification',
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
          _buildInfoRow("Extremely Preterm", "< 28 weeks"),
          _buildInfoRow("Very Preterm", "28 - 31+6 weeks"),
          _buildInfoRow("Moderate Preterm", "32 - 33+6 weeks"),
          _buildInfoRow("Late Preterm", "34 - 36+6 weeks"),
          _buildInfoRow("Early Term", "37 - 38+6 weeks"),
          _buildInfoRow("Full Term", "39 - 40+6 weeks"),
          _buildInfoRow("Late Term", "41 - 41+6 weeks"),
          _buildInfoRow("Postterm", "≥ 42 weeks"),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Reference: ACOG/WHO clinical definitions',
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: Wrap(
        spacing: AppTheme.spaceSm,
        runSpacing: AppTheme.spaceXs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Text(desc, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Color _getClassificationColor(GACalculationResult result) {
    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
        return AppTheme.errorColor;
      case 'Extremely Preterm':
        return AppTheme.warningColor;
      case 'Very Preterm':
        return AppTheme.warningColor;
      case 'Moderate Preterm':
        return AppTheme.warningColor;
      case 'Late Preterm':
        return AppTheme.warningColor;
      case 'Early Term':
        return AppTheme.successColor;
      case 'Full Term':
        return AppTheme.successColor;
      case 'Late Term':
        return AppTheme.primaryColor;
      case 'Postterm':
        return AppTheme.errorColor;
      default:
        return AppTheme.warningColor;
    }
  }

  IconData _getClassificationIcon(GACalculationResult result) {
    switch (result.detailedClassification) {
      case 'Extremely Early Preterm':
      case 'Extremely Preterm':
        return Icons.local_hospital;
      case 'Very Preterm':
        return Icons.warning_amber;
      case 'Moderate Preterm':
      case 'Late Preterm':
        return Icons.watch_later;
      case 'Early Term':
      case 'Full Term':
        return Icons.check_circle;
      case 'Late Term':
        return Icons.schedule;
      case 'Postterm':
        return Icons.alarm;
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

  Widget _buildClinicalInfo(
    GACalculationResult result,
    ThemeData theme,
    ColorScheme cs,
  ) {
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
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          clinicalInfo,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),
        Text(
          'Recommendations:',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spaceSm),
        Text(
          recommendations,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
            height: 1.5,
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
  bool _useGregorianCalendar = false;

  bool get useGregorianCalendar => _useGregorianCalendar;

  void setCalendarSystem(bool useGregorian) {
    if (_useGregorianCalendar == useGregorian) return;
    _useGregorianCalendar = useGregorian;
    notifyListeners();
  }

  EthiopianDate? get lnmp => _lnmp;
  EthiopianDate? get dod => _dod;
  GACalculationResult? get results => _results;

  void setLnmp(EthiopianDate date) {
    _lnmp = date;
    _results = null;
    notifyListeners();
    if (_dod != null) {
      calculateGA();
    }
  }

  void setDod(EthiopianDate date) {
    _dod = date;
    _results = null;
    notifyListeners();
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
      notifyListeners();
    }
  }

  void reset() {
    _lnmp = null;
    _dod = null;
    _results = null;
    notifyListeners();
  }
}
