class EthiopianDate {
  final int year;
  final int month;
  final int day;

  EthiopianDate({
    required this.year,
    required this.month,
    required this.day,
  });

  // Ethiopian months in Amharic
  static const List<String> monthsAmharic = [
    'መስከረም',
    'ጥቅምት',
    'ሕዳር',
    'ታሕሳስ',
    'ጥር',
    'የካቲት',
    'መጋቢት',
    'ሚያዝያ',
    'ግንቦት',
    'ሰኔ',
    'ሐምሌ',
    'ነሐሴ',
    'ጳጉሜን',
  ];

  // Ethiopian weekdays in Amharic
  static const List<String> weekdaysAmharic = [
    'እሑድ',
    'ሰኞ',
    'ማክሰኞ',
    'ረቡዕ',
    'ሐሙስ',
    'ዓርብ',
    'ቅዳሜ',
  ];

  // Create current Ethiopian date
  factory EthiopianDate.now() {
    final gregorianNow = DateTime.now();
    return EthiopianDate.fromGregorian(gregorianNow);
  }

  // Convert from Gregorian to Ethiopian
  factory EthiopianDate.fromGregorian(DateTime gregorian) {
    // Simplified conversion (this is a basic implementation)
    // For production, you'd want a more accurate conversion algorithm
    int ethYear = gregorian.year - 7;
    int ethMonth = gregorian.month;
    int ethDay = gregorian.day;

    // Basic adjustment for Ethiopian calendar differences
    if (gregorian.month >= 9) {
      ethYear += 1;
      ethMonth = gregorian.month - 8;
    } else {
      ethMonth = gregorian.month + 4;
    }

    // Ensure valid Ethiopian date ranges
    if (ethMonth > 13) {
      ethMonth = 13;
      ethDay = ethDay > 5 ? 5 : ethDay;
    }

    return EthiopianDate(year: ethYear, month: ethMonth, day: ethDay);
  }

  // Convert to Gregorian
  DateTime toGregorian() {
    // Simplified conversion back to Gregorian
    int gregYear = year + 7;
    int gregMonth = month;
    int gregDay = day;

    if (month <= 4) {
      gregMonth = month + 8;
      gregYear -= 1;
    } else {
      gregMonth = month - 4;
    }

    return DateTime(gregYear, gregMonth, gregDay);
  }

  // Get month name in Amharic
  String get monthAmharic => monthsAmharic[month - 1];

  // Get day name in Amharic (simplified)
  String get dayAmharic => '$day';

  // Calculate fixed day number (for calculations)
  int get fixed {
    // Simplified fixed day calculation
    return year * 365 + month * 30 + day;
  }

  // Create from fixed day
  factory EthiopianDate.fromFixed(int fixed) {
    int year = (fixed / 365).floor();
    int remaining = fixed % 365;
    int month = (remaining / 30).floor() + 1;
    int day = (remaining % 30) + 1;

    if (month > 13) {
      year += 1;
      month = 1;
    }

    if (month == 13 && day > 5) {
      day = 5;
    }

    return EthiopianDate(year: year, month: month, day: day);
  }

  // Add days
  EthiopianDate addDays(int days) {
    return EthiopianDate.fromFixed(fixed + days);
  }

  // Check if leap year
  bool get isLeap {
    return (year % 4) == 3;
  }

  // Get days in current month
  int get daysInMonth {
    if (month <= 12) return 30;
    return isLeap ? 6 : 5;
  }

  // Get weekday (0 = Sunday)
  int get weekday {
    // Simplified weekday calculation
    return (fixed + 1) % 7;
  }

  @override
  String toString() {
    return '$monthAmharic $dayAmharic, $year ዓ.ም';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EthiopianDate &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => year.hashCode ^ month.hashCode ^ day.hashCode;
}
