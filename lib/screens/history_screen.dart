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

  Widget _buildSliverAppBar() {
    return HibirGlassSliverAppBar(
      title: '${widget.moduleName} History',
      centerTitle: true,
      accentColor: AppTheme.primaryColor,
      actions: [
        if (_provider.entries.isNotEmpty) ...[
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () => _exportHistory(context),
            tooltip: 'Export history',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _showClearDialog(context),
            tooltip: 'Clear history',
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: true,
      child: GlassScaffold(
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
              child: ListenableBuilder(
                listenable: _provider,
                builder: (context, _) {
                  if (_provider.loading) {
                    return CustomScrollView(
                      slivers: [
                        _buildSliverAppBar(),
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
                        _buildSliverAppBar(),
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: HibirGlassEmptyState(
                                icon: Icons.history_rounded,
                                title: 'No history yet',
                                message:
                                    'Saved calculator runs and clinical logs will appear here for quick review and comparison.',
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
                      _buildSliverAppBar(),
                      SliverToBoxAdapter(
                        child: SpecialtyHeaderBanner(
                          badge: 'Clinical History • ${widget.moduleName}',
                          subtitle:
                              'Calculation audit trail & saved clinical logs',
                          color: AppTheme.primaryColor,
                          icon: Icons.history_rounded,
                          maxWidth: 1040,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppTheme.spaceLg,
                            AppTheme.spaceSm,
                            AppTheme.spaceLg,
                            AppTheme.spaceMd,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1040),
                              child: HibirGlassSurface(
                                padding: EdgeInsets.zero,
                                radius: 24,
                                clipBehavior: Clip.antiAlias,
                                child: TextField(
                                  decoration: const InputDecoration(
                                    prefixIcon: Icon(Icons.search_rounded),
                                    hintText: 'Filter by patient name',
                                    filled: false,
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
                        ),
                      ),
                      if (filtered.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: HibirGlassEmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No matches',
                                message:
                                    'Try a different patient identifier or clear the filter.',
                              ),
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
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 1040,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF141E30)
                                                    .withValues(alpha: 0.86)
                                              : Colors.white.withValues(
                                                  alpha: 0.88,
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: isDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.12,
                                                  )
                                                : Colors.white.withValues(
                                                    alpha: 0.94,
                                                  ),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    entry.title,
                                                    style: theme
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    entry.summary,
                                                    style: theme
                                                        .textTheme
                                                        .bodyMedium,
                                                  ),
                                                  if ((entry.patientId ?? '')
                                                      .isNotEmpty) ...[
                                                    const SizedBox(height: 6),
                                                    Container(
                                                      padding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: cs.primary
                                                            .withValues(
                                                              alpha: 0.1,
                                                            ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Text(
                                                        'Patient: ${entry.patientId}',
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: cs.primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    timeStr,
                                                    style: AppTheme.monoStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color:
                                                          cs.onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                HibirGlassActionButton(
                                                  label:
                                                      'Compare previous results',
                                                  tooltip: 'Compare',
                                                  icon: const Icon(
                                                    Icons
                                                        .compare_arrows_rounded,
                                                  ),
                                                  onPressed:
                                                      (entry.patientId ?? '')
                                                          .isEmpty
                                                      ? null
                                                      : () =>
                                                            _showCompareDialog(
                                                              context,
                                                              entry,
                                                              filtered,
                                                            ),
                                                  enabled:
                                                      (entry.patientId ?? '')
                                                          .isNotEmpty,
                                                  width: 48,
                                                  height: 48,
                                                  iconSize: 19,
                                                ),
                                                const SizedBox(width: 8),
                                                HibirGlassActionButton(
                                                  label: 'Copy history result',
                                                  tooltip: 'Copy',
                                                  icon: const Icon(
                                                    Icons.copy_rounded,
                                                  ),
                                                  onPressed: () => _copyEntry(
                                                    context,
                                                    entry,
                                                  ),
                                                  width: 48,
                                                  height: 48,
                                                  iconSize: 19,
                                                ),
                                              ],
                                            ),
                                          ],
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
                            style: AppTheme.monoStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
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
