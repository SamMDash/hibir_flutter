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
    );
  }
}