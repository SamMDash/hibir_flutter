class Condition {
  final String id;
  final String code;
  final String displayName;
  final String clinicalStatus;
  final String verificationStatus;
  final DateTime onsetDateTime;

  Condition({
    required this.id,
    required this.code,
    required this.displayName,
    required this.clinicalStatus,
    required this.verificationStatus,
    required this.onsetDateTime,
  });

  factory Condition.fromJson(Map<String, dynamic> json) {
    final code = json['code']?['coding']?.first;

    return Condition(
      id: json['id'] as String,
      code: code?['code'] as String? ?? 'Unknown',
      displayName: code?['display'] as String? ?? 'Unknown',
      clinicalStatus: json['clinicalStatus']?['coding']?.first?['code'] as String? ?? 'Unknown',
      verificationStatus: json['verificationStatus']?['coding']?.first?['code'] as String? ?? 'Unknown',
      onsetDateTime: DateTime.parse(json['onsetDateTime'] as String),
    );
  }
}