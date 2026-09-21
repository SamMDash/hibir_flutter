import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/content_provider.dart';
import '../../constants/theme.dart';
import '../../models/protocol_model.dart';
import '../../services/content_repository.dart';
import 'protocol_detail_screen.dart';
import '../formulary/drug_formulary_screen.dart';
import '../../widgets/universal_search_delegate.dart';
import '../../widgets/calendar_converter_sheet.dart';
import "../content/content_centre_screen.dart";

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

class _ClinicalProtocolsScreenState extends State<ClinicalProtocolsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  ProtocolCategory? _selectedCategory; // null = All

  late final ContentRepository _contentRepository;
  late Future<List<ClinicalProtocol>> _protocolsFuture;

  @override
  void initState() {
    super.initState();
    try {
      _contentRepository = widget.contentRepository ??
          Provider.of<ContentProvider>(context, listen: false).contentRepository;
    } catch (_) {
      _contentRepository = widget.contentRepository ?? ContentRepository();
    }
    _protocolsFuture = _contentRepository.getProtocols();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeIn),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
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
        return Icons.pregnant_woman;
      case ProtocolCategory.pediatrics:
        return Icons.child_care;
      case ProtocolCategory.medicine:
        return Icons.local_hospital;
      case ProtocolCategory.surgery:
        return Icons.cut;
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical Protocols'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.verified_user_outlined),
            tooltip: "Content Centre",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContentCentreScreen()),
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(108),
          child: Column(
            children: [
              // ── Search Bar ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search protocols, drugs, conditions…',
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
                  elevation: const WidgetStatePropertyAll(1),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ),
              // ── Category Filter Chips ───────────────────────────────────
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<ClinicalProtocol>>(
        future: _protocolsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: AppTheme.errorColor),
                    const SizedBox(height: 16),
                    Text(
                      'Error Loading Protocols',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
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
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmpty(theme, isError: true);
          }

          final filteredProtocols = _filterProtocols(snapshot.data!);

          return FadeTransition(
            opacity: _fadeAnim,
            child: filteredProtocols.isEmpty
                ? _buildEmpty(theme)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 12, bottom: 24),
                    itemCount: filteredProtocols.length,
                    itemBuilder: (context, i) {
                      final protocol = filteredProtocols[i];
                      return _ProtocolCard(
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
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, {bool isError = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isError ? Icons.cloud_off_outlined : Icons.search_off,
                size: 64, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              isError ? 'No Content Available' : 'No protocols found',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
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
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(emoji != null ? '$emoji $label' : label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: color.withAlpha(40),
        checkmarkColor: color,
        labelStyle: TextStyle(
          color: selected ? color : null,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          fontSize: 12.5,
        ),
        side: selected
            ? BorderSide(color: color, width: 1.5)
            : const BorderSide(color: Colors.transparent),
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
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
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category icon badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(categoryIcon, color: categoryColor, size: 24),
              ),
              const SizedBox(width: 16),
              // Title + subtitle + category tag
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      protocol.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      protocol.subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        protocol.category.label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: categoryColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}