import 'package:flutter/material.dart';

/// Semantic design tokens for HIBIR's Liquid Glass layer.
///
/// Glass is reserved for transient interface chrome (navigation, floating
/// controls and overlays). Clinical information, calculator inputs and
/// calculation results should remain solid and high-contrast.
@immutable
class HibirGlassTheme extends ThemeExtension<HibirGlassTheme> {
  const HibirGlassTheme({
    required this.surfaceTint,
    required this.edgeHighlight,
    required this.innerHighlight,
    required this.shadow,
    required this.blurSigma,
    required this.strongBlurSigma,
    required this.chromeRadius,
    required this.controlRadius,
    required this.minimumTapTarget,
    required this.motionDuration,
  });

  /// A neutral material tint; never a decorative gradient.
  final Color surfaceTint;
  final Color edgeHighlight;
  final Color innerHighlight;
  final Color shadow;
  final double blurSigma;
  final double strongBlurSigma;
  final double chromeRadius;
  final double controlRadius;
  final double minimumTapTarget;
  final Duration motionDuration;

  static const light = HibirGlassTheme(
    surfaceTint: Color(0xD9FFFFFF),
    edgeHighlight: Color(0xB3FFFFFF),
    innerHighlight: Color(0x66FFFFFF),
    shadow: Color(0x26000000),
    blurSigma: 18,
    strongBlurSigma: 24,
    chromeRadius: 30,
    controlRadius: 22,
    minimumTapTarget: 48,
    motionDuration: Duration(milliseconds: 320),
  );

  static const dark = HibirGlassTheme(
    surfaceTint: Color(0xA61B2430),
    edgeHighlight: Color(0x4DFFFFFF),
    innerHighlight: Color(0x26FFFFFF),
    shadow: Color(0x52000000),
    blurSigma: 20,
    strongBlurSigma: 26,
    chromeRadius: 30,
    controlRadius: 22,
    minimumTapTarget: 48,
    motionDuration: Duration(milliseconds: 320),
  );

  @override
  HibirGlassTheme copyWith({
    Color? surfaceTint,
    Color? edgeHighlight,
    Color? innerHighlight,
    Color? shadow,
    double? blurSigma,
    double? strongBlurSigma,
    double? chromeRadius,
    double? controlRadius,
    double? minimumTapTarget,
    Duration? motionDuration,
  }) {
    return HibirGlassTheme(
      surfaceTint: surfaceTint ?? this.surfaceTint,
      edgeHighlight: edgeHighlight ?? this.edgeHighlight,
      innerHighlight: innerHighlight ?? this.innerHighlight,
      shadow: shadow ?? this.shadow,
      blurSigma: blurSigma ?? this.blurSigma,
      strongBlurSigma: strongBlurSigma ?? this.strongBlurSigma,
      chromeRadius: chromeRadius ?? this.chromeRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      minimumTapTarget: minimumTapTarget ?? this.minimumTapTarget,
      motionDuration: motionDuration ?? this.motionDuration,
    );
  }

  @override
  HibirGlassTheme lerp(ThemeExtension<HibirGlassTheme>? other, double t) {
    if (other is! HibirGlassTheme) return this;
    return HibirGlassTheme(
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      edgeHighlight: Color.lerp(edgeHighlight, other.edgeHighlight, t)!,
      innerHighlight: Color.lerp(innerHighlight, other.innerHighlight, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      blurSigma: _lerp(blurSigma, other.blurSigma, t),
      strongBlurSigma: _lerp(strongBlurSigma, other.strongBlurSigma, t),
      chromeRadius: _lerp(chromeRadius, other.chromeRadius, t),
      controlRadius: _lerp(controlRadius, other.controlRadius, t),
      minimumTapTarget:
          _lerp(minimumTapTarget, other.minimumTapTarget, t),
      motionDuration: Duration(
        milliseconds: (motionDuration.inMilliseconds +
                (other.motionDuration.inMilliseconds -
                        motionDuration.inMilliseconds) *
                    t)
            .round(),
      ),
    );
  }
}


double _lerp(double a, double b, double t) => a + (b - a) * t;
