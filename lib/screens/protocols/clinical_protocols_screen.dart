import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import '../../providers/content_provider.dart';
import '../../constants/theme.dart';
import '../../models/protocol_model.dart';
import '../../services/content_repository.dart';
import 'protocol_detail_screen.dart';
import '../formulary/drug_formulary_screen.dart';
import '../../widgets/universal_search_delegate.dart';
import '../../widgets/calendar_converter_sheet.dart';
import '../../widgets/clinical_calculator_card.dart';
import '../../widgets/specialty_header_banner.dart';
import "../content/content_centre_screen.dart";
import 'package:hibir/widgets/hibir_glass_components.dart';

/// Phase 3 — Ethiopian STG Clinical Protocols Screen.
///
/// Searchable, category-filtered list of 25+ offline clinical protocols
/// covering Infectious Disease, ObGyn, Pediatrics, Internal Medicine,
/// and Surgery & Trauma.
class ClinicalProtocolsScreen extends StatefulWidget {
  final ContentRepository? contentRepository;
  const ClinicalProtocolsScreen({super.key, this.contentRepository});

  @override
  State<ClinicalProtocolsScreen> createState() =>
      _ClinicalProtocolsScreenState();
}

class _ClinicalProtocolsScreenState extends State<ClinicalProtocolsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  ProtocolCategory? _selectedCategory; // null = All

  late final ContentRepository _contentRepository;
  late Future<List<ClinicalProtocol>> _protocolsFuture;

  @override
  void initState() {
    super.initState();
    try {
      _contentRepository =
          widget.contentRepository ??
          Provider.of<ContentProvider>(
            context,
            listen: false,
          ).contentRepository;
    } catch (_) {
      _contentRepository = widget.contentRepository ?? ContentRepository();
    }
    _protocolsFuture = _contentRepository.getProtocols();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Filtering ─────────────────────────────────────────────────────────────

  List<ClinicalProtocol> _filterProtocols(List<ClinicalProtocol> protocols) {
    final q = _query.toLowerCase().trim();
    return protocols.where((p) {
      final matchCat =
          _selectedCategory == null || p.category == _selectedCategory;
      if (!matchCat) return false;
      if (q.isEmpty) return true;
      if (p.title.toLowerCase().contains(q)) return true;
      if (p.subtitle.toLowerCase().contains(q)) return true;
      if (p.category.label.toLowerCase().contains(q)) return true;
      for (final tag in p.searchTags) {
        if (tag.toLowerCase().contains(q)) return true;
      }
      return false;
    }).toList();
  }

  // ── Category colour map ───────────────────────────────────────────────────

  Color _categoryColor(ProtocolCategory cat) {
    switch (cat) {
      case ProtocolCategory.infectious:
        return AppTheme.accentTeal;
      case ProtocolCategory.obgyn:
        return AppTheme.obgynColor;
      case ProtocolCategory.pediatrics:
        return AppTheme.pediatricsColor;
      case ProtocolCategory.medicine:
        return AppTheme.medicineColor;
      case ProtocolCategory.surgery:
        return AppTheme.surgeryColor;
    }
  }

  IconData _categoryIcon(ProtocolCategory cat) {
    switch (cat) {
      case ProtocolCategory.infectious:
        return Icons.coronavirus_outlined;
      case ProtocolCategory.obgyn:
        return Icons.pregnant_woman_outlined;
      case ProtocolCategory.pediatrics:
        return Icons.child_care_outlined;
      case ProtocolCategory.medicine:
        return Icons.medical_services_outlined;
      case ProtocolCategory.surgery:
        return Icons.healing_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final primaryColor = AppTheme.primaryColor;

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
                  margin: EdgeInsets.fromLTRB(10, 6, 10, 4),
                  radius: AppTheme.radiusXl,
                  child: SizedBox.expand(),
                ),
                title: Text(
                  'Clinical Protocols',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.verified_user_outlined),
                    tooltip: "Content Centre",
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ContentCentreScreen(),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: 'Universal Clinical Search',
                    onPressed: () => showSearch(
                      context: context,
                      delegate: UniversalSearchDelegate(context),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined),
                    tooltip: 'Dual Calendar Converter',
                    onPressed: () => CalendarConverterSheet.show(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.medication_outlined),
                    tooltip: 'Drug Formulary (EFDA/NEML)',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DrugFormularyScreen(),
                      ),
                    ),
                  ),
                ],
              ),

              // ── Reference Hub Banner ───────────────────────────────────
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '📚 Reference Hub • Ethiopian STG Guidelines',
                  subtitle:
                      'Evidence-based clinical guidelines & management protocols',
                  color: primaryColor,
                ),
              ),

              // ── Search & Filter Controls ──────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spaceLg,
                    AppTheme.spaceMd,
                    AppTheme.spaceLg,
                    AppTheme.spaceSm,
                  ),
                  child: Column(
                    children: [
                      HibirGlassSurface(
                        padding: EdgeInsets.zero,
                        radius: 28,
                        clipBehavior: Clip.antiAlias,
                        child: SearchBar(
                          controller: _searchController,
                          hintText: 'Search protocols, drugs, conditions…',
                          leading: const Icon(Icons.search_rounded),
                          trailing: [
                            if (_query.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                tooltip: 'Clear protocol search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                          ],
                          onChanged: (v) => setState(() => _query = v),
                          elevation: const WidgetStatePropertyAll(0),
                          backgroundColor:
                              const WidgetStatePropertyAll(Colors.transparent),
                          shadowColor:
                              const WidgetStatePropertyAll(Colors.transparent),
                          surfaceTintColor:
                              const WidgetStatePropertyAll(Colors.transparent),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceSm),
                      SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _FilterChip(
                              label: 'All',
                              selected: _selectedCategory == null,
                              color: cs.primary,
                              onTap: () => setState(() => _selectedCategory = null),
                            ),
                            ...ProtocolCategory.values.map(
                              (cat) => _FilterChip(
                                label: cat.label,
                                emoji: cat.emoji,
                                selected: _selectedCategory == cat,
                                color: _categoryColor(cat),
                                onTap: () => setState(() => _selectedCategory = cat),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Protocols Content ─────────────────────────────────────
              FutureBuilder<List<ClinicalProtocol>>(
                future: _protocolsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } else if (snapshot.hasError) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: HibirGlassSurface(
                          padding: const EdgeInsets.all(32),
                          radius: 20,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: AppTheme.errorColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Error Loading Protocols',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Could not load clinical content. Please check your connection and try again.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmpty(theme, isError: true),
                    );
                  }

                  final filteredProtocols = _filterProtocols(snapshot.data!);

                  if (filteredProtocols.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmpty(theme),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.spaceLg,
                      AppTheme.spaceSm,
                      AppTheme.spaceLg,
                      124,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final protocol = filteredProtocols[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                            child: _ProtocolCard(
                              protocol: protocol,
                              categoryColor: _categoryColor(protocol.category),
                              categoryIcon: _categoryIcon(protocol.category),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProtocolDetailScreen(protocol: protocol),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: filteredProtocols.length,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, {bool isError = false}) {
    return Center(
      child: HibirGlassSurface(
        padding: const EdgeInsets.all(32),
        radius: 20,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isError ? Icons.cloud_off_outlined : Icons.search_off,
              size: 64,
              color: theme.colorScheme.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              isError ? 'No Content Available' : 'No protocols found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isError
                  ? 'Could not load clinical content. Please connect to the internet to download.'
                  : 'Try a different search term or category',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Category Filter Chip ─────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final String? emoji;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.emoji,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayLabel = emoji == null ? label : '$emoji $label';
    final width = (label.length * 7.0 + (emoji == null ? 44 : 58))
        .clamp(72.0, 156.0)
        .toDouble();

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: HibirGlassActionButton(
        label: 'Filter protocols by $label',
        tooltip: selected ? '$label selected' : 'Show $label protocols',
        onPressed: onTap,
        width: width,
        height: 52,
        iconSize: 16,
        icon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check_rounded, color: color, size: 16),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                displayLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? color : null,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Protocol List Card ───────────────────────────────────────────────────────

class _ProtocolCard extends StatelessWidget {
  final ClinicalProtocol protocol;
  final Color categoryColor;
  final IconData categoryIcon;
  final VoidCallback onTap;

  const _ProtocolCard({
    required this.protocol,
    required this.categoryColor,
    required this.categoryIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClinicalCalculatorCard(
      icon: categoryIcon,
      title: protocol.title,
      subtitle: protocol.subtitle,
      badge: protocol.category.label.toUpperCase(),
      accentColor: categoryColor,
      onTap: onTap,
    );
  }
}
