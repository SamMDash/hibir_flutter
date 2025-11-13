import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart';

class GrowthDataService {
  static Map<String, List<GrowthDataPoint>>? _cache;

  /// Load growth data from JSON file with caching
  static Future<List<GrowthDataPoint>> loadGrowthData(String filename) async {
    _cache ??= {};

    if (_cache!.containsKey(filename)) {
      return _cache![filename]!;
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/growth_data/$filename',
      );
      final List<dynamic> jsonData = json.decode(jsonString);

      final List<GrowthDataPoint> data = jsonData
          .map((item) => GrowthDataPoint.fromJson(item as Map<String, dynamic>))
          .toList();

      // Sort by day to ensure proper ordering
      data.sort((a, b) => a.day.compareTo(b.day));

      _cache![filename] = data;
      return data;
    } catch (e) {
      throw Exception('Failed to load growth data from $filename: $e');
    }
  }

  /// Get LMS values for specific measurement type
  static Future<GrowthDataPoint?> getLMSValues(
    String sex,
    int value,
    String type,
  ) async {
    final filename = _getFilename(sex, type);
    final data = await loadGrowthData(filename);

    if (data.isEmpty) return null;

    // For WFH, value represents height in cm
    // For age-based indicators, value represents age in days
    return _findDataPoint(data, value, type);
  }

  /// Find appropriate data point using interpolation when necessary
  static GrowthDataPoint? _findDataPoint(
    List<GrowthDataPoint> data,
    int value,
    String type,
  ) {
    // Find exact match first
    for (final point in data) {
      if (point.day == value) {
        return point;
      }
    }

    // If no exact match, use interpolation or closest value
    if (type.toLowerCase() == 'wfh') {
      // For weight-for-height, find closest height
      return _findClosestValue(data, value);
    } else {
      // For age-based indicators, interpolate if possible
      return _interpolateOrClosest(data, value);
    }
  }

  /// Find closest value (used for WFH)
  static GrowthDataPoint _findClosestValue(
    List<GrowthDataPoint> data,
    int value,
  ) {
    GrowthDataPoint closest = data.first;
    int minDiff = (data.first.day - value).abs();

    for (final point in data) {
      int diff = (point.day - value).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closest = point;
      }
    }

    return closest;
  }

  /// Interpolate between two points or return closest
  static GrowthDataPoint? _interpolateOrClosest(
    List<GrowthDataPoint> data,
    int ageInDays,
  ) {
    if (ageInDays <= data.first.day) {
      return data.first;
    }
    if (ageInDays >= data.last.day) {
      return data.last;
    }

    // Find surrounding points for interpolation
    GrowthDataPoint? before;
    GrowthDataPoint? after;

    for (int i = 0; i < data.length - 1; i++) {
      if (data[i].day <= ageInDays && data[i + 1].day >= ageInDays) {
        before = data[i];
        after = data[i + 1];
        break;
      }
    }

    if (before == null || after == null) {
      return _findClosestValue(data, ageInDays);
    }

    // Linear interpolation
    final ratio = (ageInDays - before.day) / (after.day - before.day);

    return GrowthDataPoint(
      day: ageInDays,
      l: before.l + (after.l - before.l) * ratio,
      m: before.m + (after.m - before.m) * ratio,
      s: before.s + (after.s - before.s) * ratio,
      sd0: before.sd0 != null && after.sd0 != null
          ? before.sd0! + (after.sd0! - before.sd0!) * ratio
          : null,
      sd1neg: before.sd1neg != null && after.sd1neg != null
          ? before.sd1neg! + (after.sd1neg! - before.sd1neg!) * ratio
          : null,
      sd2neg: before.sd2neg != null && after.sd2neg != null
          ? before.sd2neg! + (after.sd2neg! - before.sd2neg!) * ratio
          : null,
      sd3neg: before.sd3neg != null && after.sd3neg != null
          ? before.sd3neg! + (after.sd3neg! - before.sd3neg!) * ratio
          : null,
      sd1: before.sd1 != null && after.sd1 != null
          ? before.sd1! + (after.sd1! - before.sd1!) * ratio
          : null,
      sd2: before.sd2 != null && after.sd2 != null
          ? before.sd2! + (after.sd2! - before.sd2!) * ratio
          : null,
      sd3: before.sd3 != null && after.sd3 != null
          ? before.sd3! + (after.sd3! - before.sd3!) * ratio
          : null,
    );
  }

  /// Get appropriate filename for sex and measurement type
  static String _getFilename(String sex, String type) {
    final isMale = sex.toLowerCase() == 'male';
    switch (type.toLowerCase()) {
      case 'bwga':
        // Birthweight-for-gestational-age (birth size) - separate dataset (INTERGROWTH/Fenton)
        return isMale
            ? 'bwga_intergrowth_boys.json'
            : 'bwga_intergrowth_girls.json';
      case 'hcfa':
        return isMale ? 'hcfaBoys.json' : 'hcfaGirls.json';
      case 'wfa':
        return isMale ? 'wfaBoys.json' : 'wfaGirls.json';
      case 'lhfa':
        return isMale ? 'lhfaBoys.json' : 'lhfaGirls.json';
      case 'wfh':
        return isMale ? 'wfhBoys.json' : 'wfhGirls.json';
      default:
        throw Exception('Unknown growth data type: $type');
    }
  }

  /// Calculate Z-score using WHO LMS method
  static double calculateZScore(
    double measurement,
    double l,
    double m,
    double s,
  ) {
    if (s <= 0) {
      throw ArgumentError('S parameter must be positive');
    }
    if (m <= 0) {
      throw ArgumentError('M parameter must be positive');
    }

    // WHO LMS method - exact formula from WHO standards
    if (l.abs() < 0.01) {
      // When L is close to 0, use log-normal distribution
      return math.log(measurement / m) / s;
    } else {
      // Standard WHO LMS formula: Z = ((X/M)^L - 1) / (L*S)
      double ratio = measurement / m;
      if (ratio <= 0) {
        throw ArgumentError('Measurement must be positive');
      }
      return (math.pow(ratio, l) - 1) / (l * s);
    }
  }

  /// Convert Z-score to percentile using accurate normal distribution
  static double zToPercentile(double zScore) {
    // Clamp extreme values
    if (zScore <= -5.0) return 0.0;
    if (zScore >= 5.0) return 100.0;

    return 100 * _normalCDF(zScore);
  }

  /// Normal cumulative distribution function using erf approximation
  static double _normalCDF(double z) {
    // Using the error function approach: CDF(z) = 0.5 * (1 + erf(z/sqrt(2)))
    return 0.5 * (1.0 + _erf(z / math.sqrt(2.0)));
  }

  /// Error function approximation using Abramowitz and Stegun
  static double _erf(double x) {
    // Handle negative values
    if (x < 0) return -_erf(-x);

    // Constants for approximation
    const double a1 = 0.254829592;
    const double a2 = -0.284496736;
    const double a3 = 1.421413741;
    const double a4 = -1.453152027;
    const double a5 = 1.061405429;
    const double p = 0.3275911;

    double t = 1.0 / (1.0 + p * x);
    double result =
        1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * math.exp(-x * x);

    return result;
  }

  /// Calculate percentile directly from WHO standard deviations if available
  static double? calculatePercentileFromSD(
    double measurement,
    GrowthDataPoint dataPoint,
  ) {
    // Use pre-calculated standard deviations for exact WHO percentiles
    // These correspond to exact Z-score values from WHO tables

    if (dataPoint.sd4neg != null && measurement <= dataPoint.sd4neg!) {
      return 0.003; // -4 SD
    }
    if (dataPoint.sd3neg != null && measurement <= dataPoint.sd3neg!) {
      return 0.135; // -3 SD
    }
    if (dataPoint.sd2neg != null && measurement <= dataPoint.sd2neg!) {
      return 2.275; // -2 SD
    }
    if (dataPoint.sd1neg != null && measurement <= dataPoint.sd1neg!) {
      return 15.866; // -1 SD
    }
    if (dataPoint.sd0 != null && measurement <= dataPoint.sd0!) {
      return 50.0; // 0 SD (median)
    }
    if (dataPoint.sd1 != null && measurement <= dataPoint.sd1!) {
      return 84.134; // +1 SD
    }
    if (dataPoint.sd2 != null && measurement <= dataPoint.sd2!) {
      return 97.725; // +2 SD
    }
    if (dataPoint.sd3 != null && measurement <= dataPoint.sd3!) {
      return 99.865; // +3 SD
    }
    if (dataPoint.sd4 != null && measurement <= dataPoint.sd4!) {
      return 99.997; // +4 SD
    }

    return null; // Fall back to Z-score calculation
  }

  /// Get comprehensive growth assessment
  static Future<GrowthAssessment?> assessGrowth(
    String sex,
    int ageInDays,
    String type,
    double measurement,
  ) async {
    final dataPoint = await getLMSValues(sex, ageInDays, type);
    if (dataPoint == null) return null;

    // Try direct percentile calculation first
    double? percentile = calculatePercentileFromSD(measurement, dataPoint);

    double zScore;
    if (percentile == null) {
      // Fall back to Z-score calculation
      zScore = calculateZScore(
        measurement,
        dataPoint.l,
        dataPoint.m,
        dataPoint.s,
      );
      percentile = zToPercentile(zScore);
    } else {
      // Calculate Z-score for completeness
      zScore = calculateZScore(
        measurement,
        dataPoint.l,
        dataPoint.m,
        dataPoint.s,
      );
    }

    return GrowthAssessment(
      zScore: zScore,
      percentile: percentile,
      measurement: measurement,
      median: dataPoint.m,
      dataPoint: dataPoint,
      interpretation: _getInterpretation(percentile, type),
    );
  }

  /// Get clinical interpretation based on percentile and measurement type
  static String _getInterpretation(double percentile, String type) {
    switch (type.toLowerCase()) {
      case 'hcfa':
        // WHO: <3rd percentile = microcephaly, >97th percentile = macrocephaly
        if (percentile < 3) return "Microcephaly (severe)";
        if (percentile < 10) return "Below normal (monitor closely)";
        if (percentile > 97) return "Macrocephaly";
        return "Normal head circumference";

      case 'wfa':
        // WHO: <3rd percentile = significantly underweight, 3rd-15th = at risk
        if (percentile < 3) return "Significantly underweight (severe)";
        if (percentile < 10) return "Underweight (moderate risk)";
        if (percentile < 15) return "Below normal (mild concern)";
        if (percentile > 97) return "Overweight";
        return "Normal weight for age";

      case 'lhfa':
        // WHO: <3rd percentile = severely stunted, 3rd-15th = at risk for stunting
        if (percentile < 3) return "Severely stunted (chronic malnutrition)";
        if (percentile < 10) return "Stunted growth (moderate risk)";
        if (percentile < 15) return "Below normal (monitor growth)";
        if (percentile > 97) return "Tall stature";
        return "Normal height for age";

      case 'wfh':
        // WHO: <3rd percentile = severely wasted, 3rd-15th = at risk for wasting
        if (percentile < 3) return "Severely wasted (acute malnutrition)";
        if (percentile < 10) return "Wasted (moderate acute malnutrition)";
        if (percentile < 15) return "Below normal (nutritional risk)";
        if (percentile > 97) return "Overweight";
        return "Normal weight for height";

      default:
        return "Normal";
    }
  }
}

class GrowthDataPoint {
  final int day;
  final double l;
  final double m;
  final double s;
  final double? sd4neg;
  final double? sd3neg;
  final double? sd2neg;
  final double? sd1neg;
  final double? sd0;
  final double? sd1;
  final double? sd2;
  final double? sd3;
  final double? sd4;

  GrowthDataPoint({
    required this.day,
    required this.l,
    required this.m,
    required this.s,
    this.sd4neg,
    this.sd3neg,
    this.sd2neg,
    this.sd1neg,
    this.sd0,
    this.sd1,
    this.sd2,
    this.sd3,
    this.sd4,
  });

  factory GrowthDataPoint.fromJson(Map<String, dynamic> json) {
    // Handle both 'Day' (for age-based) and 'Height' (for WFH) fields
    int dayValue;
    if (json.containsKey('Day')) {
      dayValue = json['Day'] as int;
    } else if (json.containsKey('Height')) {
      dayValue = (json['Height'] as num)
          .round(); // Convert height to int for consistency
    } else {
      throw Exception('JSON must contain either "Day" or "Height" field');
    }

    return GrowthDataPoint(
      day: dayValue,
      l: (json['L'] as num).toDouble(),
      m: (json['M'] as num).toDouble(),
      s: (json['S'] as num).toDouble(),
      sd4neg: json['SD4neg'] != null
          ? (json['SD4neg'] as num).toDouble()
          : null,
      sd3neg: json['SD3neg'] != null
          ? (json['SD3neg'] as num).toDouble()
          : null,
      sd2neg: json['SD2neg'] != null
          ? (json['SD2neg'] as num).toDouble()
          : null,
      sd1neg: json['SD1neg'] != null
          ? (json['SD1neg'] as num).toDouble()
          : null,
      sd0: json['SD0'] != null ? (json['SD0'] as num).toDouble() : null,
      sd1: json['SD1'] != null ? (json['SD1'] as num).toDouble() : null,
      sd2: json['SD2'] != null ? (json['SD2'] as num).toDouble() : null,
      sd3: json['SD3'] != null ? (json['SD3'] as num).toDouble() : null,
      sd4: json['SD4'] != null ? (json['SD4'] as num).toDouble() : null,
    );
  }
}

/// Comprehensive growth assessment result
class GrowthAssessment {
  final double zScore;
  final double percentile;
  final double measurement;
  final double median;
  final GrowthDataPoint dataPoint;
  final String interpretation;

  GrowthAssessment({
    required this.zScore,
    required this.percentile,
    required this.measurement,
    required this.median,
    required this.dataPoint,
    required this.interpretation,
  });

  /// Get severity level for clinical decision making
  String get severityLevel {
    // WHO classification with enhanced clinical specificity
    if (percentile < 3) return 'Severe';
    if (percentile < 10) return 'Moderate';
    if (percentile < 15) return 'Mild Risk';
    if (percentile > 97) return 'High';
    return 'Normal';
  }

  /// Check if the measurement is within normal range
  bool get isNormal => percentile >= 15 && percentile <= 97;

  /// Get color coding for UI display
  String get colorCode {
    if (percentile < 3) return '#FF0000'; // Red - severe
    if (percentile < 10) return '#FF6B35'; // Orange-red - moderate
    if (percentile < 15) return '#FF8C00'; // Orange - mild risk
    if (percentile >= 97) return '#FF8C00'; // Orange - high
    return '#008000'; // Green - normal
  }
}
