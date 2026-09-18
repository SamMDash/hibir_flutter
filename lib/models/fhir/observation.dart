class Observation {
  final String id;
  final String code;
  final String displayName;
  final double? value;
  final String? unit;
  final DateTime effectiveDateTime;

  Observation({
    required this.id,
    required this.code,
    required this.displayName,
    this.value,
    this.unit,
    required this.effectiveDateTime,
  });

  factory Observation.fromJson(Map<String, dynamic> json) {
    final code = json['code']?['coding']?.first;
    final valueQuantity = json['valueQuantity'];

    return Observation(
      id: json['id'] as String,
      code: code?['code'] as String? ?? 'Unknown',
      displayName: code?['display'] as String? ?? 'Unknown',
      value: valueQuantity?['value'] as double?,
      unit: valueQuantity?['unit'] as String?,
      effectiveDateTime: DateTime.parse(json['effectiveDateTime'] as String),
    );
  }
}