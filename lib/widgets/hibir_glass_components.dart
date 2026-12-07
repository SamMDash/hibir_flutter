import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../constants/glass_theme_extension.dart';

/// A standalone Liquid Glass surface for floating, non-interactive chrome.
///
/// Use this for small floating tool groups and chrome surfaces only. Do not
/// wrap GlassButton, GlassIconButton, GlassTabBar or other interactive glass
/// controls in this widget: those controls own their optical surface.
class HibirGlassSurface extends StatelessWidget {
  const HibirGlassSurface({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.radius,
    this.alignment,
    this.clipBehavior = Clip.none,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? radius;
  final AlignmentGeometry? alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<HibirGlassTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? HibirGlassTheme.dark
            : HibirGlassTheme.light);

    return GlassContainer(
      useOwnLayer: true,
      shape: LiquidRoundedSuperellipse(
        borderRadius: radius ?? glass.chromeRadius,
      ),
      padding: padding,
      margin: margin,
      alignment: alignment,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

/// A standalone liquid-glass action. The package owns its refraction,
/// specular lighting, touch physics, focus and semantic behavior.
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
  });

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final double width;
  final double height;
  final double iconSize;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<HibirGlassTheme>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? HibirGlassTheme.dark
            : HibirGlassTheme.light);
    final cs = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      enabled: enabled && onPressed != null,
      label: tooltip ?? label,
      child: GlassButton.custom(
        onTap: onPressed ?? () {},
        label: tooltip ?? label,
        width: width < glass.minimumTapTarget ? glass.minimumTapTarget : width,
        height:
            height < glass.minimumTapTarget ? glass.minimumTapTarget : height,
        shape: LiquidRoundedSuperellipse(
          borderRadius: glass.controlRadius,
        ),
        enabled: enabled && onPressed != null,
        stretch: 0.12,
        child: IconTheme(
          data: IconThemeData(color: cs.onSurface, size: iconSize),
          child: icon,
        ),
      ),
    );
  }
}


/// A reusable dialog whose outer chrome is rendered by the Liquid Glass
/// package. Dialog content and actions remain ordinary, readable Material UI.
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
        radius: 24,
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle(
              style: theme.textTheme.titleLarge ??
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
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
