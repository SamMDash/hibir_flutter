import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/content_provider.dart';
import '../constants/theme.dart';
import '../data/calculator_registry.dart';
import '../models/protocol_model.dart';
import '../models/drug_model.dart';
import '../services/content_repository.dart';
import '../screens/protocols/protocol_detail_screen.dart';
import '../screens/formulary/drug_detail_screen.dart';
import 'hibir_glass_components.dart';

class UniversalSearchDelegate extends SearchDelegate<void> {
  late final ContentRepository _contentRepository;
  late final Future<List<ClinicalProtocol>> _protocolsFuture;
  late final Future<List<Drug>> _drugsFuture;
  late final Future<List<dynamic>> _combinedFuture;

  UniversalSearchDelegate(BuildContext context, {ContentRepository? contentRepository})
      : super(
          searchFieldLabel: 'Search calculators, STG protocols, drugs…',
          searchFieldStyle: const TextStyle(fontSize: 15),
        ) {
    if (contentRepository != null) {
      _contentRepository = contentRepository;
    } else {
      try {
        _contentRepository = Provider.of<ContentProvider>(context, listen: false).contentRepository;
      } catch (_) {
        _contentRepository = ContentRepository();
      }
    }
    _protocolsFuture = _contentRepository.getProtocols();
    _drugsFuture = _contentRepository.loadAllDrugs();
    _combinedFuture = Future.wait([_protocolsFuture, _drugsFuture]);
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        HibirGlassActionButton(
          label: 'Clear search query',
          tooltip: 'Clear query',
          icon: const Icon(Icons.clear_rounded),
          onPressed: () => query = '',
          width: 48,
          height: 48,
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return HibirGlassActionButton(
      label: 'Close search',
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
      width: 48,
      height: 48,
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return HibirAmbientBackground(
      child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamilyFallback: AppTheme.fontFallback,
          ),
          child: _buildSearchResults(context),
        ),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return HibirAmbientBackground(
      child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamilyFallback: AppTheme.fontFallback,
          ),
          child: query.trim().isEmpty
              ? _buildPopularSuggestions(context)
              : _buildSearchResults(context),
        ),
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final q = query.toLowerCase().trim();
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return FutureBuilder<List<dynamic>>(
      future: _combinedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No content found.'));
        }

        final protocols = snapshot.data![0] as List<ClinicalProtocol>;
        final drugs = snapshot.data![1] as List<Drug>;

        // 1. Calculators
        final matchingCalcs = CalculatorRegistry.all.where((c) {
          return c.name.toLowerCase().contains(q) ||
              c.description.toLowerCase().contains(q) ||
              c.module.toLowerCase().contains(q);
        }).toList();

        // 2. Protocols
        final matchingProtocols = protocols.where((p) {
          if (p.title.toLowerCase().contains(q) ||
              p.subtitle.toLowerCase().contains(q) ||
              p.category.label.toLowerCase().contains(q)) {
            return true;
          }
          return p.searchTags.any((t) => t.toLowerCase().contains(q));
        }).toList();

        // 3. Drugs
        final matchingDrugs = drugs.where((d) {
          if (d.name.toLowerCase().contains(q)) {
            return true;
          }
          if (d.brandNames.any((b) => b.toLowerCase().contains(q))) {
            return true;
          }
          return d.dosageForms.any((df) =>
              df.indications.any((i) => i.toLowerCase().contains(q)));
        }).toList();

        final totalCount = matchingCalcs.length +
            matchingProtocols.length +
            matchingDrugs.length;

        if (totalCount == 0) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off,
                      size: 64, color: cs.outlineVariant),
                  const SizedBox(height: AppTheme.spaceLg),
                  Text(
                    'No clinical results for "$query"',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    'Try searching for an Ethiopian condition (e.g., Malaria, Pre-eclampsia, SAM), a drug (e.g., Coartem, Ceftriaxone), or score (e.g., Bishop, GCS, Alvarado).',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
          children: [
            // ── Calculators Group ──────────────────────────────────────────────
            if (matchingCalcs.isNotEmpty) ...[
              _SectionHeader(
                title: 'Clinical Calculators & Scores',
                count: matchingCalcs.length,
                icon: Icons.calculate_outlined,
                color: cs.primary,
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...matchingCalcs.map(
                (c) => _SearchResultCard(
                  title: c.name,
                  subtitle: c.description,
                  badge: c.module.toUpperCase(),
                  icon: c.icon,
                  color: c.color,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (ctx) => c.builder(ctx)),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
            ],

            // ── Protocols Group ────────────────────────────────────────────────
            if (matchingProtocols.isNotEmpty) ...[
              _SectionHeader(
                title: 'Ethiopian STG Clinical Protocols',
                count: matchingProtocols.length,
                icon: Icons.assignment_outlined,
                color: AppTheme.accentTeal,
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...matchingProtocols.map(
                (p) => _SearchResultCard(
                  title: p.title,
                  subtitle: p.subtitle,
                  badge: '${p.category.emoji} ${p.category.label}',
                  icon: Icons.local_hospital,
                  color: AppTheme.accentTeal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProtocolDetailScreen(protocol: p),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
            ],

            // ── Drugs Group ────────────────────────────────────────────────────
            if (matchingDrugs.isNotEmpty) ...[
              _SectionHeader(
                title: 'Essential Medicines Formulary (EFDA/NEML)',
                count: matchingDrugs.length,
                icon: Icons.medication_outlined,
                color: AppTheme.pediatricsColor,
              ),
              const SizedBox(height: AppTheme.spaceXs),
              ...matchingDrugs.map(
                (d) => _SearchResultCard(
                  title: d.name,
                  subtitle: d.brandNames.isNotEmpty
                      ? 'Brands: ${d.brandNames.take(3).join(', ')}'
                      : '',
                  badge: d.category,
                  icon: Icons.medication,
                  color: AppTheme.pediatricsColor,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DrugDetailScreen(drug: d),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spaceLg),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPopularSuggestions(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final popularQueries = [
      {'label': 'Pneumonia (CAP)', 'icon': Icons.healing},
      {'label': 'Coartem (Malaria)', 'icon': Icons.medication},
      {'label': 'Pre-eclampsia & Eclampsia', 'icon': Icons.pregnant_woman},
      {'label': 'DKA Management', 'icon': Icons.monitor_heart},
      {'label': 'Bishop Score', 'icon': Icons.assignment},
      {'label': 'Ceftriaxone Dosing', 'icon': Icons.medication_liquid},
      {'label': 'Glasgow Coma Scale (GCS)', 'icon': Icons.psychology},
      {'label': 'Alvarado Appendicitis', 'icon': Icons.health_and_safety},
      {'label': 'SAM F-75 / RUTF', 'icon': Icons.child_care},
      {'label': 'Rabies PEP Protocol', 'icon': Icons.shield_outlined},
      {'label': 'Amoxicillin Suspension', 'icon': Icons.medication},
      {'label': 'Parkland Burn Formula', 'icon': Icons.local_fire_department},
    ];

    return ListView(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      children: [
        Row(
          children: [
            Icon(Icons.trending_up, size: 20, color: cs.primary),
            const SizedBox(width: AppTheme.spaceSm),
            Text(
              'High-Yield Clinical Searches',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Wrap(
          spacing: AppTheme.spaceSm,
          runSpacing: AppTheme.spaceSm,
          children: popularQueries.map((item) {
            final label = item['label'] as String;
            final icon = item['icon'] as IconData;
            return ActionChip(
              avatar: Icon(icon, size: 16, color: cs.primary),
              label: Text(label),
              onPressed: () {
                // Strip parenthetical text for broader query match
                final queryText = label.split('(').first.trim();
                query = queryText;
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppTheme.spaceXl),
        HibirGlassSurface(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          radius: AppTheme.radiusLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: AppTheme.spaceSm),
                  Text(
                    'Instant Search Index',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Text(
                '• 24 Clinical Calculators & Decision Scoring Tools\n'
                '• 26 Ethiopian STG 4th Ed. (2021) Treatment Protocols\n'
                '• 50 EFDA Essential Medicines with Pediatric Suspensions & Brands',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppTheme.spaceSm),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SearchResultCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final badgeFg = isDark ? Color.lerp(color, Colors.white, 0.32)! : color;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF141E30).withValues(alpha: 0.84)
            : Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.94),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.22)
                : color.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
            spreadRadius: -3,
          ),
        ],
      ),
      child: Card(
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: color.withValues(alpha: isDark ? 0.34 : 0.20),
                    ),
                  ),
                  child: Icon(icon, size: 21, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: isDark ? 0.18 : 0.10,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: badgeFg,
                                letterSpacing: 0.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}