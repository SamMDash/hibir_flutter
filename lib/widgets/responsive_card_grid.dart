import 'package:flutter/material.dart';

/// A centered, width-constrained card layout for primary clinical catalogs.
///
/// It keeps a single readable column on phones and moves to two columns on
/// tablet/desktop widths without changing the card content or clinical data.
class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.maxContentWidth = 1160,
    this.twoColumnBreakpoint = 720,
    this.spacing = 12,
    this.runSpacing = 12,
  });

  final List<Widget> children;
  final double maxContentWidth;
  final double twoColumnBreakpoint;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final contentWidth =
            availableWidth.clamp(0.0, maxContentWidth).toDouble();
        final columns = contentWidth >= twoColumnBreakpoint ? 2 : 1;
        final cardWidth = columns == 1
            ? contentWidth
            : (contentWidth - spacing) / columns;

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              children: [
                for (var index = 0; index < children.length; index++)
                  SizedBox(
                    key: ValueKey('responsive-card-$index'),
                    width: cardWidth,
                    child: children[index],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
