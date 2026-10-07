import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import '../../constants/theme.dart';
import '../../data/drug_data.dart';
import '../../models/drug_model.dart';
import '../../providers/content_provider.dart';
import '../../services/content_repository.dart';
import 'drug_detail_screen.dart';

class DrugFormularyScreen extends StatefulWidget {
  final ContentRepository? contentRepository;
  const DrugFormularyScreen({super.key, this.contentRepository});

  @override
  State<DrugFormularyScreen> createState() => _DrugFormularyScreenState();
}

class _DrugFormularyScreenState extends State<DrugFormularyScreen> {
  late final ContentRepository _contentRepository;
  late Future<List<Drug>> _drugsFuture;
  List<Drug> _allDrugs = [];

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;
  FacilityLevel? _selectedFacility;
  AWaReCategory? _selectedAWaRe;
  bool _onlyHighAlert = false;
  bool _onlyAntibiotics = false;
  bool _showFilters = true;

  @override
  void initState() {
    super.initState();
    try {
      _contentRepository = widget.contentRepository ??
          Provider.of<ContentProvider>(context, listen: false).contentRepository;
    } catch (_) {
      _contentRepository = widget.contentRepository ?? ContentRepository();
    }

    if (widget.contentRepository == null) {
      _allDrugs = List.of(DrugData.all);
    }

    _drugsFuture = _loadDrugs();
  }

  Future<List<Drug>> _loadDrugs() async {
    final drugs = await _contentRepository.loadAllDrugs();
    setState(() {
      _allDrugs = drugs;
    });
    return drugs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Set<String> get _allCategories {
    final cats = <String>{};
    for (final d in _allDrugs) {
      cats.add(d.category);
    }
    return cats;
  }

  List<Drug> get _filteredDrugs {
    final q = _query.toLowerCase().trim();
    return _allDrugs.where((drug) {
      if (_selectedCategory != null && drug.category != _selectedCategory) {
        return false;
      }
      if (_selectedFacility != null &&
          !drug.facilityLevels.contains(_selectedFacility)) {
        return false;
      }
      if (_selectedAWaRe != null) {
        if (!drug.isAntibiotic ||
            drug.antibioticInfo?.awareCategory != _selectedAWaRe) {
          return false;
        }
      }
      if (_onlyHighAlert && !drug.isHighAlert) return false;
      if (_onlyAntibiotics && !drug.isAntibiotic) return false;
      if (q.isEmpty) return true;
      if (drug.name.toLowerCase().contains(q)) return true;
      if (drug.genericName != null &&
          drug.genericName!.toLowerCase().contains(q)) {
        return true;
      }
      if (drug.category.toLowerCase().contains(q)) return true;
      if (drug.therapeuticClasses != null &&
          drug.therapeuticClasses!
              .any((c) => c.toLowerCase().contains(q))) {
        return true;
      }
      for (final brand in drug.brandNames) {
        if (brand.toLowerCase().contains(q)) return true;
      }
      if (drug.dosageForms.any((df) =>
          df.indications.any((i) => i.toLowerCase().contains(q)))) {
        return true;
      }
      if (drug.lasaNote != null && drug.lasaNote!.toLowerCase().contains(q)) {
        return true;
      }
      if (drug.localStockNote != null &&
          drug.localStockNote!.toLowerCase().contains(q)) {
        return true;
      }
      if (drug.antibioticInfo?.stewardshipNotes != null &&
          drug.antibioticInfo!.stewardshipNotes!.toLowerCase().contains(q)) {
        return true;
      }
      return false;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return GlassScaffold(
      backgroundColor: cs.surface,
      extendBody: false,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: FutureBuilder<List<Drug>>(
            future: _drugsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting && _allDrugs.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError && _allDrugs.isEmpty) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (_allDrugs.isEmpty) {
                return CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(theme, cs),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmpty(theme),
                    ),
                  ],
                );
              }

              final drugs = _filteredDrugs;

              return CustomScrollView(
                slivers: [
                  _buildSliverAppBar(theme, cs),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceMd, AppTheme.spaceLg, AppTheme.spaceSm),
                      child: Column(
                        children: [
                          SearchBar(
                            controller: _searchController,
                            hintText: 'Search by name, generic, brand, indication, class...',
                            leading: const Icon(Icons.search),
                            trailing: [
                              if (_query.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                            ],
                            onChanged: (v) => setState(() => _query = v),
                          ),
                          if (_showFilters) ...[
                            const SizedBox(height: AppTheme.spaceSm),
                            _buildFacilityChips(theme),
                            const SizedBox(height: AppTheme.spaceSm),
                            _buildSafetyCategoryChips(theme),
                            const SizedBox(height: AppTheme.spaceSm),
                            _buildCategoryChips(theme),
                          ],
                          const SizedBox(height: AppTheme.spaceSm),
                          _buildResultsBanner(theme, drugs.length),
                        ],
                      ),
                    ),
                  ),
                  if (drugs.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyFiltered(theme),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, 0, AppTheme.spaceLg, AppTheme.spaceXxl),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final drug = drugs[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                              child: _buildDrugCard(drug, theme, cs),
                            );
                          },
                          childCount: drugs.length,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(ThemeData theme, ColorScheme cs) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      actions: [
        IconButton(
          icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
          tooltip: _showFilters ? 'Hide Filters' : 'Show Filters',
          onPressed: () => setState(() => _showFilters = !_showFilters),
        ),
        IconButton(
          icon: const Icon(Icons.sync),
          tooltip: 'Sync Content',
          onPressed: () async {
            await _contentRepository.syncContent();
            setState(() {
              _drugsFuture = _loadDrugs();
            });
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
        title: Text(
          'Essential Drug Formulary',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryColor.withAlpha(30),
                cs.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMd,
                      vertical: AppTheme.spaceXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Text(
                      '💊 Pharmacology • Ethiopian EML',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    'National Essential Medicines List & Prescribing Guide',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsBanner(ThemeData theme, int count) {
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceSm),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.medication_liquid_outlined,
              size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            child: Text(
              '$count medication${count == 1 ? '' : 's'} match${count == 1 ? '' : 'es'} your filters.',
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilityChips(ThemeData theme) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip(
            label: 'All facilities',
            selected: _selectedFacility == null,
            theme: theme,
            onTap: () => setState(() => _selectedFacility = null),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          for (final f in FacilityLevel.values) ...[
            _chip(
              label: f.label,
              icon: Icons.place_outlined,
              selected: _selectedFacility == f,
              theme: theme,
              onTap: () => setState(
                () => _selectedFacility = _selectedFacility == f ? null : f,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSm),
          ],
        ],
      ),
    );
  }

  Widget _buildSafetyCategoryChips(ThemeData theme) {
    return Wrap(
      spacing: AppTheme.spaceSm,
      runSpacing: AppTheme.spaceXs,
      alignment: WrapAlignment.start,
      children: [
        _chip(
          label: 'Antibiotics only',
          icon: Icons.science_outlined,
          selected: _onlyAntibiotics,
          theme: theme,
          onTap: () => setState(() => _onlyAntibiotics = !_onlyAntibiotics),
        ),
        _chip(
          label: 'High-Alert only',
          icon: Icons.warning_amber_outlined,
          selected: _onlyHighAlert,
          theme: theme,
          onTap: () => setState(() => _onlyHighAlert = !_onlyHighAlert),
        ),
        for (final a in AWaReCategory.values)
          _chip(
            label: 'AWaRe ${a.label}',
            icon: _awareIcon(a),
            selected: _selectedAWaRe == a,
            theme: theme,
            onTap: () => setState(
              () => _selectedAWaRe = _selectedAWaRe == a ? null : a,
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryChips(ThemeData theme) {
    final cats = _allCategories.toList()..sort();
    if (cats.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip(
            label: 'All categories',
            selected: _selectedCategory == null,
            theme: theme,
            onTap: () => setState(() => _selectedCategory = null),
          ),
          const SizedBox(width: AppTheme.spaceSm),
          for (final c in cats) ...[
            _chip(
              label: c,
              selected: _selectedCategory == c,
              theme: theme,
              onTap: () => setState(
                () => _selectedCategory = _selectedCategory == c ? null : c,
              ),
            ),
            const SizedBox(width: AppTheme.spaceSm),
          ],
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    IconData? icon,
    required bool selected,
    required ThemeData theme,
    required VoidCallback onTap,
  }) {
    final cs = theme.colorScheme;
    final fg = selected ? cs.onPrimary : cs.onSurfaceVariant;
    final bg = selected ? cs.primary : cs.surfaceContainerHighest.withValues(alpha: 0.6);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: AppTheme.spaceXs),
              ],
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrugCard(Drug drug, ThemeData theme, ColorScheme cs) {
    final abInfo = drug.antibioticInfo;
    final lasa = drug.lasaNote != null ||
        (drug.lookAlikeSoundAlike != null &&
            drug.lookAlikeSoundAlike!.isNotEmpty);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: drug.isHighAlert
              ? Colors.redAccent.withValues(alpha: 0.8)
              : (abInfo != null
                  ? cs.tertiary.withValues(alpha: 0.5)
                  : Colors.transparent),
          width: drug.isHighAlert || abInfo != null ? 1.2 : 0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DrugDetailScreen(drug: drug),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppTheme.spaceMd, AppTheme.spaceMd, AppTheme.spaceMd, AppTheme.spaceMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        drug.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (drug.isHighAlert)
                      _smallBadge(
                        'HIGH-ALERT',
                        Colors.red.shade900,
                        Colors.red.shade50,
                        Icons.warning_amber,
                      ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXs),
                Row(
                  children: [
                    if (abInfo != null) ...[
                      _awareBadge(abInfo.awareCategory, cs),
                      const SizedBox(width: AppTheme.spaceSm),
                    ],
                    if (lasa)
                      _smallBadge(
                        'LASA Caution',
                        Colors.deepOrange.shade900,
                        Colors.orange.shade50,
                        Icons.compare_outlined,
                      ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceXs),
                if (drug.genericName != null &&
                    drug.genericName!.toLowerCase() !=
                        drug.name.toLowerCase())
                  Text(
                    'Generic: ${drug.genericName}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (drug.brandNames.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    'Brands: ${drug.brandNames.join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppTheme.spaceSm),
                Text(
                  drug.dosageForms.first.indications.join(' · '),
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTheme.spaceSm),
                Wrap(
                  spacing: AppTheme.spaceSm,
                  runSpacing: AppTheme.spaceXs,
                  children: [
                    _tinyBadge(drug.category, cs.primary.withValues(alpha: 0.08),
                        cs.primary),
                    for (final f in drug.facilityLevels)
                      _tinyBadge(f.shortLabel,
                          cs.secondary.withValues(alpha: 0.08), cs.secondary),
                    if (drug.therapeuticClasses != null)
                      for (final tc in drug.therapeuticClasses!.take(2))
                        _tinyBadge(tc, cs.tertiary.withValues(alpha: 0.08),
                            cs.tertiary),
                  ],
                ),
                if (drug.localStockNote != null) ...[
                  const SizedBox(height: AppTheme.spaceSm),
                  Row(
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: AppTheme.spaceXs),
                      Expanded(
                        child: Text(
                          drug.localStockNote!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _awareBadge(AWaReCategory a, ColorScheme cs) {
    final (col, fg) = switch (a) {
      AWaReCategory.access => (Colors.green.shade50, Colors.green.shade800),
      AWaReCategory.watch => (Colors.amber.shade50, Colors.amber.shade800),
      AWaReCategory.reserve => (Colors.red.shade50, Colors.red.shade800),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
      decoration: BoxDecoration(
        color: col,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_awareIcon(a), size: 12, color: fg),
          const SizedBox(width: AppTheme.spaceXs),
          Text(
            'AWaRe ${a.label}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  IconData _awareIcon(AWaReCategory a) {
    switch (a) {
      case AWaReCategory.access:
        return Icons.verified_user_outlined;
      case AWaReCategory.watch:
        return Icons.visibility_outlined;
      case AWaReCategory.reserve:
        return Icons.lock_outline;
    }
  }

  Widget _smallBadge(
      String label, Color fg, Color bg, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: AppTheme.spaceXs),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tinyBadge(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceSm, vertical: AppTheme.spaceXs),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication_outlined,
                size: 64, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'No Medications Found',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Try syncing the content or adjusting your search.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyFiltered(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.filter_alt_off_outlined,
                size: 56, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'No medications match your filters',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              'Try clearing the category, facility, or safety filters to broaden your results.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceMd),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _selectedCategory = null;
                  _selectedFacility = null;
                  _selectedAWaRe = null;
                  _onlyHighAlert = false;
                  _onlyAntibiotics = false;
                  _searchController.clear();
                  _query = '';
                });
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear all filters'),
            ),
          ],
        ),
      ),
    );
  }
}
