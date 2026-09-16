import 'package:flutter/foundation.dart';
import '../services/growth_data_service.dart';

/// Test WHO calculations against known reference values
class WHOCalculationValidator {
  
  /// Test Z-score calculation with known WHO LMS values
  static void testZScoreCalculation() {
    debugPrint('=== Testing WHO Z-Score Calculations ===');
    
    // Test case 1: Normal distribution (L ≈ 0)
    // For a measurement at the median, Z-score should be 0
    double zScore1 = GrowthDataService.calculateZScore(34.4618, 1.0, 34.4618, 0.03686);
    debugPrint('Test 1 - Median measurement: Z-score = ${zScore1.toStringAsFixed(3)} (expected: ~0.000)');
    
    // Test case 2: One standard deviation below median
    // Should give Z-score ≈ -1
    double zScore2 = GrowthDataService.calculateZScore(33.192, 1.0, 34.4618, 0.03686);
    debugPrint('Test 2 - -1 SD measurement: Z-score = ${zScore2.toStringAsFixed(3)} (expected: ~-1.000)');
    
    // Test case 3: Percentile conversion
    double percentile50 = GrowthDataService.zToPercentile(0.0);
    double percentile16 = GrowthDataService.zToPercentile(-1.0);
    double percentile84 = GrowthDataService.zToPercentile(1.0);
    double percentile2 = GrowthDataService.zToPercentile(-2.0);
    double percentile98 = GrowthDataService.zToPercentile(2.0);
    
    debugPrint('Test 3 - Percentile conversions:');
    debugPrint('  Z=0 → ${percentile50.toStringAsFixed(1)}% (expected: 50.0%)');
    debugPrint('  Z=-1 → ${percentile16.toStringAsFixed(1)}% (expected: 15.9%)');
    debugPrint('  Z=1 → ${percentile84.toStringAsFixed(1)}% (expected: 84.1%)');
    debugPrint('  Z=-2 → ${percentile2.toStringAsFixed(1)}% (expected: 2.3%)');
    debugPrint('  Z=2 → ${percentile98.toStringAsFixed(1)}% (expected: 97.7%)');
  }
  
  /// Test edge cases and boundary conditions
  static void testEdgeCases() {
    debugPrint('\n=== Testing Edge Cases ===');
    
    try {
      // Test negative measurement
      GrowthDataService.calculateZScore(-5.0, 1.0, 34.4618, 0.03686);
      debugPrint('ERROR: Should have thrown error for negative measurement');
    } catch (e) {
      debugPrint('✓ Correctly rejected negative measurement');
    }
    
    try {
      // Test zero S parameter
      GrowthDataService.calculateZScore(34.0, 1.0, 34.4618, 0.0);
      debugPrint('ERROR: Should have thrown error for zero S parameter');
    } catch (e) {
      debugPrint('✓ Correctly rejected zero S parameter');
    }
    
    // Test extreme Z-scores
    double extremeNeg = GrowthDataService.zToPercentile(-10.0);
    double extremePos = GrowthDataService.zToPercentile(10.0);
    debugPrint('Extreme Z-scores: Z=-10 → ${extremeNeg.toStringAsFixed(3)}%, Z=10 → ${extremePos.toStringAsFixed(3)}%');
  }
  
  /// Test WHO LMS method accuracy
  static void testWHOAccuracy() {
    debugPrint('\n=== Testing WHO LMS Method Accuracy ===');
    
    // WHO reference: Boys head circumference at birth
    // L=1, M=34.4618, S=0.03686
    // SD lines: -3=-30.651, -2=31.921, -1=33.192, 0=34.462, +1=35.732, +2=37.002, +3=38.273
    
    Map<String, double> testValues = {
      'SD-3': 30.651,
      'SD-2': 31.921,
      'SD-1': 33.192,
      'SD0 (Median)': 34.462,
      'SD+1': 35.732,
      'SD+2': 37.002,
      'SD+3': 38.273,
    };
    
    Map<String, double> expectedPercentiles = {
      'SD-3': 0.135,
      'SD-2': 2.275,
      'SD-1': 15.866,
      'SD0 (Median)': 50.0,
      'SD+1': 84.134,
      'SD+2': 97.725,
      'SD+3': 99.865,
    };
    
    testValues.forEach((label, value) {
      double zScore = GrowthDataService.calculateZScore(value, 1.0, 34.4618, 0.03686);
      double percentile = GrowthDataService.zToPercentile(zScore);
      double expected = expectedPercentiles[label]!;
      double error = (percentile - expected).abs();
      
      debugPrint('$label: ${value}cm → Z=${zScore.toStringAsFixed(2)} → ${percentile.toStringAsFixed(2)}% (expected: ${expected.toStringAsFixed(2)}%, error: ${error.toStringAsFixed(3)}%)');
    });
  }
  
  /// Test interpolation accuracy
  static void testInterpolation() {
    debugPrint('\n=== Testing Interpolation ===');
    
    // Create test data points
    // Test interpolation logic (this would require exposing the interpolation method)
    debugPrint('Interpolation test setup complete - would need to expose internal methods for full testing');
  }
  
  /// Run all validation tests
  static void runAllTests() {
    testZScoreCalculation();
    testEdgeCases();
    testWHOAccuracy();
    testInterpolation();
    debugPrint('\n=== Validation Complete ===');
  }
}
