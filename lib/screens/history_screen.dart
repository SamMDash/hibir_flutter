import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../providers/history_provider.dart';
import '../services/history_save_service.dart';
import '../models/history_entry.dart';
import '../constants/theme.dart';
import '../widgets/specialty_header_banner.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

class HistoryScreen extends StatefulWidget {
  final String module;
  final String moduleName;

  const HistoryScreen({
    super.key,
    this.module = 'all',
    this.moduleName = 'All',
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late HistoryProvider _provider;
  String _patientFilter = '';

  @override
  void initState() {
    super.initState();
    _provider = HistoryProvider(module: widget.module);
    _provider.loadHistory();
  }

  SliverAppBar _buildSliverAppBar(ThemeData theme, ColorScheme cs) {
    return SliverAppBar(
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
        '${widget.moduleName} History',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        if (_provider.entries.isNotEmpty) ...[
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () => _exportHistory(context),
            tooltip: 'Export history',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showClearDialog(context),
            tooltip: 'Clear history',
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return PopScope(
      canPop: true,
      child: GlassScaffold(
        backgroundColor: cs.surface,
        body: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: TextStyle(
              color: cs.onSurface,
              decoration: TextDecoration.none,
              fontFamily: theme.textTheme.bodyMedium?.fontFamily,
            ),
            child: ListenableBuilder(
              listenable: _provider,
              builder: (context, _) {
                if (_provider.loading) {
                  return CustomScrollView(
                    slivers: [
                      _buildSliverAppBar(theme, cs),
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                  );
                }
                if (_provider.entries.isEmpty) {
                  return CustomScrollView(
                    slivers: [
                      _buildSliverAppBar(theme, cs),
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: HibirGlassSurface(
                            padding: const EdgeInsets.all(28),
                            radius: 20,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.history, size: 48, color: AppTheme.greyMedium),
                                const SizedBox(height: 16),
                                Text('No history yet', style: theme.textTheme.bodyLarge),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                final filtered = _provider.entries.where((entry) {
                  if (_patientFilter.trim().isEmpty) return true;
                  final id = (entry.patientId ?? '').toLowerCase();
                  return id.contains(_patientFilter.trim().toLowerCase());
                }).toList();

                return CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(theme, cs),
                    SliverToBoxAdapter(
                      child: SpecialtyHeaderBanner(
                        badge: '📜 Clinical History • ${widget.moduleName}',
                        subtitle: 'Calculation audit trail & saved clinical logs',
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.spaceLg,
                          AppTheme.spaceMd,
                          AppTheme.spaceLg,
                          AppTheme.spaceSm,
                        ),
                        child: HibirGlassSurface(
                          padding: EdgeInsets.zero,
                          radius: 24,
                          clipBehavior: Clip.antiAlias,
                          child: TextField(
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search_rounded),
                              hintText: 'Filter by patient name',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                            onChanged: (v) =>
                                setState(() => _patientFilter = v),
                          ),
                        ),
                      ),
                    ),
                    if (filtered.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No matches',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.spaceLg,
                          0,
                          AppTheme.spaceLg,
                          AppTheme.spaceXxl,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final entry = filtered[index];
                              final time = entry.createdAt;
                              final timeStr =
                                  '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
                                  '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

                              return Padding(
                                padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 1040,
                                    ),
                                    child: Card(
                                      color: cs.surfaceContainerLow,
                                  elevation: 0,
                                  margin: EdgeInsets.zero,
                                  child: ListTile(
                                    title: Text(entry.title),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(entry.summary),
                                        if ((entry.patientId ?? '').isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Text(
                                              'Patient: ${entry.patientId}',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ),
                                        const SizedBox(height: 4),
                                        Text(
                                          timeStr,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        HibirGlassActionButton(
                                          label: 'Compare previous results',
                                          tooltip: 'Compare',
                                          icon: const Icon(
                                            Icons.compare_arrows_rounded,
                                          ),
                                          onPressed: (entry.patientId ?? '').isEmpty
                                              ? null
                                              : () => _showCompareDialog(
                                                  context,
                                                  entry,
                                                  filtered,
                                                ),
                                          enabled: (entry.patientId ?? '').isNotEmpty,
                                          width: 44,
                                          height: 44,
                                          iconSize: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        HibirGlassActionButton(
                                          label: 'Copy history result',
                                          tooltip: 'Copy',
                                          icon: const Icon(Icons.copy_rounded),
                                          onPressed: () =>
                                              _copyEntry(context, entry),
                                          width: 44,
                                          height: 44,
                                          iconSize: 18,
                                        ),
                                      ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                            },
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => HibirGlassDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _provider.clearHistory();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('History cleared')),
                );
              }
            },
            child: const Text(
              'Clear',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showCompareDialog(
    BuildContext context,
    HistoryEntry current,
    List<HistoryEntry> entries,
  ) {
    final previous = entries.where((entry) {
      return entry.id != current.id &&
          entry.calculatorId == current.calculatorId &&
          entry.patientId == current.patientId;
    }).toList();

    showDialog(
      context: context,
      builder: (context) => HibirGlassDialog(
        title: const Text('Previous Results'),
        content: previous.isEmpty
            ? const Text('No previous results for this patient.')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: previous.length,
                  itemBuilder: (context, index) {
                    final entry = previous[index];
                    final time = entry.createdAt;
                    final timeStr =
                        '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
                        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.summary,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            timeStr,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportHistory(BuildContext context) async {
    final json = await HistorySaveService.exportHistoryAsJson(widget.module);
    await Clipboard.setData(ClipboardData(text: json));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('History exported to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _copyEntry(BuildContext context, HistoryEntry entry) async {
    final buffer = StringBuffer()
      ..writeln(entry.title)
      ..writeln(entry.summary);

    if ((entry.patientId ?? '').isNotEmpty) {
      buffer.writeln('Patient: ${entry.patientId}');
    }

    buffer.writeln(entry.createdAt.toIso8601String());

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${entry.title} copied to clipboard'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }
}
