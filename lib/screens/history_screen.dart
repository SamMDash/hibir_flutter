import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../providers/history_provider.dart';
import '../services/history_save_service.dart';
import '../models/history_entry.dart';
import '../constants/theme.dart';

class HistoryScreen extends StatefulWidget {
  final String module;
  final String moduleName;

  const HistoryScreen({
    super.key,
    required this.module,
    required this.moduleName,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('${widget.moduleName} History'),
          actions: [
            ListenableBuilder(
              listenable: _provider,
              builder: (context, _) {
                if (_provider.entries.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                );
              },
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: _provider,
          builder: (context, _) {
            if (_provider.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_provider.entries.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 48, color: AppTheme.greyMedium),
                    const SizedBox(height: 16),
                    Text('No history yet', style: theme.textTheme.bodyLarge),
                  ],
                ),
              );
            }
            final filtered = _provider.entries.where((entry) {
              if (_patientFilter.trim().isEmpty) return true;
              final id = (entry.patientId ?? '').toLowerCase();
              return id.contains(_patientFilter.trim().toLowerCase());
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Filter by patient name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (v) => setState(() => _patientFilter = v),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No matches',
                            style: theme.textTheme.bodyLarge,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            final time = entry.createdAt;
                            final timeStr =
                                '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} '
                                '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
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
                                trailing: SizedBox(
                                  width: 72,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.compare_arrows,
                                          size: 18,
                                        ),
                                        onPressed:
                                            (entry.patientId ?? '').isEmpty
                                            ? null
                                            : () => _showCompareDialog(
                                                context,
                                                entry,
                                                filtered,
                                              ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.copy_outlined,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            _copyEntry(context, entry),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
      builder: (context) => AlertDialog(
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
