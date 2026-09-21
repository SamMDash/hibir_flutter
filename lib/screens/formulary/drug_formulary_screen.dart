import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/content_provider.dart';
import '../../models/drug_model.dart';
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

  @override
  void initState() {
    super.initState();
    try {
      _contentRepository = widget.contentRepository ??
          Provider.of<ContentProvider>(context, listen: false).contentRepository;
    } catch (_) {
      _contentRepository = widget.contentRepository ?? ContentRepository();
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

  List<Drug> get _filteredDrugs {
    final q = _query.toLowerCase().trim();
    return _allDrugs.where((drug) {
      final matchCat =
          _selectedCategory == null || drug.category == _selectedCategory;
      if (!matchCat) return false;
      if (q.isEmpty) return true;
      if (drug.name.toLowerCase().contains(q)) return true;
      
      // Search indications within each dosage form
      if (drug.dosageForms.any((df) => df.indications.any((i) => i.toLowerCase().contains(q)))) {
        return true;
      }

      if (drug.category.toLowerCase().contains(q)) return true;
      for (final brand in drug.brandNames) {
        if (brand.toLowerCase().contains(q)) return true;
      }
      return false;
    }).toList();
  }



  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Essential Drug Formulary'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: "Sync Content",
            onPressed: () async {
              await _contentRepository.syncContent();
              setState(() {
                _drugsFuture = _loadDrugs();
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(108),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search by name, brand, or indication...',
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
              ),
              // Category filters can be dynamically generated from _allDrugs
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<Drug>>(
        future: _drugsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmpty(theme);
          }

          final drugs = _filteredDrugs;

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: drugs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final drug = drugs[i];
              return Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DrugDetailScreen(drug: drug),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drug.name,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          drug.brandNames.join(', '),
                          style: TextStyle(fontSize: 12, color: cs.primary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          // Show indications from the first dosage form as a preview
                          drug.dosageForms.first.indications.join(', '),
                          style: theme.textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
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
            Icon(Icons.medication_outlined, size: 64, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            Text(
              'No Medications Found',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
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
}