import '../models/ethiopian_date.dart';

class GACalculationResult {
  final int diffInDays;
  final int months;
  final int weeks;
  final int daysInMonth;
  final int daysInWeek;

  GACalculationResult({
    required this.diffInDays,
    required this.months,
    required this.weeks,
    required this.daysInMonth,
    required this.daysInWeek,
  });
}

class GAUtils {
  static GACalculationResult? calculateGA(EthiopianDate lnmp, EthiopianDate? dod) {
    final currentDate = dod ?? EthiopianDate.now();
    final diffInDays = currentDate.fixed - lnmp.fixed;

    final months = (diffInDays / 30).floor();
    final daysInMonth = (diffInDays % 30).floor();
    final weeks = (diffInDays / 7).floor();
    final daysInWeek = (diffInDays % 7).floor();

    return GACalculationResult(
      diffInDays: diffInDays,
      months: months,
      weeks: weeks,
      daysInMonth: daysInMonth,
      daysInWeek: daysInWeek,
    );
  }

  static EthiopianDate calculateEDD(EthiopianDate lnmp) {
    return EthiopianDate.fromFixed(lnmp.fixed + 280);
  }
}
