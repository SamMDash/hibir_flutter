/// Strongly-typed models for Ethiopian STG Clinical Protocols (Phase 3).
/// Each [ClinicalProtocol] encodes a disease condition with all five
/// STG sections: Presentation, Investigations, Management, Treatment, Referral.
import 'package:flutter/foundation.dart';

import 'content_metadata.dart';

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
@immutable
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

  factory ProtocolBullet.fromJson(Map<String, dynamic> json) {
    return ProtocolBullet(
      json['text'] as String,
      subBullets: (json['subBullets'] as List<dynamic>?)?.cast<String>() ?? [],
      isWarning: json['isWarning'] as bool? ?? false,
      isHighlight: json['isHighlight'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'subBullets': subBullets,
      'isWarning': isWarning,
      'isHighlight': isHighlight,
    };
  }
}

/// Tier-stratified investigations section.
@immutable
class InvestigationsSection {
  /// Tests available at Health Center / Primary Hospital.
  final List<String> primaryLevel;

  /// Additional tests at General / Specialised Hospital.
  final List<String> secondaryLevel;

  const InvestigationsSection({
    required this.primaryLevel,
    this.secondaryLevel = const [],
  });

  factory InvestigationsSection.fromJson(Map<String, dynamic> json) {
    return InvestigationsSection(
      primaryLevel: (json['primaryLevel'] as List<dynamic>).cast<String>(),
      secondaryLevel:
          (json['secondaryLevel'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primaryLevel': primaryLevel,
      'secondaryLevel': secondaryLevel,
    };
  }
}

/// Non-pharmacological management bullets.
@immutable
class ManagementSection {
  final List<ProtocolBullet> bullets;
  const ManagementSection({required this.bullets});

  factory ManagementSection.fromJson(Map<String, dynamic> json) {
    return ManagementSection(
      bullets: (json['bullets'] as List<dynamic>)
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bullets': bullets.map((e) => e.toJson()).toList(),
    };
  }
}

/// A single treatment regimen entry.
@immutable
class TreatmentRegimen {
  final String label; // e.g. '1st-line', '2nd-line', 'Alternative'
  final List<ProtocolBullet> bullets;

  const TreatmentRegimen({required this.label, required this.bullets});

  factory TreatmentRegimen.fromJson(Map<String, dynamic> json) {
    return TreatmentRegimen(
      label: json['label'] as String,
      bullets: (json['bullets'] as List<dynamic>)
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'bullets': bullets.map((e) => e.toJson()).toList(),
    };
  }
}

/// Full treatment section with one or more regimens.
@immutable
class TreatmentSection {
  final List<TreatmentRegimen> regimens;
  final List<String> notes; // e.g. duration notes, pregnancy warnings

  const TreatmentSection({required this.regimens, this.notes = const []});

  factory TreatmentSection.fromJson(Map<String, dynamic> json) {
    return TreatmentSection(
      regimens: (json['regimens'] as List<dynamic>)
          .map((e) => TreatmentRegimen.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: (json['notes'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'regimens': regimens.map((e) => e.toJson()).toList(),
      'notes': notes,
    };
  }
}

// ── Top-level Protocol Model ──────────────────────────────────────────────────

@immutable
class ClinicalProtocol {
  final String id;
  final String title;
  final String subtitle; // e.g. 'P. falciparum — Uncomplicated'
  final ProtocolCategory category;
  final ContentMetadata metadata;

  /// Free-text tags for search matching (abbreviations, synonyms).
  final List<String> searchTags;

  // Sections
  final String presentation; // clinical features & red flags
  final String investigations;
  final String management;
  final String treatment;
  final String referralCriteria;

  const ClinicalProtocol({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.metadata,
    this.searchTags = const [],
    required this.presentation,
    required this.investigations,
    required this.management,
    required this.treatment,
    required this.referralCriteria,
  });

  factory ClinicalProtocol.fromJson(Map<String, dynamic> json) {
    return ClinicalProtocol(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      category: ProtocolCategory.values.byName(json['category'] as String),
      metadata: ContentMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      searchTags: (json['searchTags'] as List<dynamic>?)?.cast<String>() ?? [],
      presentation: json['presentation'] as String,
      investigations: json['investigations'] as String,
      management: json['management'] as String,
      treatment: json['treatment'] as String,
      referralCriteria: json['referralCriteria'] as String,
    );
  }
}

  factory ClinicalProtocol.fromJson(Map<String, dynamic> json) {
    return ClinicalProtocol(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      category: ProtocolCategory.values.byName(json['category'] as String),
      searchTags: (json['searchTags'] as List<dynamic>?)?.cast<String>() ?? [],
      presentation: (json['presentation'] as List<dynamic>)
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList(),
      investigations: InvestigationsSection.fromJson(
          json['investigations'] as Map<String, dynamic>),
      management:
          ManagementSection.fromJson(json['management'] as Map<String, dynamic>),
      treatment:
          TreatmentSection.fromJson(json['treatment'] as Map<String, dynamic>),
      referralCriteria: (json['referralCriteria'] as List<dynamic>)
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList(),
      stgReference: json['stgReference'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'category': category.name,
      'searchTags': searchTags,
      'presentation': presentation.map((e) => e.toJson()).toList(),
      'investigations': investigations.toJson(),
      'management': management.toJson(),
      'treatment': treatment.toJson(),
      'referralCriteria': referralCriteria.map((e) => e.toJson()).toList(),
      'stgReference': stgReference,
    };
  }
}