import 'package:flutter/material.dart';
import '../models/ethiopian_date.dart';
import '../constants/theme.dart';
import 'hibir_glass_components.dart';

/// Compact Ethiopian date selector using three ordinary dropdowns instead of
/// a narrow, continuously scrolling wheel.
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
  EthiopianDate? _selectedDate;
  bool _hasSelectedDate = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: _showDateDialog,
          icon: const Icon(Icons.calendar_month_rounded),
          label: Text(widget.buttonText),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
          ),
        ),
        if (widget.showSelectedDate && _hasSelectedDate && _selectedDate != null) ...[
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            _selectedDate.toString(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }

  Future<void> _showDateDialog() async {
    final now = EthiopianDate.now();
    final initial = _selectedDate ?? now;
    final result = await showDialog<EthiopianDate>(
      context: context,
      builder: (dialogContext) => _EthiopianDateDialog(initialDate: initial),
    );
    if (!mounted || result == null) return;
    setState(() {
      _selectedDate = result;
      _hasSelectedDate = true;
    });
    widget.onDateSelected(result);
  }
}

class _EthiopianDateDialog extends StatefulWidget {
  final EthiopianDate initialDate;

  const _EthiopianDateDialog({required this.initialDate});

  @override
  State<_EthiopianDateDialog> createState() => _EthiopianDateDialogState();
}

class _EthiopianDateDialogState extends State<_EthiopianDateDialog> {
  late int _day;
  late int _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    _day = widget.initialDate.day;
    _month = widget.initialDate.month;
    _year = widget.initialDate.year;
  }

  int get _daysInMonth =>
      EthiopianDate(year: _year, month: _month, day: 1).daysInMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentYear = EthiopianDate.now().year;
    final years = List<int>.generate(201, (index) => currentYear - 100 + index);
    final days = List<int>.generate(_daysInMonth, (index) => index + 1);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: HibirGlassSurface(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        radius: AppTheme.radiusXl,
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select Ethiopian date',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: AppTheme.spaceXs),
              Text('Choose the day, month and year.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  )),
              const SizedBox(height: AppTheme.spaceLg),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _dropdown<int>(
                      label: 'Day',
                      value: _day,
                      items: days,
                      itemLabel: (value) => '$value',
                      onChanged: (value) => setState(() => _day = value!),
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    flex: 3,
                    child: _dropdown<int>(
                      label: 'Month',
                      value: _month,
                      items: List<int>.generate(13, (index) => index + 1),
                      itemLabel: (value) => EthiopianDate.monthsAmharic[value - 1],
                      onChanged: (value) {
                        setState(() {
                          _month = value!;
                          if (_day > _daysInMonth) _day = _daysInMonth;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    flex: 2,
                    child: _dropdown<int>(
                      label: 'Year',
                      value: _year.clamp(years.first, years.last).toInt(),
                      items: years,
                      itemLabel: (value) => '$value',
                      onChanged: (value) => setState(() => _year = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spaceMd),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(100),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Text(
                  EthiopianDate(year: _year, month: _month, day: _day).toString(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      EthiopianDate(year: _year, month: _month, day: _day),
                    ),
                    child: const Text('Use date'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      ),
      items: items
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }
}
