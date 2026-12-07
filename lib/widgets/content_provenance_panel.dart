import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/theme.dart';
import '../models/content_metadata.dart';
import '../services/content_sync_service.dart';
import 'hibir_glass_components.dart';

class ContentProvenancePanel extends StatelessWidget {
  final ClinicalContentMetadata metadata;

  const ContentProvenancePanel({super.key, required this.metadata});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final warning = metadata.reviewStatus == ContentReviewStatus.reviewRequired;
    final statusColor = warning ? cs.error : AppTheme.successColor;
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTextStyle(
      style: TextStyle(
        color: cs.onSurface,
        decoration: TextDecoration.none,
        fontFamily: theme.textTheme.bodyMedium?.fontFamily,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Icon(Icons.verified_user_outlined, color: cs.primary, size: 20),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    'Content source and review',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  metadata.reviewStatus.label,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceSm),

            // Source title + edition
            Text(
              '${metadata.sourceTitle} (${metadata.sourceEdition})',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTheme.spaceXs),
            Text(
              metadata.sourceReference,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),

            // Use notice
            Text(
              metadata.useNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),

            // Change summary (shown only when present)
            if (metadata.changeSummary != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.history, size: 15, color: cs.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      metadata.changeSummary!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],

            // Reviewer row
            _buildReviewerRow(context),
            const SizedBox(height: 6),

            // Facility scope row
            Row(
              children: [
                Icon(
                  Icons.account_tree_outlined,
                  size: 15,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    metadata.facilityScope.join(' | '),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Version + action buttons
            Row(
              children: [
                Text(
                  'Content ${metadata.contentVersion}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                const Spacer(),
                HibirGlassActionButton(
                  label: 'Open official source',
                  tooltip: 'Open source',
                  icon: const Icon(Icons.open_in_new_rounded),
                  onPressed: () => _openSource(context),
                  width: 48,
                  height: 48,
                  iconSize: 19,
                ),
                const SizedBox(width: 8),
                HibirGlassActionButton(
                  label: 'Report content discrepancy',
                  tooltip: 'Report',
                  icon: const Icon(Icons.flag_outlined),
                  onPressed: () => _showDiscrepancyDialog(context),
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
  );
}

  Widget _buildReviewerRow(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(Icons.rate_review_outlined, size: 15, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Reviewers: ${metadata.reviewers.join(', ')}',
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _openSource(BuildContext context) async {
    final opened = await launchUrl(
      Uri.parse(metadata.sourceUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the source link.')),
      );
    }
  }

  /// Opens the discrepancy report dialog. Stores the report locally and
  /// copies a formatted version to clipboard for easy sharing via email/chat.
  void _showDiscrepancyDialog(BuildContext context) {
    final concernController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => HibirGlassDialog(
        title: const Text('Report a content discrepancy'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Item: ${metadata.itemId}  •  v${metadata.contentVersion}',
              style: Theme.of(ctx).textTheme.labelSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: concernController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Describe the concern',
                hintText:
                    'e.g. "Dose on p.3 differs from current STG — please verify."',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your report is stored locally and is not sent automatically. '
              'Copy and share it with your content team.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final concern = concernController.text.trim();
              if (concern.isEmpty) return;

              await ContentSyncService().saveDiscrepancyReport(
                itemId: metadata.itemId,
                concern: concern,
                contentVersion: metadata.contentVersion,
              );

              // Build a clipboard-friendly plain-text report.
              final report = [
                'HIBIR CONTENT DISCREPANCY REPORT',
                'Item ID: ${metadata.itemId}',
                'Content version: ${metadata.contentVersion}',
                'Source: ${metadata.sourceTitle} (${metadata.sourceEdition})',
                'Concern: $concern',
                'Reported at: ${DateTime.now().toIso8601String()}',
              ].join('\n');

              await Clipboard.setData(ClipboardData(text: report));

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Report saved. A plain-text copy was placed on your clipboard.',
                    ),
                    duration: Duration(seconds: 4),
                  ),
                );
              }
            },
            child: const Text('Save & copy'),
          ),
        ],
      ),
    );
  }
}
