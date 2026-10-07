import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../../constants/theme.dart';
import '../../models/protocol_model.dart';
import '../../data/content_catalog.dart';
import '../../widgets/safety/clinical_safety_shell.dart';

/// Detail view for a single clinical protocol.
/// Renders all 5 sections: Presentation, Investigations, Management,
/// Treatment, and Referral Criteria in a sliver-based scrollable layout.
class ProtocolDetailScreen extends StatelessWidget {
  final ClinicalProtocol protocol;

  const ProtocolDetailScreen({super.key, required this.protocol});

  // ── Colour helper ─────────────────────────────────────────────────────────

  Color _categoryColor() {
    switch (protocol.category) {
      case ProtocolCategory.infectious:
        return AppTheme.accentTeal;
      case ProtocolCategory.obgyn:
        return AppTheme.obgynColor;
      case ProtocolCategory.pediatrics:
        return AppTheme.pediatricsColor;
      case ProtocolCategory.medicine:
        return AppTheme.medicineColor;
      case ProtocolCategory.surgery:
        return AppTheme.surgeryColor;
    }
  }

  // ── Markdown Style ────────────────────────────────────────────────────────

  MarkdownStyleSheet _createMarkdownStyleSheet(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final cs = theme.colorScheme;

    return MarkdownStyleSheet(
      p: textTheme.bodyLarge?.copyWith(height: 1.5),
      h1: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
      h2: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      h3: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      h4: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
      listBullet: textTheme.bodyLarge,
      blockquoteDecoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.1),
        border: Border(
          left: BorderSide(color: cs.primary, width: 4),
        ),
      ),
      blockquotePadding: const EdgeInsets.all(AppTheme.spaceLg),
      code: textTheme.bodyMedium?.copyWith(
        fontFamily: 'SpaceMono',
        backgroundColor: cs.surfaceContainerHighest,
      ),
      codeblockDecoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = _categoryColor();
    final markdownStyle = _createMarkdownStyleSheet(context);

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
          child: CustomScrollView(
        slivers: [
          // ── SliverAppBar header ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: cs.surface,
            foregroundColor: cs.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(
                  60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
              title: Text(
                protocol.title,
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
                      color.withAlpha(30),
                      cs.surface,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceMd,
                              vertical: AppTheme.spaceXs),
                          decoration: BoxDecoration(
                            color: color.withAlpha(30),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Text(
                            '${protocol.category.emoji} ${protocol.category.label}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          protocol.subtitle,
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
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm,
                AppTheme.spaceLg, AppTheme.spaceXxl),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ClinicalSafetyShell(
                  metadata: ContentCatalog.forProtocol(protocol),
                  warnings: const [
                    'Verify current local hospital guidelines, medication stock, and senior clinician review before starting therapy.',
                    'Emergency Escalation: If danger signs (severe dehydration, altered mentation, respiratory distress, shock) are present, stabilize ABCs and prepare immediate referral.',
                  ],
                  showProvenance: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Clinical Presentation
                      _SectionCard(
                        title: 'Clinical Presentation',
                        emoji: '🩺',
                        color: color,
                        child: MarkdownBody(
                          data: protocol.presentationMarkdown,
                          styleSheet: markdownStyle,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),

                      // 2. Investigations
                      _SectionCard(
                        title: 'Investigations (Ix)',
                        emoji: '🔬',
                        color: color,
                        child: MarkdownBody(
                          data: protocol.investigationsMarkdown,
                          styleSheet: markdownStyle,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),

                      // 3. Management
                      _SectionCard(
                        title: 'Management (Mx)',
                        emoji: '📋',
                        color: color,
                        child: MarkdownBody(
                          data: protocol.managementMarkdown,
                          styleSheet: markdownStyle,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),

                      // 4. Treatment
                      _SectionCard(
                        title: 'Treatment (Tx)',
                        emoji: '💊',
                        color: color,
                        child: MarkdownBody(
                          data: protocol.treatmentMarkdown,
                          styleSheet: markdownStyle,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceMd),

                      // 5. Referral Criteria
                      _SectionCard(
                        title: 'Referral Criteria',
                        emoji: '🚨',
                        color: AppTheme.errorColor,
                        child: MarkdownBody(
                          data: protocol.referralCriteriaMarkdown,
                          styleSheet: markdownStyle,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

// ── Section Card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatefulWidget {
  final String title;
  final String emoji;
  final Color color;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.child,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cs = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.2 : 0.4),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header (tappable to collapse)
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
                child: Row(
                  children: [
                    Text(widget.emoji,
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18)),
                    const SizedBox(width: AppTheme.spaceSm),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: widget.color,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: cs.outlineVariant,
                    ),
                  ],
                ),
              ),
            ),
            // Collapsible content (includes divider so collapsed card is clean)
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: cs.outlineVariant
                              .withValues(alpha: isDark ? 0.2 : 0.35),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceLg),
                          child: widget.child,
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
