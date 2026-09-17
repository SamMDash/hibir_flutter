/// Strongly-typed models for Ethiopian STG Clinical Protocols (Phase 3).
/// Each [ClinicalProtocol] encodes a disease condition with all five
/// STG sections: Presentation, Investigations, Management, Treatment, Referral.
library;

// ── Enums ────────────────────────────────────────────────────────────────────

enum ProtocolCategory {
  infectious,
  obgyn,
  pediatrics,
  medicine,
  surgery,
}

extension ProtocolCategoryX on ProtocolCategory {
  String get label {
    switch (this) {
      case ProtocolCategory.infectious:
        return 'Infectious Disease';
      case ProtocolCategory.obgyn:
        return 'ObGyn';
      case ProtocolCategory.pediatrics:
        return 'Pediatrics';
      case ProtocolCategory.medicine:
        return 'Internal Medicine';
      case ProtocolCategory.surgery:
        return 'Surgery & Trauma';
    }
  }

  String get emoji {
    switch (this) {
      case ProtocolCategory.infectious:
        return '🦠';
      case ProtocolCategory.obgyn:
        return '🤱';
      case ProtocolCategory.pediatrics:
        return '👶';
      case ProtocolCategory.medicine:
        return '🏥';
      case ProtocolCategory.surgery:
        return '🔪';
    }
  }
}

// ── Section Models ────────────────────────────────────────────────────────────

/// A single bullet-point item, optionally with sub-bullets.
class ProtocolBullet {
  final String text;
  final List<String> subBullets;
  final bool isWarning; // rendered in red/amber
  final bool isHighlight; // rendered in primary blue box

  const ProtocolBullet(
    this.text, {
    this.subBullets = const [],
    this.isWarning = false,
    this.isHighlight = false,
  });
}

/// Tier-stratified investigations section.
class InvestigationsSection {
  /// Tests available at Health Center / Primary Hospital.
  final List<String> primaryLevel;

  /// Additional tests at General / Specialised Hospital.
  final List<String> secondaryLevel;

  const InvestigationsSection({
    required this.primaryLevel,
    this.secondaryLevel = const [],
  });
}

/// Non-pharmacological management bullets.
class ManagementSection {
  final List<ProtocolBullet> bullets;
  const ManagementSection({required this.bullets});
}

/// A single treatment regimen entry.
class TreatmentRegimen {
  final String label; // e.g. '1st-line', '2nd-line', 'Alternative'
  final List<ProtocolBullet> bullets;

  const TreatmentRegimen({required this.label, required this.bullets});
}

/// Full treatment section with one or more regimens.
class TreatmentSection {
  final List<TreatmentRegimen> regimens;
  final List<String> notes; // e.g. duration notes, pregnancy warnings

  const TreatmentSection({required this.regimens, this.notes = const []});
}

// ── Top-level Protocol Model ──────────────────────────────────────────────────

class ClinicalProtocol {
  final String id;
  final String title;
  final String subtitle; // e.g. 'P. falciparum — Uncomplicated'
  final ProtocolCategory category;

  /// Free-text tags for search matching (abbreviations, synonyms).
  final List<String> searchTags;

  // Sections
  final List<ProtocolBullet> presentation; // clinical features & red flags
  final InvestigationsSection investigations;
  final ManagementSection management;
  final TreatmentSection treatment;
  final List<ProtocolBullet> referralCriteria;

  /// Ethiopian STG reference (4th Ed 2021) page / chapter.
  final String? stgReference;

  const ClinicalProtocol({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.searchTags = const [],
    required this.presentation,
    required this.investigations,
    required this.management,
    required this.treatment,
    required this.referralCriteria,
    this.stgReference,
  });
}

