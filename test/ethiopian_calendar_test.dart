import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/ethiopian_date.dart';
import 'package:hibir/utils/ga_calculator.dart';

void main() {
  group('Ethiopian Calendar Tests', () {
    test('Ethiopian date creation and conversion', () {
      // Test creating an Ethiopian date
      final ethDate = EthiopianDate(year: 2016, month: 1, day: 1); // Meskerem 1, 2016
      expect(ethDate.year, 2016);
      expect(ethDate.month, 1);
      expect(ethDate.day, 1);
      expect(ethDate.monthAmharic, 'መስከረም');
    });

    test('Ethiopian to Gregorian conversion', () {
      // Meskerem 1, 2016 (Ethiopian) should be around September 11, 2023 (Gregorian)
      final ethDate = EthiopianDate(year: 2016, month: 1, day: 1);
      final gregDate = ethDate.toGregorian();
      
      // The conversion should be in September 2023
      expect(gregDate.year, 2023);
      expect(gregDate.month, 9);
    });

    test('Gregorian to Ethiopian conversion', () {
      // September 11, 2023 (Gregorian) should be around Meskerem 1, 2016 (Ethiopian)
      final gregDate = DateTime(2023, 9, 11);
      final ethDate = EthiopianDate.fromGregorian(gregDate);
      
      // Check if we're in the right year and month (allowing for small differences)
      expect(ethDate.year, greaterThanOrEqualTo(2015));
      expect(ethDate.year, lessThanOrEqualTo(2017));
      expect(ethDate.month, 1); // Should be Meskerem
    });

    test('Ethiopian leap year calculation', () {
      // Year 2015 Ethiopian should be a leap year
      final leapYear = EthiopianDate(year: 2015, month: 13, day: 1);
      expect(leapYear.isLeap, true);
      expect(leapYear.daysInMonth, 6);

      // Year 2016 Ethiopian should not be a leap year
      final normalYear = EthiopianDate(year: 2016, month: 13, day: 1);
      expect(normalYear.isLeap, false);
      expect(normalYear.daysInMonth, 5);
    });

    test('Days in month calculation', () {
      // Regular months should have 30 days
      final regularMonth = EthiopianDate(year: 2016, month: 5, day: 1);
      expect(regularMonth.daysInMonth, 30);

      // 13th month in non-leap year should have 5 days
      final pagume = EthiopianDate(year: 2016, month: 13, day: 1);
      expect(pagume.daysInMonth, 5);
    });
  });

  group('GA Calculator Tests', () {
    test('Basic GA calculation', () {
      // LNMP: Meskerem 1, 2016
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      // Current date: 10 weeks later
      final currentDate = EthiopianDate(year: 2016, month: 3, day: 10); // approximately 70 days later
      
      final ga = GAUtils.calculateGA(lnmp, currentDate);
      
      expect(ga, isNotNull);
      expect(ga!.weeks, greaterThan(8)); // Should be around 10 weeks
      expect(ga.weeks, lessThan(12));
    });

    test('EDD calculation', () {
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      final edd = GAUtils.calculateEDD(lnmp);
      
      // EDD should be 280 days (40 weeks) after LNMP
      final expectedDays = lnmp.fixed + 280;
      expect(edd.fixed, expectedDays);
    });

    test('Conception date calculation', () {
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      final conceptionDate = GAUtils.calculateConceptionDate(lnmp);
      
      // Conception should be approximately 14 days after LNMP
      final expectedDays = lnmp.fixed + 14;
      expect(conceptionDate.fixed, expectedDays);
    });

    test('Pregnancy stage detection - only when DOD is provided', () {
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      
      // Test ongoing pregnancy (no DOD) - should not classify delivery stage
      final ongoingGA = GAUtils.calculateGA(lnmp, null);
      expect(ongoingGA!.isPreterm, false);
      expect(ongoingGA.isTerm, false);
      expect(ongoingGA.isPostterm, false);
      
      // Test preterm delivery (35 weeks with DOD)
      final pretermDate = EthiopianDate.fromFixed(lnmp.fixed + (35 * 7));
      final pretermGA = GAUtils.calculateGA(lnmp, pretermDate);
      expect(pretermGA!.isPreterm, true);
      expect(pretermGA.isTerm, false);
      expect(pretermGA.isPostterm, false);
      
      // Test term delivery (38 weeks with DOD)
      final termDate = EthiopianDate.fromFixed(lnmp.fixed + (38 * 7));
      final termGA = GAUtils.calculateGA(lnmp, termDate);
      expect(termGA!.isPreterm, false);
      expect(termGA.isTerm, true);
      expect(termGA.isPostterm, false);
      
      // Test post-term delivery (43 weeks with DOD)
      final posttermDate = EthiopianDate.fromFixed(lnmp.fixed + (43 * 7));
      final posttermGA = GAUtils.calculateGA(lnmp, posttermDate);
      expect(posttermGA!.isPreterm, false);
      expect(posttermGA.isTerm, false);
      expect(posttermGA.isPostterm, true);
    });

    test('Trimester calculation', () {
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      
      // First trimester (8 weeks)
      final firstTrimesterDate = EthiopianDate.fromFixed(lnmp.fixed + (8 * 7));
      final firstGA = GAUtils.calculateGA(lnmp, firstTrimesterDate);
      expect(firstGA!.trimester, 'First Trimester');
      
      // Second trimester (20 weeks)
      final secondTrimesterDate = EthiopianDate.fromFixed(lnmp.fixed + (20 * 7));
      final secondGA = GAUtils.calculateGA(lnmp, secondTrimesterDate);
      expect(secondGA!.trimester, 'Second Trimester');
      
      // Third trimester (32 weeks)
      final thirdTrimesterDate = EthiopianDate.fromFixed(lnmp.fixed + (32 * 7));
      final thirdGA = GAUtils.calculateGA(lnmp, thirdTrimesterDate);
      expect(thirdGA!.trimester, 'Third Trimester');
    });

    test('Invalid pregnancy dates', () {
      final lnmp = EthiopianDate(year: 2016, month: 1, day: 1);
      
      // Future LNMP should be invalid
      final futureDate = EthiopianDate(year: 2015, month: 12, day: 1); // before LNMP
      expect(GAUtils.validatePregnancyDates(lnmp, futureDate), false);
      
      // Very long pregnancy should be invalid
      final tooLongDate = EthiopianDate.fromFixed(lnmp.fixed + 350); // more than 50 weeks
      expect(GAUtils.validatePregnancyDates(lnmp, tooLongDate), false);
      
      // Normal pregnancy should be valid
      final normalDate = EthiopianDate.fromFixed(lnmp.fixed + 280); // 40 weeks
      expect(GAUtils.validatePregnancyDates(lnmp, normalDate), true);
    });
  });

  group('Edge Cases', () {
    test('Ethiopian new year', () {
      // Test around Ethiopian New Year (Meskerem 1)
      final newYear = EthiopianDate(year: 2016, month: 1, day: 1);
      final dayBefore = EthiopianDate(year: 2015, month: 13, day: 5);
      
      expect(newYear.fixed - dayBefore.fixed, 1);
    });

    test('Pagume month handling', () {
      // Test 13th month (Pagume) in regular year
      final pagume = EthiopianDate(year: 2016, month: 13, day: 5);
      expect(pagume.monthAmharic, 'ጳጉሜን');
      expect(pagume.daysInMonth, 5);
      
      // Test 13th month in leap year
      final pagumeLeap = EthiopianDate(year: 2015, month: 13, day: 6);
      expect(pagumeLeap.daysInMonth, 6);
    });

    test('Date arithmetic', () {
      final startDate = EthiopianDate(year: 2016, month: 1, day: 1);
      final futureDate = startDate.addDays(100);
      
      expect(futureDate.fixed - startDate.fixed, 100);
    });
  });
}
