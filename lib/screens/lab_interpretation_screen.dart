import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../constants/theme.dart';
import '../services/history_database.dart';
import '../models/history_entry.dart';
import '../data/calculator_registry.dart';

class LabInterpretationScreen extends StatefulWidget {
  const LabInterpretationScreen({super.key});

  @override
  State<LabInterpretationScreen> createState() =>
      _LabInterpretationScreenState();
}

class _LabInterpretationScreenState extends State<LabInterpretationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _patientId = '';

  String _sodium = '';
  String _chloride = '';
  String _bicarbonate = '';

  String _totalCalcium = '';
  String _albumin = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double? _parse(String value) {
    return double.tryParse(value.trim());
  }

  double? _calculateAnionGap() {
    final na = _parse(_sodium);
    final cl = _parse(_chloride);
    final hco3 = _parse(_bicarbonate);
    if (na == null || cl == null || hco3 == null) return null;
    return na - (cl + hco3);
  }

  double? _calculateCorrectedCalcium() {
    final ca = _parse(_totalCalcium);
    final alb = _parse(_albumin);
    if (ca == null || alb == null) return null;
    return ca + 0.8 * (4 - alb);
  }

  Future<void> _saveLabHistory({
    required String title,
    required String summary,
  }) async {
    final entry = HistoryEntry(
      module: CalculatorModules.medicine,
      calculatorId: 'medicine_labs',
      title: title,
      summary: summary,
      patientId: _patientId.trim().isEmpty ? null : _patientId.trim(),
      createdAt: DateTime.now(),
    );
    await HistoryDatabase.instance.insertEntry(entry);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Saved to history')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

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
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                expandedHeight: 188,
                pinned: true,
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, 48 + AppTheme.spaceSm),
                  title: Text(
                    'Lab Interpretation',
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
                          AppTheme.medicineColor.withAlpha(30),
                          cs.surface,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(60, AppTheme.spaceSm, AppTheme.spaceLg, 48),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceMd,
                                vertical: AppTheme.spaceXs,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.medicineColor.withAlpha(30),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '🧪 Diagnostics • Reference & Labs',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.medicineColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Clinical Chemistry, Hematology & Calculators',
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
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Reference'),
                    Tab(text: 'Calculators'),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildReferenceTab(context),
                _buildCalculatorTab(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReferenceTab(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
      children: [
        _buildSection(
          context,
          title: 'Electrolytes (Adults)',
          items: const [
            _LabRange(label: 'Sodium (Na+)', range: '135–145 mmol/L'),
            _LabRange(label: 'Potassium (K+)', range: '3.5–5.0 mmol/L'),
            _LabRange(label: 'Chloride (Cl−)', range: '98–106 mmol/L'),
            _LabRange(label: 'Bicarbonate (HCO3−)', range: '22–28 mmol/L'),
            _LabRange(label: 'Calcium (total)', range: '8.5–10.5 mg/dL'),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          context,
          title: 'Renal Function',
          items: const [
            _LabRange(label: 'BUN', range: '7–20 mg/dL'),
            _LabRange(label: 'Creatinine', range: '0.6–1.3 mg/dL'),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          context,
          title: 'Liver Function',
          items: const [
            _LabRange(label: 'AST', range: '10–40 U/L'),
            _LabRange(label: 'ALT', range: '7–56 U/L'),
            _LabRange(label: 'Total bilirubin', range: '0.1–1.2 mg/dL'),
            _LabRange(label: 'Albumin', range: '3.5–5.0 g/dL'),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          context,
          title: 'CBC (Adults)',
          items: const [
            _LabRange(label: 'Hemoglobin (M)', range: '13.5–17.5 g/dL'),
            _LabRange(label: 'Hemoglobin (F)', range: '12.0–15.5 g/dL'),
            _LabRange(label: 'WBC', range: '4.0–11.0 x10^9/L'),
            _LabRange(label: 'Platelets', range: '150–450 x10^9/L'),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Ranges are general adult references. Interpret results within clinical context.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildCalculatorTab(BuildContext context) {
    final theme = Theme.of(context);
    final anionGap = _calculateAnionGap();
    final correctedCa = _calculateCorrectedCalcium();

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
      children: [
        Text(
          'Patient ID / Initials (optional)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(hintText: 'e.g., AB-24'),
          onChanged: (v) => setState(() => _patientId = v),
        ),
        const SizedBox(height: 16),
        Text(
          'Anion Gap',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            labelText: 'Sodium (mmol/L)',
            hintText: 'e.g., 140',
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => setState(() => _sodium = v),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            labelText: 'Chloride (mmol/L)',
            hintText: 'e.g., 102',
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => setState(() => _chloride = v),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            labelText: 'Bicarbonate (mmol/L)',
            hintText: 'e.g., 24',
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => setState(() => _bicarbonate = v),
        ),
        const SizedBox(height: 12),
        _ResultCard(
          label: 'Anion Gap',
          value: anionGap == null ? '—' : anionGap.toStringAsFixed(1),
          subtitle: 'Normal: 8–12 (lab-specific)',
          onSave: anionGap == null
              ? null
              : () => _saveLabHistory(
                  title: 'Anion Gap',
                  summary: 'AG: ${anionGap.toStringAsFixed(1)}',
                ),
        ),
        const SizedBox(height: 24),
        Text(
          'Corrected Calcium',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            labelText: 'Total Calcium (mg/dL)',
            hintText: 'e.g., 8.8',
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => setState(() => _totalCalcium = v),
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: InputDecoration(
            labelText: 'Albumin (g/dL)',
            hintText: 'e.g., 3.4',
          ),
          keyboardType: TextInputType.number,
          onChanged: (v) => setState(() => _albumin = v),
        ),
        const SizedBox(height: 12),
        _ResultCard(
          label: 'Corrected Calcium',
          value: correctedCa == null ? '—' : correctedCa.toStringAsFixed(2),
          subtitle: 'Adjusted for low albumin',
          onSave: correctedCa == null
              ? null
              : () => _saveLabHistory(
                  title: 'Corrected Calcium',
                  summary:
                      'Corrected Ca: ${correctedCa.toStringAsFixed(2)} mg/dL',
                ),
        ),
        const SizedBox(height: 16),
        Text(
          'These tools support clinical interpretation and are not a substitute for professional judgment.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<_LabRange> items,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(item.range, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabRange {
  final String label;
  final String range;

  const _LabRange({required this.label, required this.range});
}

class _ResultCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final VoidCallback? onSave;

  const _ResultCard({
    required this.label,
    required this.value,
    required this.subtitle,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: cs.primary)),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Save to history'),
            ),
          ),
        ],
      ),
    );
  }
}
