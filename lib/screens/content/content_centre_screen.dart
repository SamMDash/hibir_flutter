import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';

import '../../constants/theme.dart';
import '../../data/content_catalog.dart';
import '../../models/drug_model.dart';
import '../../models/protocol_model.dart';
import '../../providers/content_provider.dart';
import '../../services/content_repository.dart';
import '../../services/content_sync_service.dart';
import '../../widgets/content_provenance_panel.dart';

class ContentCentreScreen extends StatefulWidget {
  const ContentCentreScreen({super.key});

  @override
  State<ContentCentreScreen> createState() => _ContentCentreScreenState();
}

class _ContentCentreScreenState extends State<ContentCentreScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final ContentRepository _contentRepository;
  late Future<List<dynamic>> _contentFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _contentRepository = Provider.of<ContentProvider>(
      context,
      listen: false,
    ).contentRepository;
    _contentFuture = Future.wait([
      _contentRepository.getProtocols(),
      _contentRepository.loadAllDrugs(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
                    'Content Centre',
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
                                color: AppTheme.primaryColor.withAlpha(30),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Text(
                                '📦 Resources • Content Management',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppTheme.spaceXs),
                            Text(
                              'Offline Bundles, Updates & Integrity Registry',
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
                    Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Installed'),
                    Tab(icon: Icon(Icons.update), text: 'Updates'),
                    Tab(icon: Icon(Icons.flag_outlined), text: 'Discrepancies'),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                _InstalledTab(contentFuture: _contentFuture),
                const _UpdatesTab(),
                const _DiscrepanciesTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1: Installed content
// ─────────────────────────────────────────────────────────────────────────────

class _InstalledTab extends StatelessWidget {
  final Future<List<dynamic>> contentFuture;
  const _InstalledTab({required this.contentFuture});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<dynamic>>(
      future: contentFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final protocols = (snapshot.data?[0] as List<ClinicalProtocol>?) ?? [];
        final drugs = (snapshot.data?[1] as List<Drug>?) ?? [];

        final sampleProtocol = protocols.isNotEmpty ? protocols.first : null;
        final sampleDrug = drugs.isNotEmpty ? drugs.first : null;

        return ListView(
          padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
          children: [
            // Safety notice banner
            _SafetyNotice(cs: cs, context: context),
            const SizedBox(height: 20),

            // Bundle version chip
            Chip(
              avatar: Icon(Icons.archive_outlined, color: cs.primary, size: 18),
              label: Text('Bundle version ${ContentCatalog.bundleVersion}'),
              backgroundColor: cs.primaryContainer,
              labelStyle: TextStyle(color: cs.onPrimaryContainer),
            ),
            const SizedBox(height: 16),

            Text(
              'Installed content',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _ContentRow(
              icon: Icons.menu_book_outlined,
              title: 'Clinical protocols',
              detail: '${protocols.length} entries',
            ),
            const Divider(height: 1),
            _ContentRow(
              icon: Icons.medication_outlined,
              title: 'Essential formulary',
              detail: '${drugs.length} entries',
            ),
            const Divider(height: 1),
            _ContentRow(
              icon: Icons.calculate_outlined,
              title: 'Clinical calculators',
              detail: 'Bundled in app binary',
            ),
            const SizedBox(height: 24),

            // Source registry — show one sample panel per type
            Text(
              'Source registry',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (sampleProtocol != null) ...[
              ContentProvenancePanel(
                metadata: ContentCatalog.forProtocol(sampleProtocol),
              ),
              const SizedBox(height: 12),
            ],
            if (sampleDrug != null) ...[
              ContentProvenancePanel(
                metadata: ContentCatalog.forDrug(sampleDrug),
              ),
              const SizedBox(height: 12),
            ],

            // Review workflow
            Text(
              'Review workflow',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const _ReviewStep(
              number: '1',
              text:
                  'Record the official source, edition, and relevant section for each item.',
            ),
            const _ReviewStep(
              number: '2',
              text:
                  'Obtain named clinical and pharmacy review; record reviewers and date.',
            ),
            const _ReviewStep(
              number: '3',
              text:
                  'Publish a versioned offline bundle with release notes; never push executable code.',
            ),
          ],
        );
      },
    );
  }
}

class _SafetyNotice extends StatelessWidget {
  final ColorScheme cs;
  final BuildContext context;
  const _SafetyNotice({required this.cs, required this.context});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: cs.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Clinical content is bundled for offline reference. '
              'Confirm current local policy, medicine availability, '
              'and senior review before any patient-care decision.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  const _ContentRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
          Text(
            detail,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  final String number;
  final String text;
  const _ReviewStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: cs.primaryContainer,
            child: Text(
              number,
              style: TextStyle(color: cs.onPrimaryContainer, fontSize: 11),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 2: Updates
// ─────────────────────────────────────────────────────────────────────────────

class _UpdatesTab extends StatefulWidget {
  const _UpdatesTab();

  @override
  State<_UpdatesTab> createState() => _UpdatesTabState();
}

class _UpdatesTabState extends State<_UpdatesTab> {
  final _sync = ContentSyncService();
  ContentUpdateSummary? _summary;
  bool _checking = false;
  bool _rolling = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final summary = await _sync.checkForUpdates();
    if (mounted) {
      setState(() {
        _summary = summary;
        _checking = false;
      });
    }
  }

  Future<void> _rollback() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Roll back content?'),
        content: const Text(
          'This will delete all downloaded content files and revert to '
          'the version bundled with the app. You can re-download later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Roll back'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _rolling = true);
    await _sync.rollback();
    if (mounted) {
      setState(() {
        _rolling = false;
        _summary = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Content rolled back to bundled version.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final summary = _summary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
      children: [
        // Installed version chip
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: Icon(
                Icons.inventory_2_outlined,
                color: cs.primary,
                size: 18,
              ),
              label: Text('Installed: ${ContentSyncService.installedVersion}'),
            ),
            if (summary != null)
              Chip(
                avatar: Icon(
                  summary.updateAvailable
                      ? Icons.upgrade
                      : Icons.check_circle_outline,
                  color: summary.updateAvailable
                      ? cs.error
                      : Colors.green.shade700,
                  size: 18,
                ),
                label: Text('Latest: ${summary.latestVersion}'),
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Check for updates button
        FilledButton.icon(
          onPressed: _checking ? null : _check,
          icon: _checking
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: Text(_checking ? 'Checking…' : 'Check for updates'),
        ),
        const SizedBox(height: 20),

        // Update summary
        if (summary != null) ...[
          if (!summary.updateAvailable)
            const _InfoTile(
              icon: Icons.check_circle_outline,
              color: Colors.green,
              title: 'Up to date',
              subtitle: 'No new or changed content found.',
            ),
          if (summary.newItems.isNotEmpty) ...[
            Text(
              'New items (${summary.newItems.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ...summary.newItems.map(
              (id) => _ItemTile(
                id: id,
                badge: 'NEW',
                badgeColor: Colors.green.shade700,
                onDefer: () async {
                  await _sync.deferUpdate(id);
                  await _check();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (summary.changedItems.isNotEmpty) ...[
            Text(
              'Changed items (${summary.changedItems.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ...summary.changedItems.map(
              (id) => _ItemTile(
                id: id,
                badge: 'UPDATED',
                badgeColor: cs.primary,
                onDefer: () async {
                  await _sync.deferUpdate(id);
                  await _check();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (summary.deferredItems.isNotEmpty) ...[
            Text(
              'Deferred (${summary.deferredItems.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ...summary.deferredItems.map(
              (id) => _ItemTile(
                id: id,
                badge: 'DEFERRED',
                badgeColor: Colors.orange.shade700,
                trailingLabel: 'Undefer',
                onDefer: () async {
                  await _sync.undeferUpdate(id);
                  await _check();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],

        const Divider(height: 32),

        // Rollback
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.settings_backup_restore, color: cs.error),
          title: const Text('Roll back to bundled content'),
          subtitle: const Text(
            'Deletes downloaded files and reverts to the version shipped with the app.',
          ),
          trailing: _rolling
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : OutlinedButton(
                  onPressed: _rollback,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                    side: BorderSide(color: cs.error),
                  ),
                  child: const Text('Roll back'),
                ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _InfoTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: color),
    title: Text(title),
    subtitle: Text(subtitle),
  );
}

class _ItemTile extends StatelessWidget {
  final String id;
  final String badge;
  final Color badgeColor;
  final String trailingLabel;
  final VoidCallback onDefer;

  const _ItemTile({
    required this.id,
    required this.badge,
    required this.badgeColor,
    this.trailingLabel = 'Defer',
    required this.onDefer,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: badgeColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          badge,
          style: TextStyle(
            color: badgeColor,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(id, style: const TextStyle(fontSize: 13)),
      trailing: TextButton(onPressed: onDefer, child: Text(trailingLabel)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 3: Discrepancy reports
// ─────────────────────────────────────────────────────────────────────────────

class _DiscrepanciesTab extends StatefulWidget {
  const _DiscrepanciesTab();

  @override
  State<_DiscrepanciesTab> createState() => _DiscrepanciesTabState();
}

class _DiscrepanciesTabState extends State<_DiscrepanciesTab> {
  final _sync = ContentSyncService();
  late Future<List<DiscrepancyReport>> _reportsFuture;

  @override
  void initState() {
    super.initState();
    _reportsFuture = _sync.getDiscrepancyReports();
  }

  void _refresh() =>
      setState(() => _reportsFuture = _sync.getDiscrepancyReports());

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all reports?'),
        content: const Text(
          'This permanently deletes all locally stored discrepancy reports.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _sync.clearDiscrepancyReports();
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DiscrepancyReport>>(
      future: _reportsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reports = snapshot.data ?? [];

        if (reports.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.flag_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'No discrepancy reports yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Tap "Report" on any content source panel to file one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Text(
                    '${reports.length} report(s)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _clearAll,
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Clear all'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
                itemCount: reports.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final r = reports[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.flag_outlined,
                      color: Colors.orange,
                    ),
                    title: Text(
                      r.itemId,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${r.concern}\n'
                      'v${r.contentVersion} · '
                      '${_formatDate(r.reportedAt)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}
