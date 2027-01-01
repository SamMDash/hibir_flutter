class EthiopianDate {
  final int year;
  final int month;
  final int day;

  EthiopianDate({
    required this.year,
    required this.month,
    required this.day,
  });

  static const List<String> monthsAmharic = [
    'መስከረም', 'ጥቅምት', 'ሕዳር', 'ታሕሳስ', 'ጥር', 'የካቲት',
    'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜን',
  ];

  static const List<String> weekdaysAmharic = [
    'እሑድ', 'ሰኞ', 'ማክሰኞ', 'ረቡዕ', 'ሐሙስ', 'ዓርብ', 'ቅዳሜ',
  ];

  // A fixed, verified modern-era anchor: Meskerem 1, 2012 = 12 Sep 2019.
  // Ethiopian leap days are added at the end of years divisible by 4
  // minus one (e.g. 2015, 2019); this arithmetic also handles Gregorian
  // century years without relying on a repeating Gregorian leap pattern.
  static final DateTime _anchorGregorian = DateTime.utc(2019, 9, 12);
  static const int _anchorEthiopianYear = 2012;

  static int _daysBeforeEthiopianYear(int year) {
    final completedYears = year - 1;
    return completedYears * 365 + (completedYears ~/ 4);
  }

  static int _gregorianToJulianDay(DateTime date) {
    var year = date.year;
    var month = date.month;
    final day = date.day;
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final a = year ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() + day + b - 1524;
  }

  static DateTime _julianDayToGregorian(int jd) {
    final a = jd + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - (146097 * b) ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - (1461 * d) ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    final day = e - (153 * m + 2) ~/ 5 + 1;
    final month = m + 3 - 12 * (m ~/ 10);
    final year = 100 * b + d - 4800 + m ~/ 10;
    return DateTime.utc(year, month, day);
  }

  static int _yearStartFixed(int ethiopianYear) {
    final anchorFixed = _gregorianToJulianDay(_anchorGregorian);
    return anchorFixed +
        _daysBeforeEthiopianYear(ethiopianYear) -
        _daysBeforeEthiopianYear(_anchorEthiopianYear);
  }

  factory EthiopianDate.now() => EthiopianDate.fromGregorian(DateTime.now());

  factory EthiopianDate.fromGregorian(DateTime gregorian) {
    final date = DateTime.utc(gregorian.year, gregorian.month, gregorian.day);
    final fixed = _gregorianToJulianDay(date);
    var candidate = date.year - 7;
    while (fixed < _yearStartFixed(candidate)) {
      candidate--;
    }
    while (fixed >= _yearStartFixed(candidate + 1)) {
      candidate++;
    }
    final dayOfYear = fixed - _yearStartFixed(candidate);
    final month = dayOfYear ~/ 30 + 1;
    final day = dayOfYear % 30 + 1;
    return EthiopianDate(year: candidate, month: month, day: day);
  }

  DateTime toGregorian() {
    if (month < 1 || month > 13 || day < 1 || day > daysInMonth) {
      throw ArgumentError('Invalid Ethiopian date: $year/$month/$day');
    }
    final fixed = _ethiopianToJulianDay();
    return _julianDayToGregorian(fixed);
  }

  int _ethiopianToJulianDay() {
    if (year < 1 || month < 1 || month > 13 || day < 1 || day > daysInMonth) {
      throw ArgumentError('Invalid Ethiopian date: $year/$month/$day');
    }
    return _yearStartFixed(year) + (month - 1) * 30 + day - 1;
  }

  String get monthAmharic => monthsAmharic[month - 1];
  String get dayAmharic => '$day';

  int get fixed => _ethiopianToJulianDay();

  factory EthiopianDate.fromFixed(int jd) {
    var year = 2012 + ((jd - _yearStartFixed(2012)) / 365).floor();
    while (jd < _yearStartFixed(year)) {
      year--;
    }
    while (jd >= _yearStartFixed(year + 1)) {
      year++;
    }
    final dayOfYear = jd - _yearStartFixed(year);
    return EthiopianDate(
      year: year,
      month: dayOfYear ~/ 30 + 1,
      day: dayOfYear % 30 + 1,
    );
  }

  EthiopianDate addDays(int days) => EthiopianDate.fromFixed(fixed + days);

  bool get isLeap => year % 4 == 3;

  int get daysInMonth {
    if (month < 1 || month > 13) return 0;
    if (month <= 12) return 30;
    return isLeap ? 6 : 5;
  }

  int get weekday => (fixed + 1) % 7;

  @override
  String toString() => '$monthAmharic $dayAmharic, $year ዓ.ም';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EthiopianDate &&
          other.year == year &&
          other.month == month &&
          other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}
