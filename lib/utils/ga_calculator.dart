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
  final String detailedClassification;
  final String classificationDescription;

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
    required this.detailedClassification,
    required this.classificationDescription,
  });
}

class GAUtils {
  static GACalculationResult? calculateGA(
    EthiopianDate lnmp,
    EthiopianDate? dod,
  ) {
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
    String detailedClassification = '';
    String classificationDescription = '';

    if (dod != null) {
      // Baby was delivered - we can classify the delivery using standard medical classifications

      if (weeks < 22) {
        // Extremely early preterm (non-viable)
        isPreterm = true;
        detailedClassification = 'Extremely Early Preterm';
        classificationDescription = 'Less than 22 weeks (non-viable)';
      } else if (weeks < 28) {
        // Extremely preterm (WHO classification)
        isPreterm = true;
        detailedClassification = 'Extremely Preterm';
        classificationDescription = '22-27 weeks + 6 days';
      } else if (weeks < 32) {
        // Very preterm (WHO classification)
        isPreterm = true;
        detailedClassification = 'Very Preterm';
        classificationDescription = '28-31 weeks + 6 days';
      } else if (weeks < 34) {
        // Moderate preterm (subcategory of moderate to late preterm)
        isPreterm = true;
        detailedClassification = 'Moderate Preterm';
        classificationDescription = '32-33 weeks + 6 days';
      } else if (weeks < 37) {
        // Late preterm (subcategory of moderate to late preterm)
        isPreterm = true;
        detailedClassification = 'Late Preterm';
        classificationDescription = '34-36 weeks + 6 days';
      } else if (weeks < 39) {
        // Early term (ACOG classification)
        isTerm = true;
        detailedClassification = 'Early Term';
        classificationDescription = '37-38 weeks + 6 days';
      } else if (weeks < 41) {
        // Full term (ACOG classification) - optimal timing
        isTerm = true;
        detailedClassification = 'Full Term';
        classificationDescription = '39-40 weeks + 6 days (optimal)';
      } else if (weeks < 42) {
        // Late term (ACOG classification)
        isTerm = true;
        detailedClassification = 'Late Term';
        classificationDescription = '41 weeks + 0-6 days';
      } else {
        // Postterm (≥42 weeks)
        isPostterm = true;
        detailedClassification = 'Postterm';
        classificationDescription = '42 weeks or more';
      }
    }

    String trimester;
    if (weeks < 14) {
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
      detailedClassification: detailedClassification,
      classificationDescription: classificationDescription,
    );
  }

  // Calculate gestational age based on an ultrasound measurement (date + GA at scan)
  // usWeeks/usDays represent gestational age reported on the ultrasound at usDate.
  // We compute an equivalent LNMP by subtracting the GA (in days) from the ultrasound date,
  // then reuse calculateGA to compute current GA/trimester etc.
  static GACalculationResult? calculateGAFromUltrasound(
    EthiopianDate usDate,
    int usWeeks,
    int usDays,
    EthiopianDate? dod,
  ) {
    final totalUsDays = (usWeeks * 7) + usDays;
    // Derive LNMP equivalent
    final derivedLnmp = EthiopianDate.fromFixed(usDate.fixed - totalUsDays);
    return calculateGA(derivedLnmp, dod);
  }

  // Compute EDD directly from ultrasound: EDD = usDate + (280 - GA_at_scan)
  static EthiopianDate calculateEDDFromUltrasound(
    EthiopianDate usDate,
    int usWeeks,
    int usDays,
  ) {
    final totalUsDays = (usWeeks * 7) + usDays;
    final remainingDays = 280 - totalUsDays;
    return EthiopianDate.fromFixed(usDate.fixed + remainingDays);
  }

  // Return the typical margin of error (in days) for ultrasound dating
  // based on gestational age (based on LNMP). The thresholds below
  // follow standard obstetric guidelines for when to redate based on ultrasound:
  //   <9 wks    : 5 days (CRL measurement)
  //   9 to <14 wks: 7 days (CRL)
  //   14 to <16 wks: 7 days (BPD, HC, AC, FL)
  //   16 to <22 wks: 10 days (BPD, HC, AC, FL)
  //   22 to <28 wks: 14 days (BPD, HC, AC, FL)
  //   ≥28 wks   : 21 days (BPD, HC, AC, FL)
  // These are the clinical thresholds for redating based on LMP-derived GA.
  // If the difference between US GA and LMP GA exceeds the threshold,
  // ultrasound dating should be preferred.
  static int ultrasoundMarginDays(int gaWeeks) {
    if (gaWeeks < 9) return 5;
    if (gaWeeks < 14) return 7;
    if (gaWeeks < 16) return 7;
    if (gaWeeks < 22) return 10;
    if (gaWeeks < 28) return 14;
    return 21;
  }

  // Get the measurement parameter text based on GA range
  static String getMeasurementParameter(int gaWeeks) {
    if (gaWeeks < 14) return 'CRL';
    return 'BPD, HC, AC, FL';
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
  static Map<String, EthiopianDate> calculateTrimesterDates(
    EthiopianDate lnmp,
  ) {
    return {
      'First Trimester': lnmp,
      'Second Trimester': EthiopianDate.fromFixed(
        lnmp.fixed + (14 * 7),
      ), // 14 weeks: start of second trimester after 13+6
      'Third Trimester': EthiopianDate.fromFixed(
        lnmp.fixed + (28 * 7),
      ), // 28 weeks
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
