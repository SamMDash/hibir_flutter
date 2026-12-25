import 'package:flutter/material.dart';
import '../constants/theme.dart';
import 'hibir_glass_components.dart';

/// A modern, responsive Liquid Glass header banner for primary hubs,
/// specialty pages, and calculator screens.
///
/// Uses a clean icon + label pill (stripping legacy decorative emojis when
/// rendered) over a real refractive [HibirGlassSurface] tinted subtly with the
/// specialty accent color.
class SpecialtyHeaderBanner extends StatelessWidget {
  const SpecialtyHeaderBanner({
    super.key,
    required this.badge,
    required this.subtitle,
    required this.color,
    this.icon,
    this.padding = const EdgeInsets.fromLTRB(
      AppTheme.spaceLg,
      AppTheme.spaceSm,
      AppTheme.spaceLg,
      AppTheme.spaceSm,
    ),
    this.maxWidth,
    this.trailing,
  });

  /// Category or hub pill label.
  final String badge;

  /// Clinical scope subtitle.
  final String subtitle;

  /// Primary specialty/accent color used to tint the glass edge and icon badge.
  final Color color;

  /// Optional explicit icon; inferred gracefully from [badge] when omitted.
  final IconData? icon;

  /// Exterior padding around the banner card.
  final EdgeInsetsGeometry padding;

  /// Optional maximum readable width on wide desktop/tablet viewports.
  final double? maxWidth;

  /// Optional trailing stat or quick badge inside the banner.
  final Widget? trailing;

  IconData _resolveIcon() {
    if (icon != null) return icon!;
    final lower = badge.toLowerCase();
    if (lower.contains('favorite') || lower.contains('bedside')) {
      return Icons.auto_awesome_rounded;
    }
    if (lower.contains('obgyn') || lower.contains('obstetric')) {
      return Icons.pregnant_woman_rounded;
    }
    if (lower.contains('pediatric') || lower.contains('growth')) {
      return Icons.child_care_rounded;
    }
    if (lower.contains('surgery') || lower.contains('trauma')) {
      return Icons.healing_rounded;
    }
    if (lower.contains('medicine')) {
      return Icons.medical_services_rounded;
    }
    if (lower.contains('protocol') || lower.contains('reference') || lower.contains('stg')) {
      return Icons.menu_book_rounded;
    }
    if (lower.contains('drug') || lower.contains('formulary') || lower.contains('efda')) {
      return Icons.medication_rounded;
    }
    if (lower.contains('lab')) {
      return Icons.science_rounded;
    }
    if (lower.contains('history')) {
      return Icons.history_rounded;
    }
    if (lower.contains('about')) {
      return Icons.info_outline_rounded;
    }
    if (lower.contains('content')) {
      return Icons.verified_user_outlined;
    }
    if (lower.contains('patient') || lower.contains('ward') || lower.contains('ehr')) {
      return Icons.people_outline_rounded;
    }
    return Icons.local_hospital_rounded;
  }

  /// Removes leading emoji/symbol clusters from legacy badge strings so the
  /// banner consistently pairs crisp vector icons with clean typography.
  String _cleanBadge(String raw) {
    final cleaned = raw.replaceAll(
      RegExp(
        r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]',
        unicode: true,
      ),
      '',
    );
    return cleaned.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final displayBadge = _cleanBadge(badge);

    Widget card = HibirGlassSurface(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      radius: 24,
      accentColor: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.24 : 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: color.withValues(alpha: isDark ? 0.35 : 0.22),
              ),
            ),
            child: Icon(_resolveIcon(), color: color, size: 22),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayBadge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Color.lerp(color, Colors.white, 0.28) : color,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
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
          if (trailing != null) ...[
            const SizedBox(width: AppTheme.spaceSm),
            trailing!,
          ],
        ],
      ),
    );

    if (maxWidth != null) {
      card = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: card,
        ),
      );
    }

    return Padding(padding: padding, child: card);
  }
}
