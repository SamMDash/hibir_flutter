import 'package:flutter/material.dart';
import '../models/ethiopian_date.dart';
import 'ethiopian_calendar_picker.dart';

/// Date input for the obstetric calculator. Both calendar modes return the
/// same EthiopianDate domain value, so clinical day arithmetic is identical.
class ObstetricCalendarDatePicker extends StatelessWidget {
  final bool useGregorian;
  final EthiopianDate? initialDate;
  final ValueChanged<EthiopianDate> onDateSelected;
  final String buttonText;

  const ObstetricCalendarDatePicker({
    super.key,
    required this.useGregorian,
    required this.onDateSelected,
    required this.buttonText,
    this.initialDate,
  });

  @override
  Widget build(BuildContext context) {
    if (!useGregorian) {
      return EthiopianCalendarPicker(
        buttonText: buttonText,
        initialDate: initialDate,
        showSelectedDate: false,
        onDateSelected: onDateSelected,
      );
    }

    return OutlinedButton.icon(
      onPressed: () async {
        final today = DateTime.now();
        final initial = initialDate?.toGregorian() ?? today;
        final selected = await showDatePicker(
          context: context,
          initialDate: DateTime(initial.year, initial.month, initial.day),
          firstDate: DateTime(1900),
          lastDate: DateTime(2200, 12, 31),
          helpText: buttonText,
        );
        if (selected != null) {
          onDateSelected(EthiopianDate.fromGregorian(selected));
        }
      },
      icon: const Icon(Icons.calendar_month_rounded),
      label: Text(buttonText),
    );
  }
}
