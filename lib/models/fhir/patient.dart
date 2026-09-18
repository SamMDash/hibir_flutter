class Patient {
  final String id;
  final String familyName;
  final String givenName;
  final DateTime birthDate;
  final String gender;
  final String mrn;

  Patient({
    required this.id,
    required this.familyName,
    required this.givenName,
    required this.birthDate,
    required this.gender,
    required this.mrn,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    // This is a simplified parser. A real implementation would be more robust.
    final name = (json['name'] as List<dynamic>?)?.first;
    final identifier = (json['identifier'] as List<dynamic>?)?.first;

    return Patient(
      id: json['id'] as String,
      familyName: name?['family'] as String? ?? 'Unknown',
      givenName: (name?['given'] as List<dynamic>?)?.first as String? ?? 'Unknown',
      birthDate: DateTime.parse(json['birthDate'] as String),
      gender: json['gender'] as String,
      mrn: identifier?['value'] as String? ?? 'Unknown',
    );
  }

  String get fullName => '$givenName $familyName';
}