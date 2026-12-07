import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/glass_theme_extension.dart';
import 'package:hibir/constants/theme.dart';

void main() {
  group('HIBIR Liquid Glass theme contract', () {
    test('light and dark themes expose distinct semantic glass materials', () {
      final light = AppTheme.lightTheme.extension<HibirGlassTheme>();
      final dark = AppTheme.darkTheme.extension<HibirGlassTheme>();

      expect(light, isNotNull);
      expect(dark, isNotNull);
      expect(light!.surfaceTint, isNot(dark!.surfaceTint));
      expect(light.blurSigma, greaterThan(0));
      expect(dark.blurSigma, greaterThan(0));
    });

    test('glass chrome tokens preserve accessible control sizing', () {
      for (final glass in [HibirGlassTheme.light, HibirGlassTheme.dark]) {
        expect(glass.minimumTapTarget, greaterThanOrEqualTo(44));
        expect(glass.chromeRadius, greaterThan(glass.controlRadius));
        expect(glass.strongBlurSigma, greaterThanOrEqualTo(glass.blurSigma));
        expect(glass.motionDuration.inMilliseconds, inInclusiveRange(180, 450));
      }
    });

    test('theme extension interpolates continuously between appearances', () {
      final midpoint = HibirGlassTheme.light.lerp(HibirGlassTheme.dark, 0.5);

      expect(midpoint, isA<HibirGlassTheme>());
      expect(midpoint.blurSigma, closeTo(4.5, 0.001));
      expect(midpoint.chromeRadius, 30);
    });

    test('copyWith changes only the requested token', () {
      final changed = HibirGlassTheme.light.copyWith(blurSigma: 12);

      expect(changed.blurSigma, 12);
      expect(changed.surfaceTint, HibirGlassTheme.light.surfaceTint);
      expect(changed.motionDuration, HibirGlassTheme.light.motionDuration);
    });
  });
}
