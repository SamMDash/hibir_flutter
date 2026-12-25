import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../constants/glass_theme_extension.dart';
import '../constants/theme.dart';

/// Resolves the active [HibirGlassTheme] safely even in isolated widget tests
/// where only a default `MaterialApp` theme is provided.
HibirGlassTheme resolveGlassTheme(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<HibirGlassTheme>() ??
      (theme.brightness == Brightness.dark
          ? HibirGlassTheme.dark
          : HibirGlassTheme.light);
}

/// Calm, atmospheric clinical backdrop placed behind Liquid Glass chrome.
///
/// Real refractive shaders (like `GlassTabBar.bottom`, `GlassContainer`, and
/// `GlassButton`) need subtle tonal depth behind them to refract, bend light,
/// and reveal their specular rim. Falls back to solid `colorScheme.surface`
/// when `highContrast` is enabled.
class HibirAmbientBackground extends StatelessWidget {
  const HibirAmbientBackground({
    super.key,
    required this.child,
    this.accentColor,
  });

  final Widget child;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glass = resolveGlassTheme(context);
    final isDark = theme.brightness == Brightness.dark;
    final highContrast = MediaQuery.maybeOf(context)?.highContrast ?? false;

    if (highContrast) {
      return ColoredBox(color: cs.surface, child: child);
    }

    final baseTop = isDark
        ? Color.alphaBlend(
            glass.ambientPrimaryWash.withValues(alpha: 0.22),
            const Color(0xFF0A101D),
          )
        : Color.alphaBlend(
            glass.ambientPrimaryWash.withValues(alpha: 0.14),
            const Color(0xFFF3F7FC),
          );
    final baseBottom = isDark
        ? const Color(0xFF0B1220)
        : const Color(0xFFEEF3F9);
    final primaryOrb = (accentColor ?? cs.primary).withValues(
      alpha: isDark ? 0.22 : 0.16,
    );
    final secondaryOrb = AppTheme.accentTeal.withValues(
      alpha: isDark ? 0.14 : 0.11,
    );
    final tertiaryOrb = glass.ambientTertiaryWash.withValues(
      alpha: isDark ? 0.16 : 0.10,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [baseTop, cs.surface, baseBottom],
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.85, -0.82),
                    radius: 1.05,
                    colors: [primaryOrb, primaryOrb.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.92, -0.25),
                    radius: 0.95,
                    colors: [secondaryOrb, secondaryOrb.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.15, 0.95),
                    radius: 1.15,
                    colors: [tertiaryOrb, tertiaryOrb.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A standalone Liquid Glass surface powered directly by `liquid_glass_widgets`
/// using the same real shader refraction language as the floating bottom tab bar.
///
/// Do not nest interactive refractive glass controls (`HibirGlassActionButton`,
/// `GlassButton`, `GlassTabBar`) inside this widget: those controls own their
/// own optical surface.
class HibirGlassSurface extends StatelessWidget {
  const HibirGlassSurface({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.radius,
    this.alignment,
    this.clipBehavior = Clip.none,
    this.accentColor,
    this.quality,
    this.borderWidth = 1.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final AlignmentGeometry? alignment;
  final Clip clipBehavior;
  final Color? accentColor;
  final GlassQuality? quality;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final glass = resolveGlassTheme(context);
    final mediaQuery = MediaQuery.maybeOf(context);
    final effectiveRadius = radius ?? glass.chromeRadius;

    if (mediaQuery?.highContrast ?? false) {
      return TickerMode(
        enabled: !(mediaQuery?.disableAnimations ?? false),
        child: Container(
          margin: margin,
          padding: padding,
          alignment: alignment,
          clipBehavior: clipBehavior,
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: Border.all(color: cs.outline, width: 1.5),
          ),
          child: child,
        ),
      );
    }

    final tintColor = accentColor != null
        ? Color.alphaBlend(
            accentColor!.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.14 : 0.08,
            ),
            glass.surfaceTint,
          )
        : glass.surfaceTint;

    final edgeColor = accentColor != null
        ? Color.lerp(glass.edgeHighlight, accentColor, 0.25)!
        : glass.edgeHighlight;

    return TickerMode(
      enabled: !(mediaQuery?.disableAnimations ?? false),
      child: GlassContainer(
        useOwnLayer: true,
        quality: quality,
        shape: LiquidRoundedSuperellipse(borderRadius: effectiveRadius),
        settings: LiquidGlassSettings(
          glassColor: tintColor,
          blur: glass.blurSigma,
          thickness: glass.thickness,
          lightIntensity: glass.lightIntensity,
          ambientStrength: glass.ambientStrength,
          refractiveIndex: glass.refractiveIndex,
          saturation: glass.saturation,
          chromaticAberration: glass.chromaticAberration,
        ),
        padding: EdgeInsets.zero,
        margin: margin,
        alignment: alignment,
        clipBehavior: clipBehavior,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: Border.all(
              color: edgeColor.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.26 : 0.65,
              ),
              width: borderWidth,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A standalone liquid-glass action control with real refraction, specular
/// edge lighting, jelly touch physics, focus, and accessible semantics.
class HibirGlassActionButton extends StatelessWidget {
  const HibirGlassActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
    this.width = 52,
    this.height = 52,
    this.iconSize = 22,
    this.tooltip,
    this.enabled = true,
    this.accentColor,
    this.isActive = false,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final double width;
  final double height;
  final double iconSize;
  final String? tooltip;
  final bool enabled;
  final Color? accentColor;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = resolveGlassTheme(context);
    final cs = theme.colorScheme;
    final mediaQuery = MediaQuery.maybeOf(context);

    final effectiveWidth =
        width < glass.minimumTapTarget ? glass.minimumTapTarget : width;
    final effectiveHeight =
        height < glass.minimumTapTarget ? glass.minimumTapTarget : height;
    final isEnabled = enabled && onPressed != null;
    final activeAccent = accentColor ?? cs.primary;
    final fgColor = isActive
        ? activeAccent
        : (isEnabled ? cs.onSurface : cs.onSurface.withValues(alpha: 0.42));

    final Widget control = (mediaQuery?.highContrast ?? false)
        ? SizedBox(
            width: effectiveWidth,
            height: effectiveHeight,
            child: FilledButton(
              onPressed: isEnabled ? onPressed : null,
              style: FilledButton.styleFrom(
                minimumSize: Size(effectiveWidth, effectiveHeight),
                fixedSize: Size(effectiveWidth, effectiveHeight),
                padding: EdgeInsets.zero,
                backgroundColor:
                    isActive ? activeAccent.withValues(alpha: 0.18) : cs.primaryContainer,
                foregroundColor: isActive ? activeAccent : cs.onPrimaryContainer,
                disabledBackgroundColor: cs.surfaceContainerHighest,
                disabledForegroundColor: cs.onSurface.withValues(alpha: 0.38),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(glass.controlRadius),
                  side: BorderSide(color: cs.outline, width: 1.5),
                ),
              ),
              child: IconTheme(
                data: IconThemeData(color: fgColor, size: iconSize),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: fgColor),
                  child: icon,
                ),
              ),
            ),
          )
        : GlassButton.custom(
            onTap: onPressed ?? () {},
            label: tooltip ?? label,
            width: effectiveWidth,
            height: effectiveHeight,
            shape: LiquidRoundedSuperellipse(
              borderRadius: glass.controlRadius,
            ),
            enabled: isEnabled,
            stretch: 0.12,
            settings: isActive || accentColor != null
                ? LiquidGlassSettings(
                    glassColor: activeAccent.withValues(
                      alpha: isActive
                          ? (theme.brightness == Brightness.dark ? 0.28 : 0.18)
                          : (theme.brightness == Brightness.dark ? 0.14 : 0.08),
                    ),
                    blur: glass.blurSigma,
                    thickness: glass.thickness,
                    lightIntensity: glass.lightIntensity,
                    ambientStrength: glass.ambientStrength,
                    refractiveIndex: glass.refractiveIndex,
                    saturation: glass.saturation,
                    chromaticAberration: glass.chromaticAberration,
                  )
                : null,
            child: IconTheme(
              data: IconThemeData(color: fgColor, size: iconSize),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: fgColor),
                child: icon,
              ),
            ),
          );

    return TickerMode(
      enabled: !(mediaQuery?.disableAnimations ?? false),
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: tooltip ?? label,
        child: Tooltip(
          message: tooltip ?? label,
          child: control,
        ),
      ),
    );
  }
}

/// Reusable floating Liquid Glass `SliverAppBar` that gives every screen in
/// HIBIR the exact same cohesive, luminous top chrome.
class HibirGlassSliverAppBar extends StatelessWidget {
  const HibirGlassSliverAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.leading,
    this.bottom,
    this.expandedHeight,
    this.accentColor,
    this.centerTitle = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final double? expandedHeight;
  final Color? accentColor;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SliverAppBar(
      pinned: true,
      expandedHeight: expandedHeight,
      centerTitle: centerTitle,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: cs.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: leading,
      actions: actions,
      bottom: bottom,
      flexibleSpace: HibirGlassSurface(
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(10, 6, 10, 4),
        radius: AppTheme.radiusXl,
        accentColor: accentColor,
        child: const SizedBox.expand(),
      ),
      title: subtitle == null
          ? Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : Column(
              crossAxisAlignment: centerTitle
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
    );
  }
}

/// Consistent section heading with a tinted icon chip, tracked label, and
/// optional trailing widget/action.
class HibirSectionHeader extends StatelessWidget {
  const HibirSectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.accentColor,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
  });

  final String title;
  final IconData? icon;
  final Color? accentColor;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = accentColor ?? cs.primary;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.22 : 0.12,
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
                letterSpacing: 0.1,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Consistent empty/error state panel styled with real Liquid Glass.
class HibirGlassEmptyState extends StatelessWidget {
  const HibirGlassEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.accentColor,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = accentColor ?? cs.primary;

    return HibirGlassSurface(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.2 : 0.1,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}

/// A reusable dialog whose outer chrome is rendered by the Liquid Glass
/// renderer. Dialog content and actions remain ordinary, readable Material UI.
class HibirGlassDialog extends StatelessWidget {
  const HibirGlassDialog({
    required this.title,
    required this.content,
    super.key,
    this.actions = const [],
    this.insetPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final EdgeInsets insetPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: HibirGlassSurface(
        padding: const EdgeInsets.all(24),
        radius: 28,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle(
              style: theme.textTheme.titleLarge ??
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              child: title,
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.65,
              ),
              child: content,
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
