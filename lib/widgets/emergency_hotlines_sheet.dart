import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/theme.dart';
import 'hibir_glass_components.dart';

class EmergencyHotlinesSheet extends StatelessWidget {
  const EmergencyHotlinesSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => const EmergencyHotlinesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return HibirGlassSurface(
          padding: EdgeInsets.zero,
          radius: 32,
          clipBehavior: Clip.antiAlias,
          child: DefaultTextStyle(
            style: TextStyle(
              color: colorScheme.onSurface,
              decoration: TextDecoration.none,
              fontFamilyFallback: AppTheme.fontFallback,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Center(
                    child: Container(
                      width: 42,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.errorColor.withValues(alpha: 0.28),
                          ),
                        ),
                        child: const Icon(
                          Icons.emergency_rounded,
                          color: AppTheme.errorColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ethiopian Emergency Directory',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Tap any number to dial immediately',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Keep this Material close control inside the outer glass
                      // sheet; refractive glass controls must not be nested in it.
                      IconButton.filledTonal(
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: theme.dividerTheme.color),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: const [
                      HibirSectionHeader(
                        title: 'National Emergency',
                        icon: Icons.shield_rounded,
                        accentColor: AppTheme.errorColor,
                        padding: EdgeInsets.fromLTRB(4, 8, 4, 8),
                      ),
                      _HotlineTile(
                        name: 'Police Emergency',
                        number: '991',
                        description: 'National police emergency line',
                        icon: Icons.local_police_rounded,
                        color: AppTheme.infoColor,
                      ),
                      _HotlineTile(
                        name: 'Fire Brigade',
                        number: '939',
                        description: 'Fire & rescue emergency',
                        icon: Icons.local_fire_department_rounded,
                        color: Color(0xFFEF4444),
                      ),
                      _HotlineTile(
                        name: 'Ambulance / Medical Emergency',
                        number: '907',
                        description: 'National ambulance service',
                        icon: Icons.local_hospital_rounded,
                        color: Color(0xFFEF4444),
                      ),
                      _HotlineTile(
                        name: 'General Emergency',
                        number: '911',
                        description: 'Combined emergency response',
                        icon: Icons.emergency_rounded,
                        color: Color(0xFFDC2626),
                      ),
                      SizedBox(height: 12),
                      HibirSectionHeader(
                        title: 'Medical & Poison',
                        icon: Icons.local_hospital_rounded,
                        accentColor: AppTheme.warningColor,
                        padding: EdgeInsets.fromLTRB(4, 8, 4, 8),
                      ),
                      _HotlineTile(
                        name: 'Ethiopian Red Cross',
                        number: '8335',
                        description: 'Red Cross Ethiopia emergency line',
                        icon: Icons.medical_services_rounded,
                        color: Color(0xFFDC2626),
                      ),
                      _HotlineTile(
                        name: "St. Paul's Poison Center",
                        number: '+251115530776',
                        description: "St. Paul's Hospital Millennium Medical College",
                        icon: Icons.science_rounded,
                        color: AppTheme.warningColor,
                        displayNumber: '+251 11 553 0776',
                      ),
                      _HotlineTile(
                        name: 'Tikur Anbessa Hospital',
                        number: '+251115513477',
                        description: 'Black Lion Hospital emergency — Addis Ababa',
                        icon: Icons.local_hospital_rounded,
                        color: AppTheme.infoColor,
                        displayNumber: '+251 11 551 3477',
                      ),
                      SizedBox(height: 12),
                      HibirSectionHeader(
                        title: 'Other Useful Numbers',
                        icon: Icons.phone_in_talk_rounded,
                        accentColor: AppTheme.successColor,
                        padding: EdgeInsets.fromLTRB(4, 8, 4, 8),
                      ),
                      _HotlineTile(
                        name: 'EPHI Disease Alert',
                        number: '+251115478600',
                        description:
                            'Ethiopian Public Health Institute — disease outbreak reporting',
                        icon: Icons.coronavirus_rounded,
                        color: AppTheme.warningColor,
                        displayNumber: '+251 11 547 8600',
                      ),
                      _HotlineTile(
                        name: 'Ministry of Health Hotline',
                        number: '8335',
                        description: 'MOH public health information & referrals',
                        icon: Icons.health_and_safety_rounded,
                        color: AppTheme.successColor,
                      ),
                      _HotlineTile(
                        name: 'Menelik II Hospital',
                        number: '+251111238000',
                        description: 'Emergency & specialist referrals — Addis Ababa',
                        icon: Icons.local_hospital_rounded,
                        color: AppTheme.infoColor,
                        displayNumber: '+251 11 123 8000',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HotlineTile extends StatelessWidget {
  final String name;
  final String number;
  final String description;
  final IconData icon;
  final Color color;
  final String? displayNumber;

  const _HotlineTile({
    required this.name,
    required this.number,
    required this.description,
    required this.icon,
    required this.color,
    this.displayNumber,
  });

  Future<void> _dial(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch dialer for $number'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF141E30).withValues(alpha: 0.84)
              : Colors.white.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.95),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _dial(context),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: color.withValues(alpha: isDark ? 0.34 : 0.22),
                      ),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        displayNumber ?? number,
                        style: AppTheme.monoStyle(
                          fontSize: displayNumber != null ? 11.5 : 14,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.call_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Call',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
