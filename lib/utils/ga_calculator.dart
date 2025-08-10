import '../models/ethiopian_date.dart';

class GACalculationResult {
  final int diffInDays;
  final int months;
  final int weeks;
  final int daysInMonth;
  final int daysInWeek;
  final bool isTerm;
  final bool isPreterm;
  final bool isPostterm;
  final String trimester;

  GACalculationResult({
    required this.diffInDays,
    required this.months,
    required this.weeks,
    required this.daysInMonth,
    required this.daysInWeek,
    required this.isTerm,
    required this.isPreterm,
    required this.isPostterm,
    required this.trimester,
  });
}

class GAUtils {
  static GACalculationResult? calculateGA(EthiopianDate lnmp, EthiopianDate? dod) {
    final currentDate = dod ?? EthiopianDate.now();
    final diffInDays = currentDate.fixed - lnmp.fixed;

    // Return null for negative pregnancy (future LNMP)
    if (diffInDays < 0) return null;

    // Calculate months and days more accurately for Ethiopian calendar
    int totalMonths = 0;
    int remainingDays = diffInDays;
    
    EthiopianDate tempDate = lnmp;
    while (remainingDays >= tempDate.daysInMonth) {
      remainingDays -= tempDate.daysInMonth;
      totalMonths++;
      tempDate = tempDate.addDays(tempDate.daysInMonth);
    }

    final weeks = (diffInDays / 7).floor();
    final daysInWeek = (diffInDays % 7).floor();

    // Only determine delivery stage if DOD is provided (baby was actually delivered)
    bool isTerm = false;
    bool isPreterm = false;
    bool isPostterm = false;
    
    if (dod != null) {
      // Baby was delivered - we can classify the delivery
      isTerm = weeks >= 37 && weeks < 42;
      isPreterm = weeks < 37;
      isPostterm = weeks >= 42;
    }
    
    String trimester;
    if (weeks < 13) {
      trimester = 'First Trimester';
    } else if (weeks < 28) {
      trimester = 'Second Trimester';
    } else {
      trimester = 'Third Trimester';
    }

    return GACalculationResult(
      diffInDays: diffInDays,
      months: totalMonths,
      weeks: weeks,
      daysInMonth: remainingDays,
      daysInWeek: daysInWeek,
      isTerm: isTerm,
      isPreterm: isPreterm,
      isPostterm: isPostterm,
      trimester: trimester,
    );
  }

  static EthiopianDate calculateEDD(EthiopianDate lnmp) {
    // Standard pregnancy is 280 days (40 weeks)
    return EthiopianDate.fromFixed(lnmp.fixed + 280);
  }

  // Calculate conception date (approximately 14 days after LNMP)
  static EthiopianDate calculateConceptionDate(EthiopianDate lnmp) {
    return EthiopianDate.fromFixed(lnmp.fixed + 14);
  }

  // Calculate when each trimester begins
  static Map<String, EthiopianDate> calculateTrimesterDates(EthiopianDate lnmp) {
    return {
      'First Trimester': lnmp,
      'Second Trimester': EthiopianDate.fromFixed(lnmp.fixed + (13 * 7)), // 13 weeks
      'Third Trimester': EthiopianDate.fromFixed(lnmp.fixed + (28 * 7)), // 28 weeks
    };
  }

  // Validate if the pregnancy dates make sense
  static bool validatePregnancyDates(EthiopianDate lnmp, EthiopianDate? dod) {
    final currentDate = dod ?? EthiopianDate.now();
    final diffInDays = currentDate.fixed - lnmp.fixed;
    
    // Pregnancy can't be negative or unreasonably long
    return diffInDays >= 0 && diffInDays <= 320; // Max ~45 weeks
  }
}
