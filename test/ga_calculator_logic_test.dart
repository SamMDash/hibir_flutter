import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/ethiopian_date.dart';
import 'package:hibir/utils/ga_calculator.dart';

void main() {
  group('GAUtils obstetric dating', () {
    final lmp = EthiopianDate(year: 2017, month: 1, day: 1);

    test('calculates 40+0 weeks at 280 days after LNMP', () {
      final result = GAUtils.calculateGA(lmp, lmp.addDays(280));
      expect(result, isNotNull);
      expect(result!.weeks, 40);
      expect(result.daysInWeek, 0);
      expect(GAUtils.calculateEDD(lmp), lmp.addDays(280));
    });

    test('returns null when the LNMP is after the calculation date', () {
      expect(GAUtils.calculateGA(lmp.addDays(1), lmp), isNull);
    });

    test('calculates ultrasound EDD from gestational age at scan', () {
      final scanDate = lmp.addDays(100);
      final edd = GAUtils.calculateEDDFromUltrasound(scanDate, 14, 2);
      expect(edd, scanDate.addDays(280 - 100));
    });

    test('uses complete obstetric trimester boundaries', () {
      expect(GAUtils.calculateGA(lmp, lmp.addDays(13 * 7 + 6))!.trimester,
          'First Trimester');
      expect(GAUtils.calculateGA(lmp, lmp.addDays(14 * 7))!.trimester,
          'Second Trimester');
      expect(GAUtils.calculateGA(lmp, lmp.addDays(28 * 7))!.trimester,
          'Third Trimester');
    });

    test('uses the established ultrasound redating thresholds', () {
      expect(GAUtils.ultrasoundMarginDays(8), 5);
      expect(GAUtils.ultrasoundMarginDays(9), 7);
      expect(GAUtils.ultrasoundMarginDays(15), 7);
      expect(GAUtils.ultrasoundMarginDays(16), 10);
      expect(GAUtils.ultrasoundMarginDays(22), 14);
      expect(GAUtils.ultrasoundMarginDays(28), 21);
    });
  });
}
