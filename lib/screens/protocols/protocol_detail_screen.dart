import 'package:flutter/material.dart';
import '../../constants/theme.dart';
import '../../models/protocol_model.dart';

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

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final color = _categoryColor();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar header ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: cs.surface,
            foregroundColor: cs.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(56, 0, 16, 14),
              title: Text(
                protocol.title,
                style: const TextStyle(
                  fontSize: 17,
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
                    padding: const EdgeInsets.fromLTRB(16, 48, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${protocol.category.emoji} ${protocol.category.label}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // STG Reference chip
                if (protocol.stgReference != null) ...[
                  _ReferenceChip(label: protocol.stgReference!),
                  const SizedBox(height: 16),
                ],

                // 1. Clinical Presentation
                _SectionCard(
                  title: 'Clinical Presentation',
                  emoji: '🩺',
                  color: color,
                  child: _BulletList(bullets: protocol.presentation),
                ),
                const SizedBox(height: 12),

                // 2. Investigations
                _SectionCard(
                  title: 'Investigations (Ix)',
                  emoji: '🔬',
                  color: color,
                  child: _InvestigationsWidget(inv: protocol.investigations),
                ),
                const SizedBox(height: 12),

                // 3. Management
                _SectionCard(
                  title: 'Management (Mx)',
                  emoji: '📋',
                  color: color,
                  child: _BulletList(bullets: protocol.management.bullets),
                ),
                const SizedBox(height: 12),

                // 4. Treatment
                _SectionCard(
                  title: 'Treatment (Tx)',
                  emoji: '💊',
                  color: color,
                  child: _TreatmentWidget(
                    treatment: protocol.treatment,
                    color: color,
                  ),
                ),
                const SizedBox(height: 12),

                // 5. Referral Criteria
                _SectionCard(
                  title: 'Referral Criteria',
                  emoji: '🚨',
                  color: AppTheme.errorColor,
                  child: _BulletList(bullets: protocol.referralCriteria),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reference Chip ────────────────────────────────────────────────────────────

class _ReferenceChip extends StatelessWidget {
  final String label;
  const _ReferenceChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.menu_book_outlined,
            size: 14, color: cs.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: cs.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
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
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (tappable to collapse)
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Text(widget.emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: widget.color,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: theme.colorScheme.outlineVariant,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: widget.color.withAlpha(60)),
          // Collapsible content
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: widget.child,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ── Bullet List ───────────────────────────────────────────────────────────────

class _BulletList extends StatelessWidget {
  final List<ProtocolBullet> bullets;
  const _BulletList({required this.bullets});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets.map((b) => _BulletItem(bullet: b)).toList(),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final ProtocolBullet bullet;
  const _BulletItem({required this.bullet});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '•  ',
              style: TextStyle(
                color: bullet.isWarning
                    ? AppTheme.errorColor
                    : bullet.isHighlight
                        ? cs.primary
                        : cs.onSurfaceVariant,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: Text(
                bullet.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.45,
                  color: bullet.isWarning
                      ? AppTheme.errorColor
                      : bullet.isHighlight
                          ? cs.primary
                          : null,
                  fontWeight: bullet.isWarning || bullet.isHighlight
                      ? FontWeight.w600
                      : null,
                ),
              ),
            ),
          ],
        ),
        if (bullet.subBullets.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 18, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: bullet.subBullets
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '◦  ',
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              s,
                              style: theme.textTheme.bodySmall?.copyWith(
                                height: 1.4,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );

    if (bullet.isHighlight) {
      content = Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer.withAlpha(80),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                Theme.of(context).colorScheme.primaryContainer.withAlpha(160),
          ),
        ),
        child: content,
      );
    } else if (bullet.isWarning) {
      content = Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.errorColor.withAlpha(16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.errorColor.withAlpha(80)),
        ),
        child: content,
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: content,
      );
    }

    return content;
  }
}

// ── Investigations Widget ─────────────────────────────────────────────────────

class _InvestigationsWidget extends StatelessWidget {
  final InvestigationsSection inv;
  const _InvestigationsWidget({required this.inv});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Primary level
        _TierHeader(
            label: '🏥 Health Centre / Primary Hospital', color: AppTheme.accentTeal),
        const SizedBox(height: 6),
        ...inv.primaryLevel.map((t) => _SimpleListItem(text: t)),
        if (inv.secondaryLevel.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TierHeader(
              label: '🏛 General / Specialised Hospital',
              color: cs.primary),
          const SizedBox(height: 6),
          ...inv.secondaryLevel.map((t) => _SimpleListItem(text: t)),
        ],
      ],
    );
  }
}

class _TierHeader extends StatelessWidget {
  final String label;
  final Color color;
  const _TierHeader({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _SimpleListItem extends StatelessWidget {
  final String text;
  const _SimpleListItem({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          Expanded(
            child: Text(
              text,
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Treatment Widget ──────────────────────────────────────────────────────────

class _TreatmentWidget extends StatelessWidget {
  final TreatmentSection treatment;
  final Color color;
  const _TreatmentWidget({required this.treatment, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...treatment.regimens.map(
          (r) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Regimen label
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  r.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              _BulletList(bullets: r.bullets),
              const SizedBox(height: 10),
            ],
          ),
        ),
        // Notes
        if (treatment.notes.isNotEmpty) ...[
          Divider(color: color.withAlpha(40)),
          const SizedBox(height: 4),
          Text(
            '📝 Notes',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          ...treatment.notes.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ℹ️  ',
                      style: theme.textTheme.bodySmall),
                  Expanded(
                    child: Text(
                      n,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.4,
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

