import 'package:flutter/material.dart';

import '../constants/theme.dart';
import 'hibir_glass_components.dart';

/// Unified, high-contrast clinical catalog card used across Favorites,
/// specialty hubs, growth assessment, and protocol discovery.
class ClinicalCalculatorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const ClinicalCalculatorCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accentColor,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final highContrast = MediaQuery.maybeOf(context)?.highContrast ?? false;

    final lowerBadge = badge.toLowerCase();
    final isAlert = lowerBadge.contains('alert') ||
        lowerBadge.contains('emergency') ||
        lowerBadge.contains('critical');
    final effectiveAccent = isAlert ? AppTheme.errorColor : cs.primary;

    final cardColor = highContrast
        ? cs.surfaceContainerHighest
        : (isDark
              ? const Color(0xFF131C2E).withValues(alpha: 0.92)
              : Colors.white.withValues(alpha: 0.94));
    final borderColor = highContrast
        ? cs.outline
        : (isDark
              ? Colors.white.withValues(alpha: 0.09)
              : cs.outlineVariant.withValues(alpha: 0.55));
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.04);

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: highContrast ? 1.5 : 1.0,
            ),
            boxShadow: highContrast
                ? null
                : [
                    BoxShadow(
                      color: shadowColor,
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                      spreadRadius: -3,
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              splashColor: effectiveAccent.withValues(alpha: 0.08),
              highlightColor: effectiveAccent.withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _IconBadge(icon: icon, color: effectiveAccent),
                    const SizedBox(width: AppTheme.spaceLg),
                    Expanded(
                      child: _CardContent(
                        title: title,
                        subtitle: subtitle,
                        badge: badge,
                        accentColor: effectiveAccent,
                        theme: theme,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceSm),
                    _CardActions(
                      isFavorite: isFavorite,
                      onFavoriteToggle: onFavoriteToggle,
                      colorScheme: cs,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.34 : 0.20),
        ),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _CardContent extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final Color accentColor;
  final ThemeData theme;

  const _CardContent({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accentColor,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final badgeFg = isDark
        ? Color.lerp(accentColor, Colors.white, 0.32)!
        : accentColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.26,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.38,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isDark ? 0.18 : 0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badge,
            style: theme.textTheme.labelSmall?.copyWith(
              color: badgeFg,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _CardActions extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final ColorScheme colorScheme;

  const _CardActions({
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onFavoriteToggle != null) ...[
          HibirGlassActionButton(
            label: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isFavorite
                  ? AppTheme.warningColor
                  : colorScheme.onSurfaceVariant,
            ),
            accentColor: isFavorite ? AppTheme.warningColor : null,
            isActive: isFavorite,
            width: 48,
            height: 48,
            iconSize: 21,
            onPressed: onFavoriteToggle,
          ),
          const SizedBox(width: 4),
        ],
        Icon(
          Icons.chevron_right_rounded,
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
          size: 22,
        ),
      ],
    );
  }
}
