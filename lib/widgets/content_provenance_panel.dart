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
        fontFamilyFallback: AppTheme.fontFallback,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF141E30).withValues(alpha: 0.86)
              : Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : cs.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.verified_user_outlined,
                      color: cs.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Expanded(
                    child: Text(
                      'Content source and review',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      metadata.reviewStatus.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Text(
                '${metadata.sourceTitle} (${metadata.sourceEdition})',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                metadata.sourceReference,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              Text(
                metadata.useNotice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppTheme.spaceSm),
              if (metadata.changeSummary != null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.history_rounded, size: 15, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        metadata.changeSummary!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              _buildReviewerRow(context),
              const SizedBox(height: 6),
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
                      metadata.facilityScope.join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spaceMd),
              Divider(height: 1, color: theme.dividerTheme.color),
              const SizedBox(height: AppTheme.spaceSm),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Content ${metadata.contentVersion}',
                      style: AppTheme.monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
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
