enum ClinicalContentType { protocol, formulary, calculator, checklist, caseStudy }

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
  });
}