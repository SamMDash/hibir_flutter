import 'dart:math' as math;

// Quick verification of WHO calculations
// Test the key formulas used in the service

void main() {
  // Test 1: WHO LMS Z-score calculation
  // Known values from WHO head circumference boys at birth:
  // L=1, M=34.4618, S=0.03686
  // SD-2 line = 31.921 cm should give Z ≈ -2.0
  
  double measurement = 31.921;
  double l = 1.0;
  double m = 34.4618;
  double s = 0.03686;
  
  // WHO formula: Z = ((X/M)^L - 1) / (L*S)
  double ratio = measurement / m;
  double zScore = (pow(ratio, l) - 1) / (l * s);
  
  print('Test Z-score calculation:');
  print('Measurement: ${measurement}cm');
  print('Expected Z-score: -2.0');
  print('Calculated Z-score: ${zScore.toStringAsFixed(3)}');
  
  // Test 2: Percentile conversion using erf
  // Z = -2.0 should give ≈ 2.275%
  double percentile = 100 * normalCDF(zScore);
  print('Expected percentile: 2.275%');
  print('Calculated percentile: ${percentile.toStringAsFixed(3)}%');
  
  // Test 3: Test other key percentiles
  print('\nTesting key percentiles:');
  print('Z = -3.0 → ${(100 * normalCDF(-3.0)).toStringAsFixed(3)}% (expected: 0.135%)');
  print('Z = -1.0 → ${(100 * normalCDF(-1.0)).toStringAsFixed(3)}% (expected: 15.866%)');
  print('Z = 0.0 → ${(100 * normalCDF(0.0)).toStringAsFixed(3)}% (expected: 50.000%)');
  print('Z = 1.0 → ${(100 * normalCDF(1.0)).toStringAsFixed(3)}% (expected: 84.134%)');
  print('Z = 2.0 → ${(100 * normalCDF(2.0)).toStringAsFixed(3)}% (expected: 97.725%)');
}

double pow(double base, double exponent) {
  return math.pow(base, exponent).toDouble();
}

// Normal CDF using error function
double normalCDF(double z) {
  return 0.5 * (1.0 + erf(z / math.sqrt(2.0)));
}

// Error function approximation
double erf(double x) {
  if (x < 0) return -erf(-x);
  
  const double a1 = 0.254829592;
  const double a2 = -0.284496736;
  const double a3 = 1.421413741;
  const double a4 = -1.453152027;
  const double a5 = 1.061405429;
  const double p = 0.3275911;
  
  double t = 1.0 / (1.0 + p * x);
  double result = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * math.exp(-x * x);
  
  return result;
}
