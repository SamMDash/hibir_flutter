import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/theme.dart';
import '../widgets/hibir_logo.dart';
import '../widgets/specialty_header_banner.dart';
import '../providers/theme_provider.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String email = "HibirSystems@outlook.com";
  static const String telegramUrl = "https://t.me/HibirSystems";
  static const String websiteUrl = "https://www.hibirsystems.tech";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: AppTheme.primaryColor,
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: TextStyle(
              color: cs.onSurface,
              decoration: TextDecoration.none,
              fontFamilyFallback: AppTheme.fontFallback,
            ),
            child: CustomScrollView(
              slivers: [
                const HibirGlassSliverAppBar(
                  title: 'About HIBIR',
                  centerTitle: true,
                  accentColor: AppTheme.primaryColor,
                ),
                const SliverToBoxAdapter(
                  child: SpecialtyHeaderBanner(
                    badge: 'About • Application Info',
                    subtitle: 'Clinical guidance & decision support systems',
                    color: AppTheme.primaryColor,
                    icon: Icons.info_outline_rounded,
                    maxWidth: 960,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLg,
                    AppTheme.spaceSm,
                    AppTheme.spaceLg,
                    AppTheme.spaceXxl,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          children: [
                            const SizedBox(height: AppTheme.spaceSm),
                            HibirGlassSurface(
                              radius: 26,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 28,
                              ),
                              accentColor: AppTheme.primaryColor,
                              child: Column(
                                children: [
                                  HibirLogo(
                                    size: 72,
                                    showText: false,
                                    color: cs.primary,
                                  ),
                                  const SizedBox(height: AppTheme.spaceLg),
                                  Text(
                                    'HIBIR Medical Calculator',
                                    style: theme.textTheme.headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: cs.onSurface,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Clinical tools for healthcare professionals',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cs.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'v1.0.0 • Liquid Glass Edition',
                                      style: AppTheme.monoStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceLg),
                            _buildThemeSwitcher(context),
                            const SizedBox(height: AppTheme.spaceLg),
                            _buildFeedbackSection(context),
                            const SizedBox(height: AppTheme.spaceMd),
                            _buildActionButtons(context),
                            const SizedBox(height: AppTheme.spaceXl),
                            _buildFooter(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSwitcher(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return HibirGlassSurface(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HibirSectionHeader(
            title: 'Theme',
            icon: Icons.palette_outlined,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.wb_sunny_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.nightlight_outlined),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.settings_system_daydream_outlined),
                  label: Text('System'),
                ),
              ],
              selected: {themeProvider.themeMode},
              onSelectionChanged: (Set<ThemeMode> newSelection) {
                if (newSelection.isNotEmpty) {
                  themeProvider.setTheme(newSelection.first);
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Liquid Glass automatically adapts its brightness and refraction to match.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return HibirGlassSurface(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.feedback_outlined,
              color: cs.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTheme.spaceMd),
          Text(
            'We Value Your Feedback',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final actions = [
      {
        'icon': Icons.email_outlined,
        'label': 'Contact Us via Email',
        'color': cs.primary,
        'onPressed': () => _handleEmail(context),
      },
      {
        'icon': Icons.send_rounded,
        'label': 'Join us on Telegram',
        'color': AppTheme.accentTeal,
        'onPressed': () => _handleTelegram(context),
      },
      {
        'icon': Icons.language_rounded,
        'label': 'Visit Our Website',
        'color': AppTheme.infoColor,
        'onPressed': () => _handleWebsite(context),
      },
    ];

    return Column(
      children: actions.map((action) {
        final iconColor = action['color'] as Color;
        final label = action['label'] as String;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: HibirGlassActionButton(
            label: label,
            tooltip: label,
            accentColor: iconColor,
            onPressed: action['onPressed'] as VoidCallback,
            width: double.infinity,
            height: 66,
            icon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      action['icon'] as IconData,
                      color: iconColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.65),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF141E30).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        '© ${DateTime.now().year} Hibir Systems. All rights reserved.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: cs.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<void> _handleEmail(BuildContext context) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    try {
      await launchUrl(emailUri);
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Unable to open email app');
      }
    }
  }

  Future<void> _handleTelegram(BuildContext context) async {
    final Uri telegramUri = Uri.parse(telegramUrl);
    try {
      await launchUrl(telegramUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Unable to open Telegram');
      }
    }
  }

  Future<void> _handleWebsite(BuildContext context) async {
    final Uri websiteUri = Uri.parse(websiteUrl);
    try {
      await launchUrl(websiteUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Unable to open website');
      }
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => HibirGlassDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
