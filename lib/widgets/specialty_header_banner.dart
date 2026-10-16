import 'package:flutter/material.dart';
import '../constants/theme.dart';

/// A modern, responsive header card for main specialty and reference pages.
///
/// Cleanly presents the specialty badge and descriptive subtitle without
/// overlapping app bar action icons or leading navigation controls.
class SpecialtyHeaderBanner extends StatelessWidget {
  const SpecialtyHeaderBanner({
    super.key,
    required this.badge,
    required this.subtitle,
    required this.color,
    this.padding = const EdgeInsets.fromLTRB(
      AppTheme.spaceLg,
      AppTheme.spaceSm,
      AppTheme.spaceLg,
      AppTheme.spaceXs,
    ),
  });

  /// Category or hub pill label, e.g. "🤰 Specialty Hub • Obstetrics & Gynecology"
  final String badge;

  /// Clinical scope subtitle, e.g. "Clinical Calculators, Protocols & Ethiopian Calendar Dating"
  final String subtitle;

  /// Primary specialty/accent color used to tint the card and badge
  final Color color;

  /// Exterior padding around the banner card
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: padding,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMd,
          vertical: AppTheme.spaceMd,
        ),
        decoration: BoxDecoration(
          color: isDark ? color.withAlpha(25) : color.withAlpha(16),
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: color.withAlpha(isDark ? 55 : 35),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceMd,
                vertical: AppTheme.spaceXs,
              ),
              decoration: BoxDecoration(
                color: color.withAlpha(isDark ? 50 : 28),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Text(
                badge,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

