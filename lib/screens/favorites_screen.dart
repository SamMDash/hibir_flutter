import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../data/calculator_registry.dart';
import '../constants/theme.dart';
import '../widgets/universal_search_delegate.dart';
import '../widgets/calendar_converter_sheet.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('HIBIR Medical'),
        elevation: 0,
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Universal Search Banner ──────────────────────────────────────
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              showSearch(
                context: context,
                delegate: UniversalSearchDelegate(context),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withAlpha(90),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outlineVariant.withAlpha(90)),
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

          // ── Quick Bedside Tool Cards ─────────────────────────────────────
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

          // ── Favorites Section Header ─────────────────────────────────────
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

          // ── Favorites List ───────────────────────────────────────────────
          ValueListenableBuilder<Set<String>>(
            valueListenable: FavoritesService.instance.favorites,
            builder: (context, favorites, _) {
              final favCalcs = CalculatorRegistry.all
                  .where((c) => favorites.contains(c.id))
                  .toList();

              if (favCalcs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.outlineVariant.withAlpha(60)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.star_outline,
                        size: 40,
                        color: cs.outlineVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No favorites yet',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the star on any calculator to pin it here for rapid access during clinical rounds.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: favCalcs.map((calc) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: calc.color.withAlpha(35),
                        child: Icon(calc.icon, color: calc.color),
                      ),
                      title: Text(
                        calc.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        calc.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => calc.builder(context),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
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
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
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