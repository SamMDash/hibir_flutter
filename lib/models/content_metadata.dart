enum ClinicalContentType {
  protocol,
  formulary,
  calculator,
  checklist,
  caseStudy,
}

enum ContentReviewStatus {
  reviewRequired,
  reviewed,
  externallyVerified,
}

enum EvidenceStatus {
  consensus,
  guideline,
  expert,
}

extension ContentReviewStatusX on ContentReviewStatus {
  String get label {
    switch (this) {
      case ContentReviewStatus.reviewRequired:
        return 'Review required';
      case ContentReviewStatus.reviewed:
        return 'Reviewed';
      case ContentReviewStatus.externallyVerified:
        return 'Externally verified';
    }
  }
}

class ClinicalContentMetadata {
  final String itemId;
  final ClinicalContentType type;

  // Source and version
  final String sourceTitle;
  final String sourceEdition;
  final String sourceReference;
  final String sourceUrl;
  final String contentVersion;

  // Review and validity
  final DateTime? effectiveDate;
  final DateTime? reviewDate;
  final List<String> reviewers;
  final ContentReviewStatus reviewStatus;
  final EvidenceStatus evidenceStatus;

  // Scope and safety
  final List<String> facilityScope;
  final String useNotice;

  /// Human-readable summary of what changed in this version of the content.
  /// Null means no recorded changes since initial release.
  final String? changeSummary;

  /// Whether this content has been superseded and should not appear as
  /// current guidance. Deprecated items are still viewable for historical
  /// reference but are clearly marked.
  final bool deprecated;

  const ClinicalContentMetadata({
    required this.itemId,
    required this.type,
    required this.sourceTitle,
    required this.sourceEdition,
    required this.sourceReference,
    required this.sourceUrl,
    required this.contentVersion,
    this.effectiveDate,
    this.reviewDate,
    this.reviewers = const [],
    required this.reviewStatus,
    required this.evidenceStatus,
    required this.facilityScope,
    required this.useNotice,
    this.changeSummary,
    this.deprecated = false,
  });
}

/// Represents the metadata for a piece of clinical content, ensuring it is
/// transparent, auditable, and maintainable, as per the roadmap.
class ContentMetadata {
  /// The official source document or authority for the content.
  /// e.g., "Ethiopian Standard Treatment Guidelines for Hospitals"
  final String source;

  /// The edition or version of the source document.
  /// e.g., "7th Edition"
  final String edition;

  /// The specific section or page number in the source document.
  /// e.g., "Chapter 3, p. 45"
  final String? sectionAndPage;

  /// The date the content became effective.
  final DateTime effectiveDate;

  /// The date the content was last reviewed for accuracy.
  final DateTime reviewDate;

  /// A list of individuals or groups who reviewed the content.
  final List<String> reviewers;

  /// The facility levels where this content is applicable.
  /// e.g., ["Health Centre", "Primary Hospital"]
  final List<String> facilityLevels;

  /// The status of the evidence supporting the content.
  /// e.g., "Strong Recommendation", "Expert Opinion"
  final String? evidenceStatus;

  /// The internal version number of this specific content item.
  final String contentVersion;

  /// Human-readable summary of what changed in this version of the content.
  /// Null means no recorded changes since initial release.
  final String? changeSummary;

  /// Whether this content has been superseded and should not appear as
  /// current guidance. Deprecated items are still viewable for historical
  /// reference but are clearly marked.
  final bool deprecated;

  const ContentMetadata({
    required this.source,
    required this.edition,
    this.sectionAndPage,
    required this.effectiveDate,
    required this.reviewDate,
    required this.reviewers,
    required this.facilityLevels,
    this.evidenceStatus,
    required this.contentVersion,
    this.changeSummary,
    this.deprecated = false,
  });

  factory ContentMetadata.fromJson(Map<String, dynamic> json) {
    return ContentMetadata(
      source: json['source'] as String,
      edition: json['edition'] as String,
      sectionAndPage: json['sectionAndPage'] as String?,
      effectiveDate: DateTime.parse(json['effectiveDate'] as String),
      reviewDate: DateTime.parse(json['reviewDate'] as String),
      reviewers: (json['reviewers'] as List<dynamic>).cast<String>(),
      facilityLevels: (json['facilityLevels'] as List<dynamic>).cast<String>(),
      evidenceStatus: json['evidenceStatus'] as String?,
      contentVersion: json['contentVersion'] as String,
      changeSummary: json['changeSummary'] as String?,
      deprecated: (json['deprecated'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'source': source,
      'edition': edition,
      if (sectionAndPage != null) 'sectionAndPage': sectionAndPage,
      'effectiveDate': effectiveDate.toIso8601String(),
      'reviewDate': reviewDate.toIso8601String(),
      'reviewers': reviewers,
      'facilityLevels': facilityLevels,
      if (evidenceStatus != null) 'evidenceStatus': evidenceStatus,
      'contentVersion': contentVersion,
      if (changeSummary != null) 'changeSummary': changeSummary,
      'deprecated': deprecated,
    };
  }
}