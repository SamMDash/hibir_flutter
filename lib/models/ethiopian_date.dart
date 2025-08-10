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
    // More accurate Ethiopian calendar conversion
    final jd = _gregorianToJulianDay(gregorian);
    return _julianDayToEthiopian(jd);
  }

  // Helper method to convert Gregorian to Julian Day Number
  static int _gregorianToJulianDay(DateTime gregorian) {
    int year = gregorian.year;
    int month = gregorian.month;
    int day = gregorian.day;
    
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    
    int a = (year / 100).floor();
    int b = 2 - a + (a / 4).floor();
    
    return (365.25 * (year + 4716)).floor() + 
           (30.6001 * (month + 1)).floor() + 
           day + b - 1524;
  }

  // Helper method to convert Julian Day Number to Ethiopian
  static EthiopianDate _julianDayToEthiopian(int jd) {
    // Ethiopian calendar epoch: September 11, 8 AD Julian = August 29, 8 AD Gregorian
    // This corresponds to Meskerem 1, 1 Ethiopian
    const int ethiopianEpoch = 1724221; // Corrected epoch
    
    int daysSinceEpoch = jd - ethiopianEpoch;
    
    // Each Ethiopian year has 365 days, plus 1 every 4 years
    // Calculate the cycle (4-year period)
    int cycle = (daysSinceEpoch / 1461).floor(); // 1461 = 365*4 + 1
    int dayInCycle = daysSinceEpoch % 1461;
    
    // Calculate year within the cycle
    int yearInCycle;
    int dayInYear;
    
    if (dayInCycle < 365) {
      yearInCycle = 0;
      dayInYear = dayInCycle;
    } else if (dayInCycle < 730) {
      yearInCycle = 1;
      dayInYear = dayInCycle - 365;
    } else if (dayInCycle < 1095) {
      yearInCycle = 2;
      dayInYear = dayInCycle - 730;
    } else {
      yearInCycle = 3;
      dayInYear = dayInCycle - 1095;
    }
    
    int year = (cycle * 4) + yearInCycle + 1;
    
    // Calculate month and day
    int month = (dayInYear / 30).floor() + 1;
    int day = (dayInYear % 30) + 1;
    
    // Handle the 13th month (Pagume)
    if (month > 13) {
      year += 1;
      month = 1;
      day = day - 30;
    } else if (month == 13) {
      // Pagume has 5 days normally, 6 in leap years
      bool isLeapYear = (year % 4) == 3;
      int maxDaysInPagume = isLeapYear ? 6 : 5;
      
      if (day > maxDaysInPagume) {
        year += 1;
        month = 1;
        day = day - maxDaysInPagume;
      }
    }
    
    return EthiopianDate(year: year, month: month, day: day);
  }

  // Convert to Gregorian
  DateTime toGregorian() {
    // Convert Ethiopian date to Julian Day Number first
    int jd = _ethiopianToJulianDay();
    return _julianDayToGregorian(jd);
  }

  // Helper method to convert Ethiopian to Julian Day Number
  int _ethiopianToJulianDay() {
    // Ethiopian calendar epoch
    const int ethiopianEpoch = 1724221; // Corrected epoch
    
    // Calculate days since Ethiopian epoch
    int daysSinceEpoch = 0;
    
    // Add days for complete years
    int completeYears = year - 1;
    daysSinceEpoch += completeYears * 365;
    daysSinceEpoch += (completeYears / 4).floor(); // Add leap days
    
    // Add days for complete months in current year
    daysSinceEpoch += (month - 1) * 30;
    
    // Add days in current month
    daysSinceEpoch += day - 1;
    
    return ethiopianEpoch + daysSinceEpoch;
  }

  // Helper method to convert Julian Day Number to Gregorian
  static DateTime _julianDayToGregorian(int jd) {
    int a = jd + 32044;
    int b = (4 * a + 3) ~/ 146097;
    int c = a - (146097 * b) ~/ 4;
    int d = (4 * c + 3) ~/ 1461;
    int e = c - (1461 * d) ~/ 4;
    int m = (5 * e + 2) ~/ 153;
    
    int day = e - (153 * m + 2) ~/ 5 + 1;
    int month = m + 3 - 12 * (m ~/ 10);
    int year = 100 * b + d - 4800 + m ~/ 10;
    
    return DateTime(year, month, day);
  }

  // Get month name in Amharic
  String get monthAmharic => monthsAmharic[month - 1];

  // Get day name in Amharic (simplified)
  String get dayAmharic => '$day';

  // Calculate fixed day number (for calculations)
  int get fixed {
    // More accurate fixed day calculation using Julian Day Number
    return _ethiopianToJulianDay();
  }

  // Create from fixed day (Julian Day Number)
  factory EthiopianDate.fromFixed(int jd) {
    return _julianDayToEthiopian(jd);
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
