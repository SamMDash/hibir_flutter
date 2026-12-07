import 'package:flutter/material.dart';

/// Centers sliver content and caps its readable width on large viewports.
///
/// Existing vertical padding is preserved. On phones the sliver keeps its
/// original horizontal insets; on tablets/desktops equal side gutters are
/// added until the content reaches [maxContentWidth].
class ResponsiveSliverPadding extends StatelessWidget {
  const ResponsiveSliverPadding({
    super.key,
    required this.padding,
    required this.sliver,
    this.maxContentWidth = 960,
  });

  final EdgeInsetsGeometry padding;
  final Widget sliver;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final base = padding.resolve(Directionality.of(context));
        final availableWidth =
            (constraints.crossAxisExtent - base.horizontal)
                .clamp(0.0, double.infinity)
                .toDouble();
        final extraGutter = availableWidth > maxContentWidth
            ? (availableWidth - maxContentWidth) / 2
            : 0.0;

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(
            base.left + extraGutter,
            base.top,
            base.right + extraGutter,
            base.bottom,
          ),
          sliver: sliver,
        );
      },
    );
  }
}
