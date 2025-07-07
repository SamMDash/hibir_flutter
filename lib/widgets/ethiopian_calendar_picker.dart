import 'package:flutter/material.dart';
import '../models/ethiopian_date.dart';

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
  State<EthiopianCalendarPicker> createState() => _EthiopianCalendarPickerState();
}

class _EthiopianCalendarPickerState extends State<EthiopianCalendarPicker> {
  late EthiopianDate selectedDate;
  late EthiopianDate displayDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? EthiopianDate.now();
    displayDate = EthiopianDate(
      year: selectedDate.year,
      month: selectedDate.month,
      day: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => _showCalendarDialog(),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          child: Text(
            widget.buttonText,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (widget.showSelectedDate) ...[
          const SizedBox(height: 10),
          Text(
            selectedDate.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Nyala',
            ),
          ),
        ],
      ],
    );
  }

  void _showCalendarDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildWeekdaysHeader(),
              const SizedBox(height: 8),
              _buildCalendarGrid(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('ዝጋ'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      widget.onDateSelected(selectedDate);
                      Navigator.of(context).pop();
                    },
                    child: const Text('ምረጥ'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: _previousMonth,
          icon: const Icon(Icons.chevron_left),
        ),
        GestureDetector(
          onTap: _showMonthYearPicker,
          child: Text(
            '${displayDate.monthAmharic} ${displayDate.year}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Nyala',
            ),
          ),
        ),
        IconButton(
          onPressed: _nextMonth,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildWeekdaysHeader() {
    return Row(
      children: EthiopianDate.weekdaysAmharic
          .map((weekday) => Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      fontFamily: 'Nyala',
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = EthiopianDate(
      year: displayDate.year,
      month: displayDate.month,
      day: 1,
    );
    
    final firstWeekday = firstDayOfMonth.weekday;
    final daysInMonth = firstDayOfMonth.daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: 42, // 6 weeks * 7 days
      itemBuilder: (context, index) {
        final dayIndex = index - firstWeekday;
        
        if (dayIndex < 0 || dayIndex >= daysInMonth) {
          return Container(); // Empty cell
        }
        
        final day = dayIndex + 1;
        final date = EthiopianDate(
          year: displayDate.year,
          month: displayDate.month,
          day: day,
        );
        
        final isSelected = date == selectedDate;
        final isToday = date == EthiopianDate.now();

        return GestureDetector(
          onTap: () => setState(() => selectedDate = date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : isToday
                      ? Theme.of(context).primaryColor.withAlpha(76)
                      : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontWeight: isSelected || isToday ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _previousMonth() {
    setState(() {
      if (displayDate.month == 1) {
        displayDate = EthiopianDate(
          year: displayDate.year - 1,
          month: 13,
          day: 1,
        );
      } else {
        displayDate = EthiopianDate(
          year: displayDate.year,
          month: displayDate.month - 1,
          day: 1,
        );
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (displayDate.month == 13) {
        displayDate = EthiopianDate(
          year: displayDate.year + 1,
          month: 1,
          day: 1,
        );
      } else {
        displayDate = EthiopianDate(
          year: displayDate.year,
          month: displayDate.month + 1,
          day: 1,
        );
      }
    });
  }

  void _showMonthYearPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ወር እና ዓመት ምረጥ'),
        content: SizedBox(
          width: 300,
          height: 300,
          child: Column(
            children: [
              // Month picker
              Expanded(
                child: ListView.builder(
                  itemCount: EthiopianDate.monthsAmharic.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        EthiopianDate.monthsAmharic[index],
                        style: const TextStyle(fontFamily: 'Nyala'),
                      ),
                      onTap: () {
                        setState(() {
                          displayDate = EthiopianDate(
                            year: displayDate.year,
                            month: index + 1,
                            day: 1,
                          );
                        });
                        Navigator.of(context).pop();
                      },
                      selected: displayDate.month == index + 1,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
