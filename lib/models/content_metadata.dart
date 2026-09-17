enum ClinicalContentType { protocol, formulary }

enum ContentReviewStatus { reviewRequired, reviewed }

extension ContentReviewStatusX on ContentReviewStatus {
  String get label {
    switch (this) {
      case ContentReviewStatus.reviewRequired:
        return 'Review required';
      case ContentReviewStatus.reviewed:
        return 'Reviewed';
    }
  }
}

class ClinicalContentMetadata {
  final String itemId;
  final ClinicalContentType type;
  final String sourceTitle;
  final String sourceReference;
  final String sourceUrl;
  final String contentVersion;
  final ContentReviewStatus reviewStatus;
  final String reviewerLabel;
  final List<String> facilityScope;
  final String useNotice;

  const ClinicalContentMetadata({
    required this.itemId,
    required this.type,
    required this.sourceTitle,
    required this.sourceReference,
    required this.sourceUrl,
    required this.contentVersion,
    required this.reviewStatus,
    required this.reviewerLabel,
    required this.facilityScope,
    required this.useNotice,
  });
}
