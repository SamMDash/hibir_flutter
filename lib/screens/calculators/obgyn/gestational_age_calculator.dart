import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../../constants/theme.dart';
import '../../../data/calculator_registry.dart';
import '../../../models/ethiopian_date.dart';
import '../../../services/history_save_service.dart';
import '../../../utils/ga_calculator.dart';
import '../../../widgets/obstetric_calendar_date_picker.dart';

class GestationalAgeCalculator extends StatefulWidget {
  const GestationalAgeCalculator({super.key});

  @override
  State<GestationalAgeCalculator> createState() =>
      _GestationalAgeCalculatorState();
}

class _GestationalAgeCalculatorState extends State<GestationalAgeCalculator> {
  // Dimmer, refined rose-red / muted cranberry palette for GA & EDD
  static const Color _primaryAccent = Color(0xFFBE123C); // Dimmer Rose-700

  String _patientName = '';
  EthiopianDate? _lnmp;
  EthiopianDate? _usDate;
  int _cycleLength = 28;
  int _usWeeks = -1;
  int _usDays = 0;
  bool _hasUsGestationalAge = false;
  bool _hasCalculated = false;
  bool _useGregorianCalendar = false;

  static const List<String> _gregorianMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _formatDate(EthiopianDate date) {
    if (!_useGregorianCalendar) {
      return '${date.day} ${date.monthAmharic} ${date.year} ዓ.ም.';
    }
    final gregorian = date.toGregorian();
    return '${gregorian.day.toString().padLeft(2, '0')} ${_gregorianMonths[gregorian.month - 1]} ${gregorian.year}';
  }
  Map<String, String>? _results;

  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _patientName = '';
      _nameController.clear();
      _lnmp = null;
      _usDate = null;
      _cycleLength = 28;
      _usWeeks = -1;
      _usDays = 0;
      _hasUsGestationalAge = false;
      _hasCalculated = false;
      _results = null;
    });
  }

  void _calculate() {
    if (_lnmp == null && (_usDate == null || !_hasUsGestationalAge)) {
      setState(() {
        _results = null;
        _hasCalculated = false;
      });
      return;
    }

    final Map<String, String> out = {};

    // 1. LNMP-based
    if (_lnmp != null) {
      final adjustedLnmp = _lnmp!.addDays(_cycleLength - 28);
      final gaLnmp = GAUtils.calculateGA(adjustedLnmp, null);
      if (gaLnmp != null) {
        out['lnmp_currentGA'] = '${gaLnmp.weeks}w ${gaLnmp.daysInWeek}d';
        out['lnmp_weeks'] = '${gaLnmp.weeks}';
        out['lnmp_days'] = '${gaLnmp.daysInWeek}';
        out['lnmp_edd'] = _formatDate(adjustedLnmp.addDays(280));
        out['lnmp_conceptionDate'] = _formatDate(adjustedLnmp.addDays(14));
        out['cycle_length'] = '$_cycleLength';
        out['lnmp_currentStage'] = gaLnmp.trimester;
      } else {
        out['lnmp_error'] = 'Invalid LNMP date (cannot be in the future)';
      }
    }

    // 2. U/S-based
    if (_usDate != null && _hasUsGestationalAge) {
      if (_usDate!.fixed > EthiopianDate.now().fixed) {
        out['us_error'] = 'The ultrasound scan date cannot be in the future.';
      } else if (_lnmp != null &&
          _usDate!.fixed < _lnmp!.addDays(_cycleLength - 28).fixed) {
        out['us_error'] = 'The scan date is before the cycle-adjusted LNMP. Check both dates.';
      } else if (_usWeeks < 0 || _usWeeks > 42 || _usDays < 0 || _usDays > 6) {
        out['us_error'] = 'Enter a valid gestational age at the scan (0–42 weeks and 0–6 days).';
      }
      if (!out.containsKey('us_error')) {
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
        out['us_weeks'] = '${gaUs.weeks}';
        out['us_days'] = '${gaUs.daysInWeek}';
        out['us_edd'] = _formatDate(eddUs);
        out['us_conceptionDate'] = _formatDate(derivedLnmp.addDays(14));
        out['us_currentStage'] = gaUs.trimester;
      } else {
        out['us_error'] = 'Invalid ultrasound scan date';
      }
      }
    }

    // 3. Concordance & Clinical Recommendation
    if (_lnmp != null &&
        _usDate != null &&
        !out.containsKey('lnmp_error') &&
        !out.containsKey('us_error')) {
      try {
        final gaAtScanFromLnmp = GAUtils.calculateGA(
            _lnmp!.addDays(_cycleLength - 28), _usDate);
        if (gaAtScanFromLnmp != null) {
          final lnmpGAAtScan =
              gaAtScanFromLnmp.weeks * 7 + gaAtScanFromLnmp.daysInWeek;
          final usGAAtScan = _usWeeks * 7 + _usDays;
          final diff = (lnmpGAAtScan - usGAAtScan).abs();
          final margin = GAUtils.ultrasoundMarginDays(gaAtScanFromLnmp.weeks);
          final parameter =
              GAUtils.getMeasurementParameter(gaAtScanFromLnmp.weeks);

          out['diff_days'] = '$diff';
          out['margin_days'] = '$margin';
          out['parameter'] = parameter;
          out['lnmp_ga_at_scan'] =
              '${gaAtScanFromLnmp.weeks}w ${gaAtScanFromLnmp.daysInWeek}d';
          out['us_ga_at_scan'] = '${_usWeeks}w ${_usDays}d';

          if (diff > margin && gaAtScanFromLnmp.weeks >= 28) {
            out['decision'] = 'review';
            out['recommendation'] =
                'The dates differ by $diff days, exceeding the third-trimester threshold of $margin days. Do not automatically change the established EDD: third-trimester ultrasound is the least reliable for dating. Review earlier scans and the full clinical history.';
          } else if (diff > margin) {
            out['decision'] = 'ultrasound';
            out['recommendation'] =
                'The dates differ by $diff days, exceeding the ACOG/SMFM redating threshold of $margin days for this gestational age ($parameter dating). If this is the earliest accurate ultrasound, use it to establish the best obstetric EDD and document the decision.';
          } else {
            out['decision'] = 'lnmp';
            out['recommendation'] =
                'The dates differ by $diff days, within the ACOG/SMFM redating threshold of $margin days. Keep the established LNMP-based EDD if the LMP is reliable; use the earliest accurate ultrasound and clinical history to confirm dating.';
          }
        }
      } catch (_) {}
    }

    setState(() {
      _results = out;
      _hasCalculated = true;
    });
  }

  Future<void> _saveHistory() async {
    if (_results == null) return;

    String summary;
    if (_lnmp != null && _usDate != null) {
      summary =
          'LNMP GA: ${_results!['lnmp_currentGA'] ?? 'N/A'}; U/S GA: ${_results!['us_currentGA'] ?? 'N/A'}';
    } else if (_usDate != null) {
      summary =
          'U/S GA: ${_results!['us_currentGA'] ?? 'N/A'}, EDD: ${_results!['us_edd'] ?? 'N/A'}';
    } else {
      summary =
          'LNMP GA: ${_results!['lnmp_currentGA'] ?? 'N/A'}, EDD: ${_results!['lnmp_edd'] ?? 'N/A'}';
    }

    await HistorySaveService.saveHistoryEntry(
      module: CalculatorModules.obgyn,
      calculatorId: 'obgyn_ga_edd',
      title: 'Gestational Age & EDD',
      summary: summary,
      patientName: _patientName.isEmpty ? null : _patientName,
      detailsJson: jsonEncode(_results),
      context: context,
      showSnackBar: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const color = _primaryAccent;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.obgynColor,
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
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Reset',
                    onPressed: _reset,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(
                      60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
                  title: Text(
                    'Gestational Age & EDD',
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
                                '🤰 ObGyn • ${_useGregorianCalendar ? 'Gregorian' : 'Ethiopian'} Calendar',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              _useGregorianCalendar
                                  ? 'Gregorian calendar dates & early scan correlation'
                                  : 'Ethiopian calendar dates (ዓ.ም.) & early scan correlation',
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

              // ── Main Content ──────────────────────────────────────────
              ResponsiveSliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceLg,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Patient Info (Optional) ──────────────────────────────
                    _buildPatientInput(context),
                    const SizedBox(height: AppTheme.spaceMd),
                    _buildCalendarSystemSelector(context),
                    const SizedBox(height: AppTheme.spaceLg),

                    // ── Method 1: LNMP Dating ────────────────────────────────
                    _buildLnmpSection(context),
                    const SizedBox(height: AppTheme.spaceLg),

                    // ── Method 2: Early Ultrasound Dating ───────────────────
                    _buildUltrasoundSection(context),
                    const SizedBox(height: AppTheme.spaceLg),

                    // Results update automatically whenever a dating input changes.
                    if (_hasCalculated && _results != null) ...[
                      const SizedBox(height: AppTheme.spaceXl),
                      _buildResultsSection(context),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildPatientInput(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return TextField(
      controller: _nameController,
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.person_outline_rounded,
          color: cs.onSurfaceVariant,
          size: 20,
        ),
        hintText: 'Patient Name / Card No. (optional)',
        filled: true,
        fillColor: isDark
            ? cs.surfaceContainerHigh
            : cs.surfaceContainerHighest.withValues(alpha: 0.35),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg,
          vertical: AppTheme.spaceMd,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.6),
          ),
        ),
        suffixIcon: _patientName.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.cancel_rounded, size: 18),
                color: cs.onSurfaceVariant,
                onPressed: () {
                  _nameController.clear();
                  setState(() => _patientName = '');
                },
              )
            : null,
      ),
      onChanged: (val) => _patientName = val.trim(),
    );
  }

  Widget _buildCalendarSystemSelector(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Calendar system', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppTheme.spaceSm),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(value: false, label: Text('Ethiopian'), icon: Icon(Icons.calendar_month_rounded)),
              ButtonSegment<bool>(value: true, label: Text('Gregorian'), icon: Icon(Icons.calendar_today_rounded)),
            ],
            selected: {_useGregorianCalendar},
            onSelectionChanged: (selection) {
              setState(() => _useGregorianCalendar = selection.first);
              _calculate();
            },
          ),
          const SizedBox(height: AppTheme.spaceXs),
          Text(
            _useGregorianCalendar
                ? 'Dates are entered and displayed in the Gregorian calendar.'
                : 'Dates are entered and displayed in the Ethiopian calendar (ዓ.ም.).',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildLnmpSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: _lnmp != null
              ? _primaryAccent.withValues(alpha: 0.35)
              : cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.4),
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: _primaryAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(Icons.calendar_month_rounded,
                    color: _primaryAccent, size: 20),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Normal Menstrual Period (LNMP)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '1st day of last cycle in ${_useGregorianCalendar ? 'Gregorian' : 'Ethiopian'} date',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (_lnmp != null)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: cs.onSurfaceVariant,
                  tooltip: 'Clear LNMP',
                  onPressed: () {
                    setState(() => _lnmp = null);
                    _calculate();
                  },
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),
          if (_lnmp == null) ...[
            Center(
              child: ObstetricCalendarDatePicker(
                useGregorian: _useGregorianCalendar,
                buttonText: 'Select LNMP (${_useGregorianCalendar ? 'Gregorian' : 'Ethiopian'} Date)',
                onDateSelected: (date) {
                  setState(() {
                    _lnmp = date;
                  });
                  _calculate();
                },
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: _primaryAccent.withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: _primaryAccent.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: _primaryAccent, size: 22),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected LNMP:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _primaryAccent,
                          ),
                        ),
                        Text(
                          _formatDate(_lnmp!),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => HibirGlassDialog(
                          title: const Text('Change LNMP Date'),
                          content: ObstetricCalendarDatePicker(
                            useGregorian: _useGregorianCalendar,
                            buttonText: 'Pick New Date',
                            initialDate: _lnmp,
                            onDateSelected: (newDate) {
                              Navigator.pop(ctx);
                              setState(() => _lnmp = newDate);
                              _calculate();
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                    label: const Text('Change'),
                  ),
                ],
              ),
            ),
          ],
          if (_lnmp != null) ...[
            const SizedBox(height: AppTheme.spaceMd),
            DropdownButtonFormField<int>(
              value: _cycleLength,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Usual menstrual cycle length',
                helperText: 'For regular cycles only; default is 28 days.',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: List.generate(
                25,
                (i) => DropdownMenuItem(
                  value: i + 21,
                  child: Text('${i + 21} days'),
                ),
              ),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _cycleLength = value);
                _calculate();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUltrasoundSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    const ultrasoundBlue = Color(0xFF0284C7);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: _usDate != null
              ? ultrasoundBlue.withValues(alpha: 0.35)
              : cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.4),
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spaceSm),
                decoration: BoxDecoration(
                  color: ultrasoundBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Icon(Icons.settings_input_antenna_rounded,
                    color: ultrasoundBlue, size: 20),
              ),
              const SizedBox(width: AppTheme.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Early Ultrasound Dating (Scan)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Scan date and biometric age at time of ultrasound',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (_usDate != null)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: cs.onSurfaceVariant,
                  tooltip: 'Clear Ultrasound',
                  onPressed: () {
                    setState(() {
                      _usDate = null;
                      _hasUsGestationalAge = false;
                    });
                    _calculate();
                  },
                ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),

          // Scan Date Picker
          if (_usDate == null) ...[
            Center(
              child: ObstetricCalendarDatePicker(
                useGregorian: _useGregorianCalendar,
                buttonText: 'Select Scan Date (${_useGregorianCalendar ? 'Gregorian' : 'Ethiopian'} Date)',
                onDateSelected: (date) {
                  setState(() => _usDate = date);
                  _calculate();
                },
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: ultrasoundBlue
                    .withValues(alpha: isDark ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(
                  color: ultrasoundBlue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_available_rounded,
                      color: ultrasoundBlue, size: 20),
                  const SizedBox(width: AppTheme.spaceMd),
                  Expanded(
                    child: Text(
                      'Scan: ${_formatDate(_usDate!)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => HibirGlassDialog(
                          title: const Text('Change Scan Date'),
                          content: ObstetricCalendarDatePicker(
                            useGregorian: _useGregorianCalendar,
                            buttonText: 'Pick New Date',
                            initialDate: _usDate,
                            onDateSelected: (newDate) {
                              Navigator.pop(ctx);
                              setState(() => _usDate = newDate);
                              _calculate();
                            },
                          ),
                        ),
                      );
                    },
                    child: const Text('Change'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spaceLg),

            // Gestational Age at Scan Steppers
            Text(
              'Biometric Age at Scan Date:',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Wrap(
              spacing: AppTheme.spaceMd,
              runSpacing: AppTheme.spaceMd,
              children: [
                // Weeks selector
                SizedBox(
                  width: 145,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    onTap: () => _pickWeeksDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
                      decoration: BoxDecoration(
                        color: isDark
                            ? cs.surfaceContainerHighest
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        border: Border.all(
                          color: cs.outlineVariant
                              .withValues(alpha: isDark ? 0.3 : 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Weeks',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurfaceVariant)),
                              Text(_hasUsGestationalAge ? '$_usWeeks w' : 'Select',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                          Icon(Icons.arrow_drop_down_circle_outlined,
                              color: cs.primary, size: 22),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),

                // Days selector
                SizedBox(
                  width: 145,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    onTap: () => _pickDaysDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
                      decoration: BoxDecoration(
                        color: isDark
                            ? cs.surfaceContainerHighest
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        border: Border.all(
                          color: cs.outlineVariant
                              .withValues(alpha: isDark ? 0.3 : 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Days',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurfaceVariant)),
                              Text('$_usDays d',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                          Icon(Icons.arrow_drop_down_circle_outlined,
                              color: cs.primary, size: 22),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              _hasUsGestationalAge
                  ? 'Dating parameter: ${GAUtils.getMeasurementParameter(_usWeeks)} (guideline threshold: ±${GAUtils.ultrasoundMarginDays(_usWeeks)} days)'
                  : 'Select the gestational age shown on the ultrasound report.',
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _pickWeeksDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (ctx) => HibirGlassSurface(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(8),
        radius: AppTheme.radiusXl,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.55,
          child: SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppTheme.spaceLg),
                  child: Text(
                    'Select Biometric Weeks at Scan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: 43,
                    itemBuilder: (ctx, i) {
                      final w = i;
                      final isSel = w == _usWeeks;
                      return ListTile(
                        title: Text('$w weeks'),
                        trailing: isSel
                            ? const Icon(Icons.check, color: _primaryAccent)
                            : null,
                        selected: isSel,
                        onTap: () {
                          setState(() {
                            _usWeeks = w;
                            _hasUsGestationalAge = true;
                          });
                          _calculate();
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickDaysDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (ctx) => HibirGlassSurface(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(8),
        radius: AppTheme.radiusXl,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(AppTheme.spaceLg),
                child: Text(
                  'Select Additional Days (0 - 6)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              for (int d = 0; d < 7; d++)
                ListTile(
                  title: Text('$d days'),
                  trailing: d == _usDays
                      ? const Icon(Icons.check, color: _primaryAccent)
                      : null,
                  selected: d == _usDays,
                  onTap: () {
                    setState(() => _usDays = d);
                    _calculate();
                    Navigator.pop(ctx);
                  },
                ),
              const SizedBox(height: AppTheme.spaceSm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final res = _results!;
    const ultrasoundBlue = Color(0xFF0284C7);

    // The primary result must follow the dating decision, not simply prefer
    // ultrasound whenever one is present.
    final useUltrasound = res['decision'] == 'ultrasound' ||
        (_lnmp == null && _usDate != null);
    final primaryGA = (useUltrasound
            ? res['us_currentGA']
            : res['lnmp_currentGA'] ?? res['us_currentGA']) ??
        'N/A';
    final primaryEDD = (useUltrasound
            ? res['us_edd']
            : res['lnmp_edd'] ?? res['us_edd']) ??
        'N/A';
    final stage = (useUltrasound
            ? res['us_currentStage']
            : res['lnmp_currentStage'] ?? res['us_currentStage']) ??
        'Dating unavailable';

    // Parse weeks for progress bar
    int weeksNum = 0;
    final wStr = (useUltrasound ? res['us_weeks'] : res['lnmp_weeks']) ??
        res['us_weeks'] ?? res['lnmp_weeks'];
    if (wStr != null) {
      weeksNum = int.tryParse(wStr) ?? 0;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (res['lnmp_error'] != null || res['us_error'] != null) ...[
          HibirGlassSurface(
            radius: AppTheme.radiusLg,
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            accentColor: AppTheme.errorColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Check the dating inputs',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                if (res['lnmp_error'] != null)
                  Text('LNMP: ${res['lnmp_error']}'),
                if (res['us_error'] != null)
                  Text('Ultrasound: ${res['us_error']}'),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceMd),
        ],
        // ── Primary Hero Stat Card ─────────────────────────────────
        HibirGlassSurface(
          radius: AppTheme.radiusXl,
          padding: const EdgeInsets.all(AppTheme.spaceXl),
          accentColor: _primaryAccent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                    child: Text(
                      res['decision'] == 'ultrasound'
                          ? 'Dating: Ultrasound'
                          : _lnmp != null
                              ? 'Dating: LNMP'
                              : 'Dating: Ultrasound',
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
                    decoration: BoxDecoration(
                      color: cs.onSurface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    ),
                    child: Text(
                      stage,
                      style: const TextStyle(
                        color: _primaryAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),
              Text(
                'Current Gestational Age',
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.spaceXs),
              Text(
                primaryGA,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
              Divider(color: cs.outlineVariant, height: 1),
              const SizedBox(height: AppTheme.spaceLg),

              // EDD Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expected Delivery (EDD)',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        primaryEDD,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (res['lnmp_conceptionDate'] != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Estimated Conception',
                          style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          res['lnmp_conceptionDate']!,
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceLg),

              // Visual Progress Bar (40 weeks)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pregnancy Timeline',
                        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                      ),
                      Text(
                        '${weeksNum.clamp(0, 42)} / 40 Weeks',
                        style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 11,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    child: LinearProgressIndicator(
                      value: (weeksNum / 40.0).clamp(0.0, 1.0),
                      backgroundColor: cs.surfaceContainerHighest,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(cs.primary),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),

        // ── Discordance & Recommendation (if both available) ───────
        if (res.containsKey('recommendation')) ...[
          HibirGlassSurface(
            radius: AppTheme.radiusLg,
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            accentColor: res['decision'] == 'ultrasound'
                ? AppTheme.warningColor
                : AppTheme.successColor,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  res['decision'] == 'ultrasound'
                      ? Icons.warning_amber_rounded
                      : Icons.verified_rounded,
                  color: res['decision'] == 'ultrasound' ||
                          res['decision'] == 'review'
                      ? const Color(0xFFD97706)
                      : const Color(0xFF059669),
                  size: 24,
                ),
                const SizedBox(width: AppTheme.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        res['decision'] == 'ultrasound'
                            ? 'Consider ultrasound redating'
                            : res['decision'] == 'review'
                                ? 'Review dating discrepancy'
                                : 'LNMP & Ultrasound Concordant',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: res['decision'] == 'ultrasound'
                              ? const Color(0xFF92400E)
                              : const Color(0xFF065F46),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceXs),
                      Text(
                        res['recommendation']!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: res['decision'] == 'ultrasound' ||
                                  res['decision'] == 'review'
                              ? const Color(0xFF78350F)
                              : const Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spaceLg),
        ],

        // ── Detailed Side-by-side Table ───────────────────────────
        Container(
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.4),
            ),
          ),
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dating Method Comparison',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppTheme.spaceMd),
              if (_lnmp != null) ...[
                _buildComparisonRow(
                  context,
                  title: 'LNMP Method',
                  ga: res['lnmp_currentGA'] ?? 'N/A',
                  edd: res['lnmp_edd'] ?? 'N/A',
                  color: _primaryAccent,
                ),
                if (_usDate != null) const Divider(height: AppTheme.spaceLg),
              ],
              if (_usDate != null)
                _buildComparisonRow(
                  context,
                  title: 'Ultrasound Method',
                  ga: res['us_currentGA'] ?? 'N/A',
                  edd: res['us_edd'] ?? 'N/A',
                  color: ultrasoundBlue,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spaceLg),

        // ── Save History Button ────────────────────────────────────
        if (primaryGA != 'N/A') HibirGlassActionButton(
           label: 'Save gestational age result to patient history',
           tooltip: 'Save to Patient History',
           onPressed: _saveHistory,
           width: double.infinity,
           height: 52,
           icon: const Row(
             mainAxisSize: MainAxisSize.min,
             children: [
               Icon(Icons.bookmark_add_outlined, size: 20),
               SizedBox(width: AppTheme.spaceSm),
               Text(
                 'Save to Patient History',
                 style: TextStyle(fontWeight: FontWeight.w700),
               ),
             ],
           ),
           ),
      ],
    );
  }

  Widget _buildComparisonRow(
    BuildContext context, {
    required String title,
    required String ga,
    required String edd,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: 38,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                'GA: $ga',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('EDD',
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
            Text(
              edd,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}
