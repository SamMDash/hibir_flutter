import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../services/favorites_service.dart';
import '../data/calculator_registry.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
import '../widgets/clinical_calculator_card.dart';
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
    final primaryColor = AppTheme.primaryColor;

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: CustomScrollView(
            slivers: [
              // ── Pinned SliverAppBar Header ─────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: cs.onSurface,
                elevation: 0,
                scrolledUnderElevation: 0,
                flexibleSpace: const HibirGlassSurface(
                  padding: EdgeInsets.zero,
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  radius: AppTheme.radiusXl,
                  child: SizedBox.expand(),
                ),
                title: Text(
                  'HIBIR Medical',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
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
                ],
              ),

              // ── Bedside Hub Banner ─────────────────────────────────────
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '⭐ Bedside Hub • Favorites & Quick Tools',
                  subtitle:
                      'Fast access to clinical calculators, formulary & protocols',
                  color: primaryColor,
                ),
              ),

              // ── Content Sliver ────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceLg,
                  AppTheme.spaceSm,
                  AppTheme.spaceLg,
                  AppTheme.spaceXxl,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Universal Search Banner ───────────────────────────
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        showSearch(
                          context: context,
                          delegate: UniversalSearchDelegate(context),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest.withAlpha(90),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: cs.outlineVariant.withAlpha(90),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, color: cs.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Search 24 calculators, 26 STG protocols, 50 drugs…',
                                style: theme.textTheme.bodyMedium?.copyWith(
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

                    // ── Quick Bedside Tool Cards ──────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _QuickToolCard(
                            title: 'Dual Calendar',
                            subtitle: '🇪🇹 Ethio ↔ 🌐 Greg',
                            icon: Icons.calendar_month,
                            color: AppTheme.primaryColor,
                            onTap: () => CalendarConverterSheet.show(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickToolCard(
                            title: 'Drug Formulary',
                            subtitle: 'EFDA 50+ medicines',
                            icon: Icons.medication_outlined,
                            color: AppTheme.pediatricsColor,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DrugFormularyScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Favorites Section Header ──────────────────────────
                    Row(
                      children: [
                        const Icon(Icons.star, size: 20, color: Colors.amber),
                        const SizedBox(width: 8),
                        Text(
                          'Favorite Calculators',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // ── Favorites List ────────────────────────────────────
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: FavoritesService.instance.favorites,
                      builder: (context, favorites, _) {
                        final favCalcs = CalculatorRegistry.all
                            .where((c) => favorites.contains(c.id))
                            .toList();

                        if (favCalcs.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 28,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest.withAlpha(50),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: cs.outlineVariant.withAlpha(50),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.star_outline,
                                  size: 40,
                                  color: cs.onSurfaceVariant.withAlpha(120),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'No favorites yet',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Star any calculator in the specialty screens to pin it here for rapid bedside access.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant.withAlpha(160),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: favCalcs.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                              child: ClinicalCalculatorCard(
                                icon: item.icon,
                                title: item.name,
                                subtitle: item.description,
                                badge: item.module.toUpperCase(),
                                accentColor: item.color,
                                isFavorite: true,
                                onFavoriteToggle: () {
                                  FavoritesService.instance.toggleFavorite(item.id);
                                },
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: item.builder),
                                  );
                                },
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ]),
                ),
              ),
            ],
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

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 11,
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
      ),
    );
  }
}
