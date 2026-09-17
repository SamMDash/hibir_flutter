import 'package:flutter/material.dart';
import '../../constants/theme.dart';
import '../../data/drug_data.dart';
import "../content/content_centre_screen.dart";
import '../../models/drug_model.dart';
import 'drug_detail_screen.dart';

/// Phase 4 — Ethiopian Essential Medicines Formulary (EFDA/NEML) Screen.
///
/// Searchable by generic name, Ethiopian brand name, indication, or class.
/// Filterable by clinical category with instant dosing overview.
class DrugFormularyScreen extends StatefulWidget {
  const DrugFormularyScreen({super.key});

  @override
  State<DrugFormularyScreen> createState() => _DrugFormularyScreenState();
}

class _DrugFormularyScreenState extends State<DrugFormularyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  DrugCategory? _selectedCategory; // null = All

  @override
  void initState() {
    super.initState();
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

  List<DrugItem> get _filteredDrugs {
    final q = _query.toLowerCase().trim();
    return DrugData.all.where((drug) {
      final matchCat =
          _selectedCategory == null || drug.category == _selectedCategory;
      if (!matchCat) return false;
      if (q.isEmpty) return true;
      if (drug.genericName.toLowerCase().contains(q)) return true;
      if (drug.indications.toLowerCase().contains(q)) return true;
      if (drug.category.label.toLowerCase().contains(q)) return true;
      for (final brand in drug.ethiopianBrandNames) {
        if (brand.toLowerCase().contains(q)) return true;
      }
      return false;
    }).toList();
  }

  Color _categoryColor(DrugCategory cat) {
    switch (cat) {
      case DrugCategory.antimicrobial:
        return AppTheme.accentTeal;
      case DrugCategory.antimalarial:
        return AppTheme.warningColor;
      case DrugCategory.cardiovascular:
        return AppTheme.errorColor;
      case DrugCategory.emergencyNeuro:
        return AppTheme.accentOrange;
      case DrugCategory.endocrine:
        return AppTheme.medicineColor;
      case DrugCategory.gastrointestinal:
        return Colors.brown;
      case DrugCategory.respiratory:
        return Colors.indigo;
      case DrugCategory.obgyn:
        return AppTheme.obgynColor;
      case DrugCategory.analgesic:
        return AppTheme.pediatricsColor;
    }
  }

  Color _pregnancyColor(String category) {
    switch (category.toUpperCase()) {
      case 'A':
      case 'B':
        return AppTheme.successColor;
      case 'C':
        return AppTheme.warningColor;
      case 'D':
      case 'X':
        return AppTheme.errorColor;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final drugs = _filteredDrugs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ethiopian Drug Formulary'),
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
                  hintText: 'Search generic name, local brand, or disease…',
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
                    ...DrugCategory.values.map(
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
      body: FadeTransition(
        opacity: _fadeAnim,
        child: drugs.isEmpty
            ? _buildEmpty(theme)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: drugs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final drug = drugs[i];
                  final color = _categoryColor(drug.category);
                  return Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DrugDetailScreen(drug: drug),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: color.withAlpha(24),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  drug.category.emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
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
                                          drug.genericName,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: _pregnancyColor(
                                                  drug.pregnancyCategory)
                                              .withAlpha(22),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Preg ${drug.pregnancyCategory}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: _pregnancyColor(
                                                drug.pregnancyCategory),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (drug.ethiopianBrandNames.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      drug.ethiopianBrandNames.take(3).join(', '),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    drug.indications,
                                    style:
                                        theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: color.withAlpha(20),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          drug.category.label,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: color,
                                          ),
                                        ),
                                      ),
                                      if (drug.availableSuspensions
                                          .isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.pediatricsColor
                                                .withAlpha(20),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Text(
                                            '👶 Suspension',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.pediatricsColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Icon(Icons.chevron_right, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication_outlined,
                size: 64, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'No medications found',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Try searching for another generic or Ethiopian commercial brand name',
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
