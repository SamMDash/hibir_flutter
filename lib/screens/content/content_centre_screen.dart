import 'package:flutter/material.dart';

import '../../data/content_catalog.dart';
import '../../data/drug_data.dart';
import '../../data/protocol_data.dart';
import '../../widgets/content_provenance_panel.dart';

class ContentCentreScreen extends StatelessWidget {
  const ContentCentreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sampleProtocol = ProtocolData.all.first;
    final sampleDrug = DrugData.all.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Content Centre')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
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
                    'Clinical content is bundled for offline reference. Confirm current local policy, medicine availability, and senior review before patient-care decisions.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onErrorContainer,
                          height: 1.35,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Installed content', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _ContentSummaryRow(
            icon: Icons.menu_book_outlined,
            title: 'Clinical protocols',
            detail: '${ProtocolData.all.length} entries | review required',
          ),
          const Divider(height: 1),
          _ContentSummaryRow(
            icon: Icons.medication_outlined,
            title: 'Essential formulary',
            detail: '${DrugData.all.length} entries | review required',
          ),
          const SizedBox(height: 20),
          Text('Source registry', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ContentProvenancePanel(metadata: ContentCatalog.forProtocol(sampleProtocol)),
          const SizedBox(height: 12),
          ContentProvenancePanel(metadata: ContentCatalog.forDrug(sampleDrug)),
          const SizedBox(height: 20),
          Text('Review workflow', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const _ReviewStep(number: '1', text: 'Record the official source, edition, and relevant section.'),
          const _ReviewStep(number: '2', text: 'Obtain clinical and pharmacy review for applicable content.'),
          const _ReviewStep(number: '3', text: 'Publish a versioned offline bundle with release notes.'),
        ],
      ),
    );
  }
}

class _ContentSummaryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _ContentSummaryRow({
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
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
          Text(detail, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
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
          CircleAvatar(radius: 12, backgroundColor: cs.primaryContainer, child: Text(number, style: TextStyle(color: cs.onPrimaryContainer))),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
