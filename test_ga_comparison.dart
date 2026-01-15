// Test script to verify GA comparison logic
// Run with: dart test_ga_comparison.dart

import 'lib/models/ethiopian_date.dart';
import 'lib/utils/ga_calculator.dart';

void main() {
  print('=== Testing GA Comparison Logic ===\n');

  // Test Case 1: Early scan (<9 weeks), small difference (within threshold)
  print('Test 1: Early scan (8 weeks) - small difference');
  final lnmp1 = EthiopianDate(year: 2017, month: 1, day: 1);
  final usDate1 = lnmp1.addDays(8 * 7 + 2); // 8w2d after LNMP
  const usWeeks1 = 8;
  const usDays1 = 5; // US shows 8w5d (3 days difference)

  final gaAtScan1 = GAUtils.calculateGA(lnmp1, usDate1);
  print('LNMP date: $lnmp1');
  print('US date: $usDate1');
  print(
    'LNMP-based GA at scan: ${gaAtScan1?.weeks}w ${gaAtScan1?.daysInWeek}d',
  );
  print('US-based GA at scan: ${usWeeks1}w ${usDays1}d');
  if (gaAtScan1 != null) {
    final lnmpGA = gaAtScan1.weeks * 7 + gaAtScan1.daysInWeek;
    final usGA = usWeeks1 * 7 + usDays1;
    final diff = (lnmpGA - usGA).abs();
    final margin = GAUtils.ultrasoundMarginDays(gaAtScan1.weeks);
    final param = GAUtils.getMeasurementParameter(gaAtScan1.weeks);
    print('Difference: $diff days');
    print('Margin: $margin days ($param)');
    print('Recommendation: ${diff > margin ? "Use US" : "Use LNMP"}');
  }
  print('');

  // Test Case 2: Mid-pregnancy scan (18 weeks), large difference (exceeds threshold)
  print('Test 2: Mid-pregnancy scan (18 weeks) - large difference');
  final lnmp2 = EthiopianDate(year: 2017, month: 1, day: 1);
  final usDate2 = lnmp2.addDays(18 * 7); // 18 weeks after LNMP
  const usWeeks2 = 17;
  const usDays2 = 1; // US shows 17w1d (13 days difference)

  final gaAtScan2 = GAUtils.calculateGA(lnmp2, usDate2);
  print('LNMP date: $lnmp2');
  print('US date: $usDate2');
  print(
    'LNMP-based GA at scan: ${gaAtScan2?.weeks}w ${gaAtScan2?.daysInWeek}d',
  );
  print('US-based GA at scan: ${usWeeks2}w ${usDays2}d');
  if (gaAtScan2 != null) {
    final lnmpGA = gaAtScan2.weeks * 7 + gaAtScan2.daysInWeek;
    final usGA = usWeeks2 * 7 + usDays2;
    final diff = (lnmpGA - usGA).abs();
    final margin = GAUtils.ultrasoundMarginDays(gaAtScan2.weeks);
    final param = GAUtils.getMeasurementParameter(gaAtScan2.weeks);
    print('Difference: $diff days');
    print('Margin: $margin days ($param)');
    print('Recommendation: ${diff > margin ? "Use US" : "Use LNMP"}');
  }
  print('');

  // Test Case 3: Late pregnancy scan (30 weeks), difference at threshold
  print('Test 3: Late pregnancy scan (30 weeks) - difference at threshold');
  final lnmp3 = EthiopianDate(year: 2017, month: 1, day: 1);
  final usDate3 = lnmp3.addDays(30 * 7); // 30 weeks after LNMP
  const usWeeks3 = 29;
  const usDays3 =
      0; // US shows 29w0d (21 days difference = exactly at threshold)

  final gaAtScan3 = GAUtils.calculateGA(lnmp3, usDate3);
  print('LNMP date: $lnmp3');
  print('US date: $usDate3');
  print(
    'LNMP-based GA at scan: ${gaAtScan3?.weeks}w ${gaAtScan3?.daysInWeek}d',
  );
  print('US-based GA at scan: ${usWeeks3}w ${usDays3}d');
  if (gaAtScan3 != null) {
    final lnmpGA = gaAtScan3.weeks * 7 + gaAtScan3.daysInWeek;
    final usGA = usWeeks3 * 7 + usDays3;
    final diff = (lnmpGA - usGA).abs();
    final margin = GAUtils.ultrasoundMarginDays(gaAtScan3.weeks);
    final param = GAUtils.getMeasurementParameter(gaAtScan3.weeks);
    print('Difference: $diff days');
    print('Margin: $margin days ($param)');
    print('Recommendation: ${diff > margin ? "Use US" : "Use LNMP"}');
  }
  print('');

  // Test Case 4: Verify thresholds are correct
  print('Test 4: Verify all threshold ranges');
  final thresholds = [
    {'weeks': 5, 'expected': 5, 'param': 'CRL'},
    {'weeks': 8, 'expected': 5, 'param': 'CRL'},
    {'weeks': 9, 'expected': 7, 'param': 'CRL'},
    {'weeks': 13, 'expected': 7, 'param': 'CRL'},
    {'weeks': 14, 'expected': 7, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 15, 'expected': 7, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 16, 'expected': 10, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 21, 'expected': 10, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 22, 'expected': 14, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 27, 'expected': 14, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 28, 'expected': 21, 'param': 'BPD, HC, AC, FL'},
    {'weeks': 35, 'expected': 21, 'param': 'BPD, HC, AC, FL'},
  ];

  bool allPass = true;
  for (final t in thresholds) {
    final weeks = t['weeks'] as int;
    final expected = t['expected'] as int;
    final param = t['param'] as String;
    final actual = GAUtils.ultrasoundMarginDays(weeks);
    final actualParam = GAUtils.getMeasurementParameter(weeks);
    final pass = actual == expected && actualParam == param;
    allPass = allPass && pass;
    print(
      '${weeks}w: margin=$actual days (expected $expected), param=$actualParam (expected $param) ${pass ? "✓" : "✗"}',
    );
  }
  print(
    '\n${allPass ? "All threshold tests PASSED ✓" : "Some threshold tests FAILED ✗"}',
  );
}
