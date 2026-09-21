import 'package:flutter/material.dart';

import '../../models/content_metadata.dart';
import '../content_provenance_panel.dart';

/// Wraps a clinical widget (calculator, protocol, checklist) with:
/// - A deprecated-content blocker (when [metadata.deprecated] is true)
/// - Safety warnings panel
/// - A [ContentProvenancePanel] footer
class ClinicalSafetyShell extends StatefulWidget {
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
  State<ClinicalSafetyShell> createState() => _ClinicalSafetyShellState();
}

class _ClinicalSafetyShellState extends State<ClinicalSafetyShell> {
  /// Whether the user has explicitly acknowledged the deprecated-content warning.
  bool _deprecatedAcknowledged = false;

  @override
  Widget build(BuildContext context) {
    // If deprecated and not yet acknowledged, show the blocker.
    if (widget.metadata.deprecated && !_deprecatedAcknowledged) {
      return _DeprecatedContentBlocker(
        metadata: widget.metadata,
        onAcknowledged: () =>
            setState(() => _deprecatedAcknowledged = true),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.metadata.deprecated)
          _DeprecatedBanner(context: context),
        if (widget.warnings.isNotEmpty)
          _WarningPanel(
              context: context, warnings: widget.warnings),
        widget.child,
        const SizedBox(height: 24),
        ContentProvenancePanel(metadata: widget.metadata),
      ],
    );
  }

  Widget _DeprecatedBanner({required BuildContext context}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.block, color: cs.onErrorContainer, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This content has been deprecated and may no longer reflect '
              'current guidance. Consult your latest local STG or senior clinician.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onErrorContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _WarningPanel(
      {required BuildContext context, required List<String> warnings}) {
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
                Icon(Icons.warning_amber_rounded,
                    color: cs.onErrorContainer),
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
            ...warnings.map(
              (warning) => Text(
                '• $warning',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onErrorContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen blocker shown when content is deprecated and the user has not
/// yet acknowledged the warning. The child content is hidden until "I
/// understand, show anyway" is tapped.
class _DeprecatedContentBlocker extends StatelessWidget {
  final ClinicalContentMetadata metadata;
  final VoidCallback onAcknowledged;

  const _DeprecatedContentBlocker({
    required this.metadata,
    required this.onAcknowledged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.block, size: 64, color: cs.error),
          const SizedBox(height: 20),
          Text(
            'Deprecated content',
            style: textTheme.headlineSmall
                ?.copyWith(color: cs.error, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'This item (${metadata.itemId}) has been marked as deprecated '
            'and is no longer current guidance. It is preserved for historical '
            'reference only.\n\n'
            'Consult your current local Standard Treatment Guidelines or a '
            'senior clinician before acting on any information shown here.',
            style: textTheme.bodyMedium?.copyWith(height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          FilledButton.tonal(
            onPressed: onAcknowledged,
            child: const Text('I understand — show anyway'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.maybePop(context),
            child: const Text('Go back'),
          ),
          const SizedBox(height: 32),
          ContentProvenancePanel(metadata: metadata),
        ],
      ),
    );
  }
}