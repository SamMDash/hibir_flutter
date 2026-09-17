import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/ethiopian_date.dart';
import '../constants/theme.dart';

/// Modal bottom sheet for bi-directional Ethiopian ↔ Gregorian date conversion
/// and clinical appointment scheduling (e.g. +7d, +14d, +4w ANC, +6w EPI, +6mo).
class CalendarConverterSheet extends StatefulWidget {
  const CalendarConverterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CalendarConverterSheet(),
    );
  }

  @override
  State<CalendarConverterSheet> createState() => _CalendarConverterSheetState();
}

class _CalendarConverterSheetState extends State<CalendarConverterSheet> {
  // Mode: true = Ethiopian to Gregorian, false = Gregorian to Ethiopian
  bool _isEthiopianToGregorian = true;

  late EthiopianDate _selectedEthDate;
  late DateTime _selectedGregDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedGregDate = DateTime(now.year, now.month, now.day);
    _selectedEthDate = EthiopianDate.fromGregorian(_selectedGregDate);
  }

  void _onEthDateChanged(int year, int month, int day) {
    setState(() {
      _selectedEthDate = EthiopianDate(year: year, month: month, day: day);
      _selectedGregDate = _selectedEthDate.toGregorian();
    });
  }

  void _onGregDateChanged(DateTime date) {
    setState(() {
      _selectedGregDate = DateTime(date.year, date.month, date.day);
      _selectedEthDate = EthiopianDate.fromGregorian(_selectedGregDate);
    });
  }

  void _applyOffset(int days) {
    final updatedGreg = _selectedGregDate.add(Duration(days: days));
    _onGregDateChanged(updatedGreg);
  }

  String _formatEthDate(EthiopianDate eth) {
    final monthName = EthiopianDate.monthsAmharic[eth.month - 1];
    return '$monthName ${eth.day}, ${eth.year} ዓ.ም.';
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
    // WeekdaysAmharic: 0=እሑድ (Sunday), 1=ሰኞ (Monday), ..., 6=ቅዳሜ (Saturday)
    final index = greg.weekday % 7; // DateTime: 1=Mon..7=Sun -> 7%7=0=Sun
    return EthiopianDate.weekdaysAmharic[index];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final ethStr = _formatEthDate(_selectedEthDate);
    final gregStr = _formatGregDate(_selectedGregDate);
    final amharicDay = _getAmharicWeekday(_selectedGregDate);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Drag handle ────────────────────────────────────────────────
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Header & Mode Switch ───────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_month, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Dual-Calendar Suite',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Segmented toggle
            Center(
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('🇪🇹 Ethiopian → 🌐 Greg'),
                    icon: Icon(Icons.swap_horiz),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('🌐 Greg → 🇪🇹 Ethiopian'),
                    icon: Icon(Icons.swap_horiz),
                  ),
                ],
                selected: {_isEthiopianToGregorian},
                onSelectionChanged: (set) {
                  setState(() => _isEthiopianToGregorian = set.first);
                },
              ),
            ),
            const SizedBox(height: 16),

            // ── Input Controls ─────────────────────────────────────────────
            if (_isEthiopianToGregorian)
              _buildEthiopianInputSection(theme, cs)
            else
              _buildGregorianInputSection(theme, cs),

            const SizedBox(height: 16),

            // ── Result Display Card ────────────────────────────────────────
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppTheme.primaryColor.withAlpha(80)),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor.withAlpha(20),
                      cs.surface,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CONVERTED CLINICAL DATE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            final textToCopy =
                                '$amharicDay $ethStr ($gregStr)';
                            Clipboard.setData(ClipboardData(text: textToCopy));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Copied date to clipboard!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Icon(Icons.copy,
                                  size: 14, color: AppTheme.primaryColor),
                              const SizedBox(width: 4),
                              Text(
                                'Copy',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Nyala',
                                ),
                              ),
                              Text(
                                'Ethiopian Calendar (ዓ.ም.)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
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
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Gregorian Calendar (G.C.)',
                                style: TextStyle(
                                  fontSize: 11,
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
            const SizedBox(height: 16),

            // ── Clinical Follow-Up Presets ─────────────────────────────────
            Text(
              'Clinical Follow-Up Presets (Calculate Future Date):',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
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
                    _onGregDateChanged(DateTime(now.year, now.month, now.day));
                  },
                ),
              ],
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha(60),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Ethiopian Date:',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Month Dropdown
              Expanded(
                flex: 4,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Month',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
              const SizedBox(width: 8),
              // Day Dropdown
              Expanded(
                flex: 3,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Day',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
              const SizedBox(width: 8),
              // Year Dropdown
              Expanded(
                flex: 3,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: currentYear,
                      isExpanded: true,
                      isDense: true,
                      items: List.generate(15, (i) {
                        final y = 2010 + i; // 2010 to 2024 E.C.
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withAlpha(60),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Gregorian Date:',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedGregDate,
                firstDate: DateTime(2015),
                lastDate: DateTime(2035),
              );
              if (picked != null) {
                _onGregDateChanged(picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(8),
                color: cs.surface,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.event, size: 20),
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
