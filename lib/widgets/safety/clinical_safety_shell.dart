import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/theme.dart';
import '../../models/content_metadata.dart';
import '../content_provenance_panel.dart';

/// Wraps a clinical widget (calculator, protocol, checklist) with:
/// - A high-risk "Review Before Use" gate (one-time per content version)
/// - A deprecated-content blocker (when [metadata.deprecated] is true)
/// - Prominent safety warnings panel
/// - A [ContentProvenancePanel] footer
class ClinicalSafetyShell extends StatefulWidget {
  final ClinicalContentMetadata metadata;
  final Widget child;
  final List<String> warnings;
  final bool isHighRisk;
  final String? highRiskNotice;
  final bool showProvenance;

  const ClinicalSafetyShell({
    super.key,
    required this.metadata,
    required this.child,
    this.warnings = const [],
    this.isHighRisk = false,
    this.highRiskNotice,
    this.showProvenance = true,
  });

  @override
  State<ClinicalSafetyShell> createState() => _ClinicalSafetyShellState();
}

class _ClinicalSafetyShellState extends State<ClinicalSafetyShell> {
  /// Whether the user has explicitly acknowledged the deprecated-content warning.
  bool _deprecatedAcknowledged = false;

  /// Whether the high-risk review-before-use gate has been checked and acknowledged.
  bool _isHighRiskAcknowledged = false;
  bool _isLoadingHighRiskState = true;

  @override
  void initState() {
    super.initState();
    _checkHighRiskStatus();
  }

  String get _highRiskPrefKey =>
      'ack_high_risk_${widget.metadata.itemId}_${widget.metadata.contentVersion}';

  Future<void> _checkHighRiskStatus() async {
    if (!widget.isHighRisk) {
      if (mounted) {
        setState(() => _isLoadingHighRiskState = false);
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final isAck = prefs.getBool(_highRiskPrefKey) ?? false;
    if (mounted) {
      setState(() {
        _isHighRiskAcknowledged = isAck;
        _isLoadingHighRiskState = false;
      });
    }
  }

  Future<void> _acknowledgeHighRisk() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_highRiskPrefKey, true);
    if (mounted) {
      setState(() => _isHighRiskAcknowledged = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingHighRiskState) {
      return const Center(child: CircularProgressIndicator());
    }

    // 1. If high-risk and not yet acknowledged, show the review-before-use barrier.
    if (widget.isHighRisk && !_isHighRiskAcknowledged) {
      return _HighRiskReviewBarrier(
        metadata: widget.metadata,
        notice: widget.highRiskNotice,
        warnings: widget.warnings,
        onAcknowledge: _acknowledgeHighRisk,
      );
    }

    // 2. If deprecated and not yet acknowledged, show the blocker.
    if (widget.metadata.deprecated && !_deprecatedAcknowledged) {
      return _DeprecatedContentBlocker(
        metadata: widget.metadata,
        onAcknowledged: () => setState(() => _deprecatedAcknowledged = true),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.metadata.deprecated) _buildDeprecatedBanner(context: context),
        if (widget.isHighRisk) _buildHighRiskBanner(context: context),
        if (widget.warnings.isNotEmpty)
          _buildWarningPanel(context: context, warnings: widget.warnings),
        widget.child,
        if (widget.showProvenance) ...[
          const SizedBox(height: 24),
          ContentProvenancePanel(metadata: widget.metadata),
        ],
      ],
    );
  }

  Widget _buildHighRiskBanner({required BuildContext context}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceMd),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceSm,
      ),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: cs.error, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'High-Risk Clinical Protocol: Double-check all inputs, units & bedside context.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeprecatedBanner({required BuildContext context}) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spaceLg),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceMd,
        vertical: AppTheme.spaceSm,
      ),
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
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningPanel({
    required BuildContext context,
    required List<String> warnings,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.error.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer),
                const SizedBox(width: 12),
                Text(
                  'Clinical Safety Notice & Prerequisites',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: cs.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            ...warnings.map(
              (warning) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: cs.onErrorContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        warning,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onErrorContainer,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen Review-Before-Use gate shown once per content version for high-risk tools.
class _HighRiskReviewBarrier extends StatelessWidget {
  final ClinicalContentMetadata metadata;
  final String? notice;
  final List<String> warnings;
  final VoidCallback onAcknowledge;

  const _HighRiskReviewBarrier({
    required this.metadata,
    this.notice,
    required this.warnings,
    required this.onAcknowledge,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: cs.errorContainer,
              child: Icon(Icons.shield_outlined, size: 40, color: cs.error),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'High-Risk Clinical Calculation',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.error,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Review Required Before Use (v${metadata.contentVersion})',
            style: textTheme.titleSmall?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Principles:',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notice ??
                      'This calculation tool manages high-stakes clinical interventions. '
                          'Incorrect units, weight estimation, or physiological context can cause severe adverse outcomes.\n\n'
                          '• Independent verification by a second clinician is recommended.\n'
                          '• Verify that patient eligibility and contraindications are checked.\n'
                          '• Local hospital policy and senior clinician review supersede any app output.',
                  style: textTheme.bodySmall?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Prerequisite Checks:',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...warnings.map(
              (w) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(w, style: textTheme.bodySmall)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: onAcknowledge,
            icon: const Icon(Icons.check),
            label: const Text(
              'I have reviewed the clinical protocol — Proceed',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: cs.error,
              foregroundColor: cs.onError,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.maybePop(context),
            child: const Text('Cancel & Go Back'),
          ),
          const SizedBox(height: 24),
          ContentProvenancePanel(metadata: metadata),
        ],
      ),
    );
  }
}

/// Full-screen blocker shown when content is deprecated and the user has not
/// yet acknowledged the warning.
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
            style: textTheme.headlineSmall?.copyWith(
              color: cs.error,
              fontWeight: FontWeight.bold,
            ),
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
