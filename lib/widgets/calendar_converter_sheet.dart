import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/ethiopian_date.dart';
import '../constants/theme.dart';
import 'hibir_glass_components.dart';

/// Modal bottom sheet for bi-directional Ethiopian ↔ Gregorian date conversion
/// and streamlined clinical appointment scheduling.
class CalendarConverterSheet extends StatefulWidget {
  const CalendarConverterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      builder: (_) => const CalendarConverterSheet(),
    );
  }

  @override
  State<CalendarConverterSheet> createState() => _CalendarConverterSheetState();
}

class _CalendarConverterSheetState extends State<CalendarConverterSheet> {
  // Mode: true = Ethiopian to Gregorian, false = Gregorian to Ethiopian
  bool _isEthiopianToGregorian = true;
  bool _showAppointmentTools = false;

  late EthiopianDate _selectedEthDate;
  late DateTime _selectedGregDate;

  // ── Clinical Appointment Scheduling State ──────────────────────────────────
  int _intervalDays = 14;
  late final TextEditingController _manualIntervalController;
  String _intervalUnit = 'Days'; // 'Days', 'Weeks', 'Months'

  // Target clinic weekday: null = Any Day (exact target), 1 = Mon ... 7 = Sun
  int? _targetWeekday;

  // Custom selected appointment date if user tapped a specific day cell or option card
  DateTime? _customSelectedAppointment;

  // Calendar week offset (0 = centered on appointment window, -1 = prev week, +1 = next week)
  int _calendarWeekOffset = 0;

  static const List<String> _weekdaysShortAmharic = [
    'ሰኞ',
    'ማክ',
    'ረቡ',
    'ሐሙ',
    'ዓር',
    'ቅዳ',
    'እሑ',
  ];

  static const List<String> _weekdaysShortEnglish = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthsShortAmharic = [
    'መስ',
    'ጥቅ',
    'ሕዳ',
    'ታሕ',
    'ጥር',
    'የካ',
    'መጋ',
    'ሚያ',
    'ግን',
    'ሰኔ',
    'ሐም',
    'ነሐ',
    'ጳጉ',
  ];

  static const List<String> _monthsShortEnglish = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedGregDate = DateTime(now.year, now.month, now.day);
    _selectedEthDate = EthiopianDate.fromGregorian(_selectedGregDate);
    _manualIntervalController = TextEditingController(text: '$_intervalDays');
  }

  @override
  void dispose() {
    _manualIntervalController.dispose();
    super.dispose();
  }

  void _onEthDateChanged(int year, int month, int day) {
    setState(() {
      _selectedEthDate = EthiopianDate(year: year, month: month, day: day);
      _selectedGregDate = _selectedEthDate.toGregorian();
      _customSelectedAppointment = null;
      _calendarWeekOffset = 0;
    });
  }

  void _onGregDateChanged(DateTime date) {
    setState(() {
      _selectedGregDate = DateTime(date.year, date.month, date.day);
      _selectedEthDate = EthiopianDate.fromGregorian(_selectedGregDate);
      _customSelectedAppointment = null;
      _calendarWeekOffset = 0;
    });
  }

  void _applyOffset(int days) {
    setState(() {
      _intervalDays = days;
      _manualIntervalController.text = '$days';
      _intervalUnit = 'Days';
      _customSelectedAppointment = null;
      _calendarWeekOffset = 0;
    });
    final updatedGreg = _selectedGregDate.add(Duration(days: days));
    _onGregDateChanged(updatedGreg);
  }

  void _updateInterval(int value, {String? unit}) {
    final activeUnit = unit ?? _intervalUnit;
    int computedDays = value;
    if (activeUnit == 'Weeks') {
      computedDays = value * 7;
    } else if (activeUnit == 'Months') {
      computedDays = value * 30;
    }

    setState(() {
      _intervalDays = computedDays < 0 ? 0 : computedDays;
      _intervalUnit = activeUnit;
      _manualIntervalController.text = '$value';
      _customSelectedAppointment = null;
      _calendarWeekOffset = 0;
    });
  }

  // ── Calculation Properties ────────────────────────────────────────────────
  DateTime get _baseDate => _selectedGregDate;

  DateTime get _exactTargetDate => _baseDate.add(Duration(days: _intervalDays));

  DateTime? get _prevNearestWeekday {
    if (_targetWeekday == null) return null;
    final target = _exactTargetDate;
    if (target.weekday == _targetWeekday) return target;
    final daysBack = (target.weekday - _targetWeekday! + 7) % 7;
    return target.subtract(Duration(days: daysBack));
  }

  DateTime? get _nextNearestWeekday {
    if (_targetWeekday == null) return null;
    final target = _exactTargetDate;
    if (target.weekday == _targetWeekday) return target;
    final daysForward = (_targetWeekday! - target.weekday + 7) % 7;
    return target.add(Duration(days: daysForward));
  }

  DateTime get _defaultAppointmentDate {
    if (_targetWeekday == null) return _exactTargetDate;
    if (_exactTargetDate.weekday == _targetWeekday) return _exactTargetDate;
    final prev = _prevNearestWeekday!;
    final next = _nextNearestWeekday!;
    final diffPrev = _exactTargetDate.difference(prev).inDays.abs();
    final diffNext = next.difference(_exactTargetDate).inDays.abs();
    return diffNext < diffPrev ? next : prev;
  }

  DateTime get _effectiveAppointmentDate =>
      _customSelectedAppointment ?? _defaultAppointmentDate;

  // ── Date Formatting Helpers ───────────────────────────────────────────────
  String _formatEthDate(EthiopianDate eth) {
    final monthName = EthiopianDate.monthsAmharic[eth.month - 1];
    return '$monthName ${eth.day}, ${eth.year} ዓ.ም.';
  }

  String _formatEthDateFull(EthiopianDate eth, DateTime greg) {
    final weekdayName = EthiopianDate.weekdaysAmharic[greg.weekday % 7];
    final monthName = EthiopianDate.monthsAmharic[eth.month - 1];
    return '$weekdayName፣ $monthName ${eth.day} ቀን ${eth.year} ዓ.ም.';
  }

  String _formatGregDate(DateTime greg) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    final dayName = weekdays[greg.weekday - 1];
    final monthName = months[greg.month - 1];
    return '$dayName, $monthName ${greg.day}, ${greg.year}';
  }

  String _getAmharicWeekday(DateTime greg) {
    final index = greg.weekday % 7;
    return EthiopianDate.weekdaysAmharic[index];
  }

  List<List<DateTime>> _generateCalendarWeeks() {
    final anchor = _exactTargetDate.add(Duration(days: _calendarWeekOffset * 7));
    final anchorMonday = anchor.subtract(Duration(days: anchor.weekday - 1));
    final startMonday = anchorMonday.subtract(const Duration(days: 7));

    final weeks = <List<DateTime>>[];
    for (int w = 0; w < 3; w++) {
      final week = <DateTime>[];
      final weekStart = startMonday.add(Duration(days: w * 7));
      for (int d = 0; d < 7; d++) {
        week.add(weekStart.add(Duration(days: d)));
      }
      weeks.add(week);
    }
    return weeks;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final ethStr = _formatEthDate(_selectedEthDate);
    final gregStr = _formatGregDate(_selectedGregDate);
    final amharicDay = _getAmharicWeekday(_selectedGregDate);

    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle(
        style: TextStyle(
          color: cs.onSurface,
          decoration: TextDecoration.none,
          fontFamilyFallback: AppTheme.fontFallback,
        ),
        child: HibirGlassSurface(
          padding: EdgeInsets.only(
            top: AppTheme.spaceMd,
            left: AppTheme.spaceLg,
            right: AppTheme.spaceLg,
            bottom: MediaQuery.of(context).viewInsets.bottom + AppTheme.spaceXl,
          ),
          radius: 32,
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Drag handle ────────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: cs.outlineVariant.withAlpha(160),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Header ────────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppTheme.spaceSm),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          ),
                          child: const Icon(Icons.calendar_month, color: AppTheme.primaryColor, size: 20),
                        ),
                        const SizedBox(width: AppTheme.spaceSm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Calendar Converter',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Convert Ethiopian and Gregorian dates',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Mode Switch ────────────────────────────────────────────────
                Center(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: true,
                        label: Text('Ethiopian → Gregorian'),
                        icon: Icon(Icons.swap_horiz, size: 16),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text('Gregorian → Ethiopian'),
                        icon: Icon(Icons.swap_horiz, size: 16),
                      ),
                    ],
                    selected: {_isEthiopianToGregorian},
                    onSelectionChanged: (set) {
                      setState(() => _isEthiopianToGregorian = set.first);
                    },
                  ),
                ),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Base Date Input Controls ───────────────────────────────────
                if (_isEthiopianToGregorian)
                  _buildEthiopianInputSection(theme, cs)
                else
                  _buildGregorianInputSection(theme, cs),

                const SizedBox(height: AppTheme.spaceMd),

                // ── Result Display Card ────────────────────────────────────────
                Card(
                  elevation: 0,
                  color: cs.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    side: BorderSide(color: cs.outlineVariant.withAlpha(80)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      color: cs.surfaceContainerHighest.withAlpha(40),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Equivalent date',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: cs.primary,
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              onTap: () {
                                final textToCopy = '$amharicDay $ethStr ($gregStr)';
                                Clipboard.setData(ClipboardData(text: textToCopy));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Copied date to clipboard!'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                child: Row(
                                  children: [
                                    Icon(Icons.copy_rounded, size: 14, color: cs.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Copy',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spaceSm),
                        // Ethiopian formatted date
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('🇪🇹  ', style: TextStyle(fontSize: 16)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$amharicDay, $ethStr',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Ethiopian Calendar (ዓ.ም.)',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: AppTheme.spaceMd),
                        // Gregorian formatted date
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('🌐  ', style: TextStyle(fontSize: 16)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    gregStr,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Gregorian Calendar (G.C.)',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spaceLg),

                                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(
                      () => _showAppointmentTools = !_showAppointmentTools,
                    ),
                    icon: Icon(
                      _showAppointmentTools
                          ? Icons.expand_less_rounded
                          : Icons.event_available_rounded,
                    ),
                    label: Text(
                      _showAppointmentTools
                          ? 'Hide follow-up planner'
                          : 'Plan a follow-up',
                    ),
                  ),
                ),
                if (_showAppointmentTools) ...[
// ─────────────────────────────────────────────────────────────
                // ── SECTION 2: APPOINTMENT & CLINIC DAYS PLANNER ─────────────
                // ─────────────────────────────────────────────────────────────
                _buildAppointmentSectionHeader(theme, cs),
                const SizedBox(height: AppTheme.spaceMd),

                // Preset Chips
                Text(
                  'Clinical Follow-Up Presets (Calculate Future Date):',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Wrap(
                  spacing: AppTheme.spaceSm,
                  runSpacing: AppTheme.spaceXs,
                  children: [
                    _PresetChip(
                      label: '+7 Days (1 Wk)',
                      tooltip: 'Antibiotic check / wound review',
                      onTap: () => _applyOffset(7),
                    ),
                    _PresetChip(
                      label: '+14 Days (2 Wks)',
                      tooltip: 'PID review / suture removal / lab recheck',
                      onTap: () => _applyOffset(14),
                    ),
                    _PresetChip(
                      label: '+28 Days (4 Wks)',
                      tooltip: 'Routine ANC visit / chronic OPD refill',
                      onTap: () => _applyOffset(28),
                    ),
                    _PresetChip(
                      label: '+6 Weeks',
                      tooltip: 'PNC visit / Infant immunization (Penta-1)',
                      onTap: () => _applyOffset(42),
                    ),
                    _PresetChip(
                      label: '+6 Months',
                      tooltip: 'TB continuation completion / ART review',
                      onTap: () => _applyOffset(182),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.today, size: 16),
                      label: const Text('Today'),
                      onPressed: () {
                        final now = DateTime.now();
                        setState(() {
                          _intervalDays = 0;
                          _manualIntervalController.text = '0';
                          _customSelectedAppointment = null;
                          _calendarWeekOffset = 0;
                        });
                        _onGregDateChanged(DateTime(now.year, now.month, now.day));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Manual Interval Input ─────────────────────────────────────
                _buildManualIntervalRow(theme, cs),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Target Clinic Weekday Selector ────────────────────────────
                _buildWeekdaySelector(theme, cs),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Nearest Clinic Weekdays Comparison (if weekday selected) ──
                if (_targetWeekday != null) ...[
                  _buildNearestWeekdaysComparison(theme, cs),
                  const SizedBox(height: AppTheme.spaceMd),
                ],

                // ── Visual Dual-Calendar Matrix ───────────────────────────────
                _buildCalendarMatrix(theme, cs),
                const SizedBox(height: AppTheme.spaceMd),

                // ── Confirmed Appointment Summary Card ────────────────────────
                _buildConfirmedAppointmentCard(theme, cs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Appointment Section Header ─────────────────────────────────────────────
  Widget _buildAppointmentSectionHeader(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withAlpha(40),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: cs.primary.withAlpha(60)),
      ),
      child: Row(
        children: [
          Icon(Icons.event_available, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Text(
            'Clinical Appointment & Clinic Day Scheduler',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Manual Interval Input Row ──────────────────────────────────────────────
  Widget _buildManualIntervalRow(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha(40),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Custom Follow-up Interval:',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                'Target: +$_intervalDays Days',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cs.primary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Row(
            children: [
              // Minus button
              IconButton.filledTonal(
                icon: const Icon(Icons.remove, size: 18),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                onPressed: () {
                  final cur = int.tryParse(_manualIntervalController.text) ?? 1;
                  if (cur > 1) {
                    _updateInterval(cur - 1);
                  }
                },
              ),
              const SizedBox(width: 8),
              // Number TextField
              SizedBox(
                width: 64,
                child: TextField(
                  controller: _manualIntervalController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (text) {
                    final val = int.tryParse(text);
                    if (val != null) {
                      _updateInterval(val);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Plus button
              IconButton.filledTonal(
                icon: const Icon(Icons.add, size: 18),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                onPressed: () {
                  final cur = int.tryParse(_manualIntervalController.text) ?? 0;
                  _updateInterval(cur + 1);
                },
              ),
              const SizedBox(width: 12),
              // Unit SegmentedButton
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Days', label: Text('Days', style: TextStyle(fontSize: 11))),
                    ButtonSegment(value: 'Weeks', label: Text('Wks', style: TextStyle(fontSize: 11))),
                    ButtonSegment(value: 'Months', label: Text('Mo', style: TextStyle(fontSize: 11))),
                  ],
                  selected: {_intervalUnit},
                  onSelectionChanged: (set) {
                    final cur = int.tryParse(_manualIntervalController.text) ?? 1;
                    _updateInterval(cur, unit: set.first);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Target Clinic Weekday Selector ─────────────────────────────────────────
  Widget _buildWeekdaySelector(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Target Clinic Weekday (ቀጠሮ የሚሰጥበት ቀን):',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            if (_targetWeekday != null)
              InkWell(
                onTap: () => setState(() {
                  _targetWeekday = null;
                  _customSelectedAppointment = null;
                }),
                child: Text(
                  'Clear (Any Day)',
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceSm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: const Text('Any Day (በቀኑ)'),
                  selected: _targetWeekday == null,
                  onSelected: (sel) {
                    if (sel) {
                      setState(() {
                        _targetWeekday = null;
                        _customSelectedAppointment = null;
                      });
                    }
                  },
                ),
              ),
              for (int w = 1; w <= 7; w++) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${_weekdaysShortAmharic[w - 1]} (${_weekdaysShortEnglish[w - 1]})'),
                    selected: _targetWeekday == w,
                    onSelected: (sel) {
                      setState(() {
                        _targetWeekday = sel ? w : null;
                        _customSelectedAppointment = null;
                      });
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Nearest Weekdays Comparison ────────────────────────────────────────────
  Widget _buildNearestWeekdaysComparison(ThemeData theme, ColorScheme cs) {
    final prev = _prevNearestWeekday!;
    final next = _nextNearestWeekday!;
    final isExactMatch = prev == next;

    if (isExactMatch) {
      final eth = EthiopianDate.fromGregorian(prev);
      return Container(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        decoration: BoxDecoration(
          color: Colors.green.withAlpha(25),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: Colors.green.withAlpha(120)),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Exact Match: The target date falls precisely on ${_weekdaysShortEnglish[_targetWeekday! - 1]} (${_formatEthDate(eth)})!',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    final prevEth = EthiopianDate.fromGregorian(prev);
    final nextEth = EthiopianDate.fromGregorian(next);

    final daysFromBasePrev = prev.difference(_baseDate).inDays;
    final daysFromBaseNext = next.difference(_baseDate).inDays;

    final daysDiffPrev = prev.difference(_exactTargetDate).inDays;
    final daysDiffNext = next.difference(_exactTargetDate).inDays;

    final isPrevSelected = _effectiveAppointmentDate.year == prev.year &&
        _effectiveAppointmentDate.month == prev.month &&
        _effectiveAppointmentDate.day == prev.day;

    final isNextSelected = _effectiveAppointmentDate.year == next.year &&
        _effectiveAppointmentDate.month == next.month &&
        _effectiveAppointmentDate.day == next.day;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Nearest Clinic Weekday Option:',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Earlier Clinic Day Option Card
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _customSelectedAppointment = prev),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: isPrevSelected
                        ? cs.primaryContainer.withAlpha(80)
                        : cs.surfaceContainerHighest.withAlpha(40),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: isPrevSelected ? cs.primary : Colors.amber.shade700.withAlpha(140),
                      width: isPrevSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha(40),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.amber.shade700, width: 0.8),
                            ),
                            child: const Text(
                              '◀ Earlier / ቀደምት',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.amber,
                              ),
                            ),
                          ),
                          if (isPrevSelected)
                            Icon(Icons.check_circle, size: 16, color: cs.primary),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_weekdaysShortAmharic[prev.weekday - 1]}, ${_formatEthDate(prevEth)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      Text(
                        '${_weekdaysShortEnglish[prev.weekday - 1]}, ${_monthsShortEnglish[prev.month - 1]} ${prev.day}',
                        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'In $daysFromBasePrev days ($daysDiffPrev d from target)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isPrevSelected ? cs.primary : cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Later Clinic Day Option Card
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _customSelectedAppointment = next),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: isNextSelected
                        ? cs.primaryContainer.withAlpha(80)
                        : cs.surfaceContainerHighest.withAlpha(40),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: isNextSelected ? cs.primary : Colors.teal.shade700.withAlpha(140),
                      width: isNextSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.teal.withAlpha(40),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.teal.shade700, width: 0.8),
                            ),
                            child: const Text(
                              'Later / ቀጣይ ▶',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.teal,
                              ),
                            ),
                          ),
                          if (isNextSelected)
                            Icon(Icons.check_circle, size: 16, color: cs.primary),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_weekdaysShortAmharic[next.weekday - 1]}, ${_formatEthDate(nextEth)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      Text(
                        '${_weekdaysShortEnglish[next.weekday - 1]}, ${_monthsShortEnglish[next.month - 1]} ${next.day}',
                        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'In $daysFromBaseNext days (+$daysDiffNext d from target)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isNextSelected ? cs.primary : cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Visual Dual-Calendar Matrix Table ──────────────────────────────────────
  Widget _buildCalendarMatrix(ThemeData theme, ColorScheme cs) {
    final weeks = _generateCalendarWeeks();
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);

    final prev = _prevNearestWeekday;
    final next = _nextNearestWeekday;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table Toolbar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_view_month, size: 18, color: cs.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Calendar Matrix (ቀን መቁጠሪያ ሰንጠረዥ)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 20),
                    tooltip: 'Previous week',
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    onPressed: () => setState(() => _calendarWeekOffset -= 1),
                  ),
                  InkWell(
                    onTap: () => setState(() => _calendarWeekOffset = 0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(
                        _calendarWeekOffset == 0 ? 'Target' : 'Reset',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 20),
                    tooltip: 'Next week',
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                    onPressed: () => setState(() => _calendarWeekOffset += 1),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 7 Column Headers
          Row(
            children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Text(
                          _weekdaysShortAmharic[i],
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
                        ),
                        Text(
                          _weekdaysShortEnglish[i],
                          style: TextStyle(fontSize: 9, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const Divider(height: 12),

          // 3 Week Rows
          for (final week in weeks) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  for (final day in week) ...[
                    Expanded(
                      child: _buildDayCell(
                        day: day,
                        today: todayMidnight,
                        prev: prev,
                        next: next,
                        cs: cs,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // Legend
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              _buildLegendPill(color: cs.primary, label: 'Selected / ቀጠሮ', filled: true),
              _buildLegendPill(color: Colors.amber.shade700, label: 'Earlier / ቀደምት'),
              _buildLegendPill(color: Colors.teal.shade700, label: 'Later / ቀጣይ'),
              _buildLegendPill(color: cs.secondary, label: 'Target / ዒላማ'),
              _buildLegendPill(color: Colors.blue.shade600, label: 'Today / ዛሬ'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required DateTime day,
    required DateTime today,
    required DateTime? prev,
    required DateTime? next,
    required ColorScheme cs,
  }) {
    final eth = EthiopianDate.fromGregorian(day);

    final isToday = day.year == today.year && day.month == today.month && day.day == today.day;
    final isSelected = day.year == _effectiveAppointmentDate.year &&
        day.month == _effectiveAppointmentDate.month &&
        day.day == _effectiveAppointmentDate.day;

    final isTarget = day.year == _exactTargetDate.year &&
        day.month == _exactTargetDate.month &&
        day.day == _exactTargetDate.day;

    final isPrev = prev != null &&
        day.year == prev.year &&
        day.month == prev.month &&
        day.day == prev.day &&
        !isSelected;

    final isNext = next != null &&
        day.year == next.year &&
        day.month == next.month &&
        day.day == next.day &&
        !isSelected;

    Color? bg;
    Border? border;

    if (isSelected) {
      bg = cs.primary;
    } else if (isPrev) {
      bg = Colors.amber.withAlpha(35);
      border = Border.all(color: Colors.amber.shade700, width: 1.2);
    } else if (isNext) {
      bg = Colors.teal.withAlpha(35);
      border = Border.all(color: Colors.teal.shade700, width: 1.2);
    } else if (isTarget) {
      bg = cs.secondaryContainer.withAlpha(40);
      border = Border.all(color: cs.secondary, width: 1.2);
    } else if (isToday) {
      border = Border.all(color: Colors.blue.shade600, width: 1.2);
    } else {
      border = Border.all(color: cs.outlineVariant.withAlpha(40), width: 0.8);
    }

    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: InkWell(
        onTap: () => setState(() => _customSelectedAppointment = day),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6),
            border: border,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top marker tag
              if (isSelected)
                const Text('✓ ቀጠሮ', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.white))
              else if (isPrev)
                const Text('ቀደም', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.amber))
              else if (isNext)
                const Text('ቀጣይ', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.teal))
              else if (isTarget)
                const Text('🎯 ዒላማ', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.deepOrange))
              else if (isToday)
                const Text('ዛሬ', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: Colors.blue))
              else
                const SizedBox(height: 10),

              // Ethiopian day number
              Text(
                eth.day == 1
                    ? '${_monthsShortAmharic[eth.month - 1]} 1'
                    : '${eth.day}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : cs.onSurface,
                ),
              ),

              // Gregorian day / month
              Text(
                '${day.day} ${_monthsShortEnglish[day.month - 1]}',
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white.withAlpha(220) : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendPill({required Color color, required String label, bool filled = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : null,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  // ── Confirmed Appointment Summary Card ─────────────────────────────────────
  Widget _buildConfirmedAppointmentCard(ThemeData theme, ColorScheme cs) {
    final apptDate = _effectiveAppointmentDate;
    final apptEth = EthiopianDate.fromGregorian(apptDate);
    final daysRemaining = apptDate.difference(_baseDate).inDays;

    final weeksPart = daysRemaining ~/ 7;
    final daysPart = daysRemaining % 7;
    String intervalStr;
    if (weeksPart > 0 && daysPart > 0) {
      intervalStr = 'In $daysRemaining days ($weeksPart wk $daysPart d)';
    } else if (weeksPart > 0) {
      intervalStr = 'In $daysRemaining days ($weeksPart wks)';
    } else {
      intervalStr = 'In $daysRemaining days';
    }

    final ethFormatted = _formatEthDateFull(apptEth, apptDate);
    final gregFormatted = _formatGregDate(apptDate);

    return Card(
      elevation: 0,
      color: cs.primaryContainer.withAlpha(35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(color: cs.primary.withAlpha(120), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_available, size: 18, color: cs.primary),
                    const SizedBox(width: 6),
                    Text(
                      'CONFIRMED CLINICAL APPOINTMENT',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    intervalStr,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),

            // Ethiopian Date
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🇪🇹  ', style: TextStyle(fontSize: 16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ethFormatted,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'የኢትዮጵያ ዘመን አቆጣጠር (ዓ.ም.)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: AppTheme.spaceMd),

            // Gregorian Date
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🌐  ', style: TextStyle(fontSize: 16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gregFormatted,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        'Gregorian Appointment Date (G.C.)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),

            // Copy Action Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy Appointment Note'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                ),
                onPressed: () {
                  final textToCopy =
                      'ቀጣይ ቀጠሮ: $ethFormatted ($gregFormatted) - ከ $daysRemaining ቀናት በኋላ';
                  Clipboard.setData(ClipboardData(text: textToCopy));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Copied: $textToCopy'),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Ethiopian Date Input Pickers ──────────────────────────────────────────
  Widget _buildEthiopianInputSection(ThemeData theme, ColorScheme cs) {
    final currentYear = _selectedEthDate.year;
    final currentMonth = _selectedEthDate.month;
    final currentDay = _selectedEthDate.day;

    final isPagume = currentMonth == 13;
    final isLeapYear = (currentYear % 4) == 3;
    final maxDaysInMonth = isPagume ? (isLeapYear ? 6 : 5) : 30;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha(40),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Ethiopian Date:',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Row(
            children: [
              // Month Dropdown
              Expanded(
                flex: 4,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Month',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: currentMonth,
                      isExpanded: true,
                      isDense: true,
                      items: List.generate(13, (i) {
                        final m = i + 1;
                        final name = EthiopianDate.monthsAmharic[i];
                        return DropdownMenuItem(
                          value: m,
                          child: Text('$name ($m)',
                              style: const TextStyle(fontSize: 13)),
                        );
                      }),
                      onChanged: (val) {
                        if (val != null) {
                          final newDay = currentDay > (val == 13 ? 5 : 30)
                              ? (val == 13 ? 5 : 30)
                              : currentDay;
                          _onEthDateChanged(currentYear, val, newDay);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              // Day Dropdown
              Expanded(
                flex: 3,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Day',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: currentDay > maxDaysInMonth
                          ? maxDaysInMonth
                          : currentDay,
                      isExpanded: true,
                      isDense: true,
                      items: List.generate(maxDaysInMonth, (i) {
                        final d = i + 1;
                        return DropdownMenuItem(
                          value: d,
                          child:
                              Text('$d', style: const TextStyle(fontSize: 13)),
                        );
                      }),
                      onChanged: (val) {
                        if (val != null) {
                          _onEthDateChanged(currentYear, currentMonth, val);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              // Year Dropdown
              Expanded(
                flex: 3,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: currentYear,
                      isExpanded: true,
                      isDense: true,
                      items: List.generate(15, (i) {
                        final y = 2010 + i;
                        return DropdownMenuItem(
                          value: y,
                          child:
                              Text('$y', style: const TextStyle(fontSize: 13)),
                        );
                      }),
                      onChanged: (val) {
                        if (val != null) {
                          _onEthDateChanged(val, currentMonth, currentDay);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Gregorian Date Input Section ──────────────────────────────────────────
  Widget _buildGregorianInputSection(ThemeData theme, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMd),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha(40),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: cs.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Gregorian Date:',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedGregDate,
                firstDate: DateTime(2015),
                lastDate: DateTime(2035),
                builder: (dateContext, child) {
                  final dateTheme = Theme.of(dateContext);
                  return Theme(
                    data: dateTheme.copyWith(
                      dialogTheme: dateTheme.dialogTheme.copyWith(
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        elevation: 0,
                      ),
                    ),
                    child: HibirGlassSurface(
                      padding: EdgeInsets.zero,
                      margin: const EdgeInsets.all(8),
                      radius: 28,
                      clipBehavior: Clip.antiAlias,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  );
                },
              );
              if (picked != null) {
                _onGregDateChanged(picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outlineVariant),
                borderRadius: BorderRadius.circular(8),
                color: cs.surface,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event, size: 20, color: cs.primary),
                      const SizedBox(width: 10),
                      Text(
                        _formatGregDate(_selectedGregDate),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.add, size: 14),
      label: Text(label),
      tooltip: tooltip,
      onPressed: onTap,
    );
  }
}
