import 'package:flutter/material.dart';
import '../models/ethiopian_date.dart';
import '../constants/theme.dart';
import 'hibir_glass_components.dart';

class EthiopianCalendarPicker extends StatefulWidget {
  final EthiopianDate? initialDate;
  final Function(EthiopianDate) onDateSelected;
  final String buttonText;
  final bool showSelectedDate;

  const EthiopianCalendarPicker({
    super.key,
    this.initialDate,
    required this.onDateSelected,
    required this.buttonText,
    this.showSelectedDate = true,
  });

  @override
  State<EthiopianCalendarPicker> createState() =>
      _EthiopianCalendarPickerState();
}

class _EthiopianCalendarPickerState extends State<EthiopianCalendarPicker> {
  EthiopianDate? selectedDate; // Changed to nullable
  late EthiopianDate displayDate;
  late EthiopianDate today;
  int minYear = 2000;
  int maxYear = 2100;
  bool userHasSelected = false; // Track if user has actually selected

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate; // Don't default to current date
    displayDate = EthiopianDate(
      year: (widget.initialDate ?? EthiopianDate.now()).year,
      month: (widget.initialDate ?? EthiopianDate.now()).month,
      day: 1,
    );
    today = EthiopianDate.now();
    // Only mark as selected if initialDate was explicitly provided and it's not just today's date
    // We'll be more conservative - never show initially, only after user selection
    userHasSelected = false;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        HibirGlassActionButton(
          label: widget.buttonText,
          tooltip: widget.buttonText,
          onPressed: _showCalendarDialog,
          width: 216,
          height: 52,
          icon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.calendar_month_outlined),
              const SizedBox(width: AppTheme.spaceSm),
              Flexible(
                child: Text(
                  widget.buttonText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamilyFallback: AppTheme.fontFallback,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Only show date if showSelectedDate is true AND user has actually selected a date
        if (widget.showSelectedDate &&
            userHasSelected &&
            selectedDate != null) ...[
          const SizedBox(height: 10),
          Text(
            selectedDate!.toString(),
            style: TextStyle(
              fontSize: 16,
              fontFamilyFallback: AppTheme.fontFallback,
              color: cs.onSurface,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ],
    );
  }

  void _showCalendarDialog() {
    final currentDate = selectedDate ?? EthiopianDate.now();
    showDialog(
      context: context,
      builder: (context) => _SamsungStyleDatePicker(
        initialDay: currentDate.day,
        initialMonth: currentDate.month,
        initialYear: currentDate.year,
        onDateSelected: (day, month, year) {
          setState(() {
            selectedDate = EthiopianDate(year: year, month: month, day: day);
            userHasSelected = true; // Mark that user has made a selection
          });
          widget.onDateSelected(selectedDate!);
        },
      ),
    );
  }
}

class _SamsungStyleDatePicker extends StatefulWidget {
  final int initialDay;
  final int initialMonth;
  final int initialYear;
  final Function(int day, int month, int year) onDateSelected;

  const _SamsungStyleDatePicker({
    required this.initialDay,
    required this.initialMonth,
    required this.initialYear,
    required this.onDateSelected,
  });

  @override
  State<_SamsungStyleDatePicker> createState() =>
      _SamsungStyleDatePickerState();
}

class _SamsungStyleDatePickerState extends State<_SamsungStyleDatePicker> {
  late FixedExtentScrollController dayController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  late int selectedDay;
  late int selectedMonth;
  late int selectedYear;
  late int minYear;
  late int maxYear;
  late EthiopianDate today;

  @override
  void initState() {
    super.initState();
    today = EthiopianDate.now();
    // For pregnancy dating, only show current year and previous year
    minYear = today.year - 1;
    maxYear = today.year;

    selectedDay = widget.initialDay;
    selectedMonth = widget.initialMonth;
    selectedYear = widget.initialYear.clamp(minYear, maxYear);

    // Prevent defaulting to a future date - clamp to today if needed
    final initialCandidate = EthiopianDate(
      year: selectedYear,
      month: selectedMonth,
      day: selectedDay,
    );
    if (initialCandidate.toGregorian().isAfter(today.toGregorian())) {
      selectedYear = today.year;
      selectedMonth = today.month;
      selectedDay = today.day;
    }

    // For infinite scroll on day and month, start from middle of large array
    final dayStartIndex =
        (selectedDay - 1) +
        (EthiopianDate(
              year: selectedYear,
              month: selectedMonth,
              day: 1,
            ).daysInMonth *
            500);
    final monthStartIndex = (selectedMonth - 1) + (13 * 500);

    dayController = FixedExtentScrollController(initialItem: dayStartIndex);
    monthController = FixedExtentScrollController(initialItem: monthStartIndex);
    yearController = FixedExtentScrollController(
      initialItem: (selectedYear - minYear).clamp(0, maxYear - minYear),
    );
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();
    super.dispose();
  }

  int get maxDaysInSelectedMonth {
    final tempDate = EthiopianDate(
      year: selectedYear,
      month: selectedMonth,
      day: 1,
    );
    return tempDate.daysInMonth;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: HibirGlassSurface(
        padding: const EdgeInsets.all(AppTheme.spaceXl),
        radius: AppTheme.radiusXl,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 400,
          width: 280,
          child: Column(
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Day picker
                  SizedBox(
                    width: 80,
                    child: _buildScrollPicker(
                      controller: dayController,
                      itemCount: maxDaysInSelectedMonth,
                      itemBuilder: (index) => '${index + 1}',
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedDay = index + 1;
                          // Prevent selecting future dates
                          final tentative = EthiopianDate(
                            year: selectedYear,
                            month: selectedMonth,
                            day: selectedDay,
                          );
                          if (tentative.toGregorian().isAfter(
                            today.toGregorian(),
                          )) {
                            selectedDay = today.day;
                            selectedMonth = today.month;
                            selectedYear = today.year;
                          }
                        });
                      },
                      label: 'ቀን',
                    ),
                  ),
                  // Month picker
                  SizedBox(
                    width: 80,
                    child: _buildScrollPicker(
                      controller: monthController,
                      itemCount: 13,
                      itemBuilder: (index) =>
                          EthiopianDate.monthsAmharic[index],
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedMonth = index + 1;
                          // Adjust day if it exceeds the new month's days
                          final maxDays = EthiopianDate(
                            year: selectedYear,
                            month: selectedMonth,
                            day: 1,
                          ).daysInMonth;
                          if (selectedDay > maxDays) {
                            selectedDay = maxDays;
                            // Use smoother animation for day adjustment with infinite scroll
                            final newDayIndex =
                                (selectedDay - 1) + (maxDays * 500);
                            dayController.animateToItem(
                              newDayIndex,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOutCubic,
                            );
                          }
                          // Prevent selecting future dates
                          final tentative = EthiopianDate(
                            year: selectedYear,
                            month: selectedMonth,
                            day: selectedDay,
                          );
                          if (tentative.toGregorian().isAfter(
                            today.toGregorian(),
                          )) {
                            selectedDay = today.day;
                            selectedMonth = today.month;
                            selectedYear = today.year;
                          }
                        });
                      },
                      label: 'ወር',
                    ),
                  ),
                  // Year picker
                  SizedBox(
                    width: 80,
                    child: _buildScrollPicker(
                      controller: yearController,
                      itemCount: maxYear - minYear + 1,
                      itemBuilder: (index) => '${minYear + index}',
                      onSelectedItemChanged: (index) {
                        setState(() {
                          selectedYear = minYear + index;
                          // Clamp selected date to today if user scrolls into future
                          final tentative = EthiopianDate(
                            year: selectedYear,
                            month: selectedMonth,
                            day: selectedDay,
                          );
                          if (tentative.toGregorian().isAfter(
                            today.toGregorian(),
                          )) {
                            selectedYear = today.year;
                            selectedMonth = today.month;
                            selectedDay = today.day;
                          }
                          // Adjust day if needed for leap year calculations
                          final maxDays = EthiopianDate(
                            year: selectedYear,
                            month: selectedMonth,
                            day: 1,
                          ).daysInMonth;
                          if (selectedDay > maxDays) {
                            selectedDay = maxDays;
                            final newDayIndex =
                                (selectedDay - 1) + (maxDays * 500);
                            dayController.animateToItem(
                              newDayIndex,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOutCubic,
                            );
                          }
                        });
                      },
                      label: 'ዓመት',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'ዝጋ',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    var chosen = EthiopianDate(
                      year: selectedYear,
                      month: selectedMonth,
                      day: selectedDay,
                    );
                    if (chosen.toGregorian().isAfter(today.toGregorian())) {
                      chosen = today;
                    }
                    widget.onDateSelected(
                      chosen.day,
                      chosen.month,
                      chosen.year,
                    );
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    elevation: 2,
                    shadowColor: cs.primary.withValues(alpha: 0.3),
                  ),
                  child: const Text(
                    'ምረጥ',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamilyFallback: AppTheme.fontFallback,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollPicker({
    required FixedExtentScrollController controller,
    required int itemCount,
    required String Function(int) itemBuilder,
    required ValueChanged<int> onSelectedItemChanged,
    required String label,
  }) {
    final cs = Theme.of(context).colorScheme;

    // For infinite scroll, we'll use a large number of items and handle wrapping
    final bool isInfinite =
        label == 'ቀን' || label == 'ወር'; // Make day and month infinite
    final int totalItems = isInfinite
        ? itemCount * 1000
        : itemCount; // Large multiplier for infinite effect

    return Stack(
      children: [
        // Scroll wheel with proper snapping physics
        ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: 50,
          perspective: 0.005,
          diameterRatio: 1.2,
          physics:
              const FixedExtentScrollPhysics(), // This provides proper snapping
          onSelectedItemChanged: (index) {
            if (isInfinite) {
              // Calculate the actual index by wrapping around
              final actualIndex = index % itemCount;
              onSelectedItemChanged(actualIndex);
            } else {
              onSelectedItemChanged(index);
            }
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: totalItems,
            builder: (context, index) {
              final actualIndex = isInfinite ? index % itemCount : index;

              return AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  double distance = 0;
                  if (controller.hasClients) {
                    final centerIndex = controller.selectedItem;
                    distance = (index - centerIndex).abs().toDouble();
                  }

                  // Calculate opacity and scale based on distance from center
                  double opacity = 1.0;
                  double scale = 1.0;
                  if (distance >= 1) {
                    opacity = 0.4; // Less transparent for better visibility
                    scale = 0.85; // Slightly smaller for non-selected items
                  } else if (distance > 0) {
                    opacity = 1.0 - (distance * 0.6); // Gradual fade
                    scale = 1.0 - (distance * 0.15); // Gradual scale
                  }

                  return Transform.scale(
                    scale: scale,
                    child: Opacity(
                      opacity: opacity,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: distance == 0
                                ? 20
                                : 18, // Larger text for selected item
                            fontFamilyFallback: AppTheme.fontFallback,
                            fontWeight: distance == 0
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                          child: Text(itemBuilder(actualIndex)),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        // Top divider (above selected item)
        Center(
          child: Transform.translate(
            offset: const Offset(0, -25),
            child: Container(height: 1, color: cs.outlineVariant),
          ),
        ),
        // Bottom divider (below selected item)
        Center(
          child: Transform.translate(
            offset: const Offset(0, 25),
            child: Container(height: 1, color: cs.outlineVariant),
          ),
        ),
      ],
    );
  }
}
