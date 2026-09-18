import 'package:flutter/material.dart';

import '../../models/content_metadata.dart';
import '../content_provenance_panel.dart';

class ClinicalSafetyShell extends StatelessWidget {
  final ClinicalContentMetadata metadata;
  final Widget child;
  final List<String> warnings;

  const ClinicalSafetyShell({
    super.key,
    required this.metadata,
    required this.child,
    this.warnings = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (warnings.isNotEmpty) _buildWarningPanel(context),
        child,
        const SizedBox(height: 24),
        ContentProvenancePanel(metadata: metadata),
      ],
    );
  }

  Widget _buildWarningPanel(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer),
                const SizedBox(width: 12),
                Text(
                  'Clinical Safety Warning',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: cs.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...warnings.map((warning) => Text(
                  '• $warning',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onErrorContainer,
                    height: 1.4,
                  ),
                )),
          ],
        ),
      ),
    );
  }
}