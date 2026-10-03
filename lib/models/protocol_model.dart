/// Strongly-typed models for Ethiopian STG Clinical Protocols (Phase 3).
/// Each [ClinicalProtocol] encodes a disease condition with all five
/// STG sections: Presentation, Investigations, Management, Treatment, Referral.
library;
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

  String toMarkdown({int indentLevel = 0}) {
    final indent = '  ' * indentLevel;
    final prefix = isWarning ? '**' : '';
    final suffix = isWarning ? '**' : '';
    final buf = StringBuffer('$indent- $prefix$text$suffix');
    for (final sub in subBullets) {
      buf.write('\n$indent  - $sub');
    }
    return buf.toString();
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

  String toMarkdown() {
    final buf = StringBuffer();
    if (primaryLevel.isNotEmpty) {
      buf.writeln('### Primary Level (Health Centre / Primary Hospital)');
      for (final item in primaryLevel) {
        buf.writeln('- $item');
      }
    }
    if (secondaryLevel.isNotEmpty) {
      if (buf.isNotEmpty) buf.writeln();
      buf.writeln('### Secondary Level (General / Specialised Hospital)');
      for (final item in secondaryLevel) {
        buf.writeln('- $item');
      }
    }
    return buf.toString().trim();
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

  String toMarkdown() {
    return bullets.map((b) => b.toMarkdown()).join('\n');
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

  String toMarkdown() {
    final buf = StringBuffer('### $label\n');
    for (final b in bullets) {
      buf.writeln(b.toMarkdown());
    }
    return buf.toString().trim();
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

  String toMarkdown() {
    final buf = StringBuffer();
    for (final r in regimens) {
      if (buf.isNotEmpty) buf.writeln('\n');
      buf.write(r.toMarkdown());
    }
    if (notes.isNotEmpty) {
      if (buf.isNotEmpty) buf.writeln('\n\n---\n');
      buf.writeln('**Notes:**');
      for (final note in notes) {
        buf.writeln('- $note');
      }
    }
    return buf.toString().trim();
  }
}

// ── Top-level Protocol Model ──────────────────────────────────────────────────

@immutable
class ClinicalProtocol {
  final String id;
  final String title;
  final String subtitle; // e.g. 'P. falciparum — Uncomplicated'
  final ProtocolCategory category;
  final ContentMetadata? metadata;

  /// Free-text tags for search matching (abbreviations, synonyms).
  final List<String> searchTags;

  /// Ethiopian STG reference (4th Ed 2021) page / chapter.
  final String? stgReference;

  // Sections (supports String markdown or structured objects)
  final dynamic presentation;
  final dynamic investigations;
  final dynamic management;
  final dynamic treatment;
  final dynamic referralCriteria;

  const ClinicalProtocol({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.metadata,
    this.searchTags = const [],
    this.stgReference,
    required this.presentation,
    required this.investigations,
    required this.management,
    required this.treatment,
    required this.referralCriteria,
  });

  /// Returns the metadata for this protocol, or a default Ethiopian STG metadata.
  ContentMetadata get effectiveMetadata =>
      metadata ??
      ContentMetadata(
        source: 'Ethiopian Standard Treatment Guidelines for Hospitals',
        edition: '4th Edition',
        effectiveDate: DateTime(2021, 1, 1),
        reviewDate: DateTime(2023, 8, 15),
        reviewers: const ['National Clinical Guideline Committee'],
        facilityLevels: const [
          'Health Centre',
          'Primary Hospital',
          'General Hospital'
        ],
        contentVersion: '1.0',
      );

  String get presentationMarkdown {
    if (presentation is String) return presentation as String;
    if (presentation is List<ProtocolBullet>) {
      return (presentation as List<ProtocolBullet>)
          .map((b) => b.toMarkdown())
          .join('\n');
    }
    if (presentation is List) {
      return (presentation as List)
          .map((e) => e is ProtocolBullet ? e.toMarkdown() : '- $e')
          .join('\n');
    }
    return presentation?.toString() ?? '';
  }

  String get investigationsMarkdown {
    if (investigations is String) return investigations as String;
    if (investigations is InvestigationsSection) {
      return (investigations as InvestigationsSection).toMarkdown();
    }
    return investigations?.toString() ?? '';
  }

  String get managementMarkdown {
    if (management is String) return management as String;
    if (management is ManagementSection) {
      return (management as ManagementSection).toMarkdown();
    }
    return management?.toString() ?? '';
  }

  String get treatmentMarkdown {
    if (treatment is String) return treatment as String;
    if (treatment is TreatmentSection) {
      return (treatment as TreatmentSection).toMarkdown();
    }
    return treatment?.toString() ?? '';
  }

  String get referralCriteriaMarkdown {
    if (referralCriteria is String) return referralCriteria as String;
    if (referralCriteria is List<ProtocolBullet>) {
      return (referralCriteria as List<ProtocolBullet>)
          .map((b) => b.toMarkdown())
          .join('\n');
    }
    if (referralCriteria is List) {
      return (referralCriteria as List)
          .map((e) => e is ProtocolBullet ? e.toMarkdown() : '- $e')
          .join('\n');
    }
    return referralCriteria?.toString() ?? '';
  }

  factory ClinicalProtocol.fromJson(Map<String, dynamic> json) {
    final rawPresentation = json['presentation'];
    final dynamic presentation;
    if (rawPresentation is List) {
      presentation = rawPresentation
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      presentation = rawPresentation as String? ?? '';
    }

    final rawInvestigations = json['investigations'];
    final dynamic investigations;
    if (rawInvestigations is Map<String, dynamic>) {
      investigations = InvestigationsSection.fromJson(rawInvestigations);
    } else {
      investigations = rawInvestigations as String? ?? '';
    }

    final rawManagement = json['management'];
    final dynamic management;
    if (rawManagement is Map<String, dynamic>) {
      management = ManagementSection.fromJson(rawManagement);
    } else {
      management = rawManagement as String? ?? '';
    }

    final rawTreatment = json['treatment'];
    final dynamic treatment;
    if (rawTreatment is Map<String, dynamic>) {
      treatment = TreatmentSection.fromJson(rawTreatment);
    } else {
      treatment = rawTreatment as String? ?? '';
    }

    final rawReferral = json['referralCriteria'];
    final dynamic referralCriteria;
    if (rawReferral is List) {
      referralCriteria = rawReferral
          .map((e) => ProtocolBullet.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      referralCriteria = rawReferral as String? ?? '';
    }

    final metadataJson = json['metadata'] as Map<String, dynamic>?;
    final metadata = metadataJson != null
        ? ContentMetadata.fromJson(metadataJson)
        : ContentMetadata(
            source: 'Ethiopian Standard Treatment Guidelines for Hospitals',
            edition: '4th Edition',
            sectionAndPage: json['stgReference'] as String?,
            effectiveDate: DateTime(2021, 1, 1),
            reviewDate: DateTime(2023, 8, 15),
            reviewers: const ['National Clinical Guideline Committee'],
            facilityLevels: const [
              'Health Centre',
              'Primary Hospital',
              'General Hospital'
            ],
            contentVersion: '1.0',
          );

    return ClinicalProtocol(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      category: ProtocolCategory.values.byName(json['category'] as String),
      metadata: metadata,
      searchTags: (json['searchTags'] as List<dynamic>?)?.cast<String>() ?? [],
      presentation: presentation,
      investigations: investigations,
      management: management,
      treatment: treatment,
      referralCriteria: referralCriteria,
      stgReference: json['stgReference'] as String? ?? metadata.sectionAndPage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'category': category.name,
      'metadata': effectiveMetadata.toJson(),
      'searchTags': searchTags,
      'presentation': presentation is List
          ? (presentation as List)
              .map((e) => e is ProtocolBullet ? e.toJson() : e)
              .toList()
          : presentation,
      'investigations': investigations is InvestigationsSection
          ? (investigations as InvestigationsSection).toJson()
          : investigations,
      'management': management is ManagementSection
          ? (management as ManagementSection).toJson()
          : management,
      'treatment': treatment is TreatmentSection
          ? (treatment as TreatmentSection).toJson()
          : treatment,
      'referralCriteria': referralCriteria is List
          ? (referralCriteria as List)
              .map((e) => e is ProtocolBullet ? e.toJson() : e)
              .toList()
          : referralCriteria,
      if (stgReference != null) 'stgReference': stgReference,
    };
  }
}