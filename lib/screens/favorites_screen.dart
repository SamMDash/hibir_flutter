import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../services/favorites_service.dart';
import '../data/calculator_registry.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';
import '../widgets/responsive_card_grid.dart';
import '../widgets/specialty_header_banner.dart';
import '../widgets/hibir_glass_components.dart';
import 'formulary/drug_formulary_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    const primaryColor = AppTheme.primaryColor;

    return GlassScaffold(
      backgroundColor: Colors.transparent,
      body: HibirAmbientBackground(
        accentColor: primaryColor,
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
                HibirGlassSliverAppBar(
                  title: 'HIBIR Medical',
                  centerTitle: true,
                  accentColor: primaryColor,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search_rounded),
                      tooltip: 'Universal Clinical Search',
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: UniversalSearchDelegate(context),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_month_outlined),
                      tooltip: 'Dual-Calendar Converter',
                      onPressed: () => CalendarConverterSheet.show(context),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
                const SliverToBoxAdapter(
                  child: SpecialtyHeaderBanner(
                    badge: 'Bedside Hub • Favorites & Quick Tools',
                    subtitle:
                        'Fast access to clinical calculators, formulary & Ethiopian STG protocols',
                    color: primaryColor,
                    icon: Icons.auto_awesome_rounded,
                    maxWidth: 1160,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLg,
                    AppTheme.spaceSm,
                    AppTheme.spaceLg,
                    124,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ── Universal Search Bar ──────────────────────
                            HibirGlassActionButton(
                              label:
                                  'Search calculators, protocols and medicines',
                              tooltip: 'Universal clinical search',
                              onPressed: () => showSearch(
                                context: context,
                                delegate: UniversalSearchDelegate(context),
                              ),
                              width: double.infinity,
                              height: 56,
                              icon: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search_rounded,
                                      color: cs.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Search 24 calculators, 26 STG protocols, 50 drugs…',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // ── Quick Bedside Tool Cards ──────────────────
                            Row(
                              children: [
                                Expanded(
                                  child: _QuickToolCard(
                                    title: 'Dual Calendar',
                                    subtitle: 'Ethiopian ↔ Gregorian',
                                    icon: Icons.calendar_month_rounded,
                                    color: AppTheme.primaryColor,
                                    onTap: () =>
                                        CalendarConverterSheet.show(context),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _QuickToolCard(
                                    title: 'Drug Formulary',
                                    subtitle: 'EFDA 50+ medicines',
                                    icon: Icons.medication_rounded,
                                    color: AppTheme.pediatricsColor,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const DrugFormularyScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 22),

                            // ── Favorites Section Header ──────────────────
                            const HibirSectionHeader(
                              title: 'Favorite Calculators',
                              icon: Icons.star_rounded,
                              accentColor: AppTheme.warningColor,
                            ),
                            const SizedBox(height: 8),

                            // ── Favorites List ────────────────────────────
                            ValueListenableBuilder<Set<String>>(
                              valueListenable:
                                  FavoritesService.instance.favorites,
                              builder: (context, favorites, _) {
                                final favCalcs = CalculatorRegistry.all
                                    .where((c) => favorites.contains(c.id))
                                    .toList();

                                if (favCalcs.isEmpty) {
                                  return const HibirGlassEmptyState(
                                    icon: Icons.star_outline_rounded,
                                    title: 'No favorites yet',
                                    message:
                                        'Star any calculator in the specialty screens to pin it here for rapid bedside access.',
                                    accentColor: AppTheme.warningColor,
                                  );
                                }

                                return ResponsiveCardGrid(
                                  children: favCalcs.map((item) {
                                    return ClinicalCalculatorCard(
                                      icon: item.icon,
                                      title: item.name,
                                      subtitle: item.description,
                                      badge: item.module.toUpperCase(),
                                      accentColor: item.color,
                                      isFavorite: true,
                                      onFavoriteToggle: () {
                                        FavoritesService.instance
                                            .toggleFavorite(item.id);
                                      },
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: item.builder,
                                          ),
                                        );
                                      },
                                    );
                                  }).toList(),
                                );
                              },
                            ),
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
}

class _QuickToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return HibirGlassActionButton(
      label: title,
      tooltip: '$title: $subtitle',
      width: double.infinity,
      height: 76,
      iconSize: 22,
      accentColor: color,
      onPressed: onTap,
      icon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.24 : 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: color.withValues(alpha: isDark ? 0.34 : 0.22),
                ),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
