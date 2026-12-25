import 'package:flutter/material.dart';

/// Semantic design tokens for HIBIR's unified Liquid Glass design system.
///
/// Mirrors the real shader-backed Liquid Glass configuration used by the
/// floating bottom navigation bar (`GlassTabBar.bottom`) so every app bar,
/// floating control, header banner, sheet, dialog, and ambient glass surface
/// shares one unmistakable, luminous material language across the whole app.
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
    this.thickness = 20.0,
    this.lightIntensity = 1.15,
    this.ambientStrength = 0.22,
    this.refractiveIndex = 1.24,
    this.saturation = 1.35,
    this.chromaticAberration = 0.035,
    this.ambientPrimaryWash = const Color(0x1E1976D2),
    this.ambientSecondaryWash = const Color(0x1814B8A6),
    this.ambientTertiaryWash = const Color(0x146366F1),
  });

  /// A calm, neutral-cool material tint matching iOS 26 Liquid Glass.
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

  /// Real optical parameters consumed by `liquid_glass_widgets`'s shaders.
  final double thickness;
  final double lightIntensity;
  final double ambientStrength;
  final double refractiveIndex;
  final double saturation;
  final double chromaticAberration;

  /// Atmospheric canvas washes that sit behind Liquid Glass chrome so
  /// refraction, specular edges, and lens magnification read clearly without
  /// reducing text contrast on clinical content.
  final Color ambientPrimaryWash;
  final Color ambientSecondaryWash;
  final Color ambientTertiaryWash;

  static const light = HibirGlassTheme(
    surfaceTint: Color(0x28EEF4FF),
    edgeHighlight: Color(0xD9FFFFFF),
    innerHighlight: Color(0x80FFFFFF),
    shadow: Color(0x220F172A),
    blurSigma: 5,
    strongBlurSigma: 10,
    chromeRadius: 30,
    controlRadius: 22,
    minimumTapTarget: 48,
    motionDuration: Duration(milliseconds: 300),
    thickness: 22.0,
    lightIntensity: 1.2,
    ambientStrength: 0.24,
    refractiveIndex: 1.24,
    saturation: 1.38,
    chromaticAberration: 0.035,
    ambientPrimaryWash: Color(0x221976D2),
    ambientSecondaryWash: Color(0x1C0D9488),
    ambientTertiaryWash: Color(0x166366F1),
  );

  static const dark = HibirGlassTheme(
    surfaceTint: Color(0x1CFFFFFF),
    edgeHighlight: Color(0x5CE2E8F0),
    innerHighlight: Color(0x2EFFFFFF),
    shadow: Color(0x66000000),
    blurSigma: 4,
    strongBlurSigma: 9,
    chromeRadius: 30,
    controlRadius: 22,
    minimumTapTarget: 48,
    motionDuration: Duration(milliseconds: 300),
    thickness: 18.0,
    lightIntensity: 1.0,
    ambientStrength: 0.12,
    refractiveIndex: 1.24,
    saturation: 1.32,
    chromaticAberration: 0.025,
    ambientPrimaryWash: Color(0x2E2563EB),
    ambientSecondaryWash: Color(0x240D9488),
    ambientTertiaryWash: Color(0x207C3AED),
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
    double? thickness,
    double? lightIntensity,
    double? ambientStrength,
    double? refractiveIndex,
    double? saturation,
    double? chromaticAberration,
    Color? ambientPrimaryWash,
    Color? ambientSecondaryWash,
    Color? ambientTertiaryWash,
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
      thickness: thickness ?? this.thickness,
      lightIntensity: lightIntensity ?? this.lightIntensity,
      ambientStrength: ambientStrength ?? this.ambientStrength,
      refractiveIndex: refractiveIndex ?? this.refractiveIndex,
      saturation: saturation ?? this.saturation,
      chromaticAberration: chromaticAberration ?? this.chromaticAberration,
      ambientPrimaryWash: ambientPrimaryWash ?? this.ambientPrimaryWash,
      ambientSecondaryWash: ambientSecondaryWash ?? this.ambientSecondaryWash,
      ambientTertiaryWash: ambientTertiaryWash ?? this.ambientTertiaryWash,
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
      minimumTapTarget: _lerp(minimumTapTarget, other.minimumTapTarget, t),
      motionDuration: Duration(
        milliseconds:
            (motionDuration.inMilliseconds +
                    (other.motionDuration.inMilliseconds -
                            motionDuration.inMilliseconds) *
                        t)
                .round(),
      ),
      thickness: _lerp(thickness, other.thickness, t),
      lightIntensity: _lerp(lightIntensity, other.lightIntensity, t),
      ambientStrength: _lerp(ambientStrength, other.ambientStrength, t),
      refractiveIndex: _lerp(refractiveIndex, other.refractiveIndex, t),
      saturation: _lerp(saturation, other.saturation, t),
      chromaticAberration:
          _lerp(chromaticAberration, other.chromaticAberration, t),
      ambientPrimaryWash:
          Color.lerp(ambientPrimaryWash, other.ambientPrimaryWash, t)!,
      ambientSecondaryWash:
          Color.lerp(ambientSecondaryWash, other.ambientSecondaryWash, t)!,
      ambientTertiaryWash:
          Color.lerp(ambientTertiaryWash, other.ambientTertiaryWash, t)!,
    );
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
