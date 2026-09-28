import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/theme.dart';

/// Ethiopian emergency hotlines bottom sheet with one-tap phone dialing.
///
/// Covers national, medical, and Addis Ababa-specific emergency numbers.
class EmergencyHotlinesSheet extends StatelessWidget {
  const EmergencyHotlinesSheet({super.key});

  /// Show the sheet from anywhere with a [BuildContext].
  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const EmergencyHotlinesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            // Handle bar
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: AppTheme.errorColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ethiopian Emergency Directory',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Tap any number to dial',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Hotlines list
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: const [
                  _SectionHeader('🇪🇹 National Emergency'),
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
                  SizedBox(height: 8),
                  _SectionHeader('🏥 Medical & Poison'),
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
                  SizedBox(height: 8),
                  _SectionHeader('📞 Other Useful Numbers'),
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
        );
      },
    );
  }
}

// ============================================================================
// Section header
// ============================================================================

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

// ============================================================================
// Hotline tile
// ============================================================================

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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => _dial(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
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

              // Phone number + call button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    displayNumber ?? number,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.call_rounded,
                            size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        const Text(
                          'Call',
                          style: TextStyle(
                            fontSize: 11,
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
    );
  }
}
