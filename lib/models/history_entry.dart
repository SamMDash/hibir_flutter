class HistoryEntry {
  final int? id;
  final String? patientId;
  final String module;
  final String calculatorId;
  final String title;
  final String summary;
  final String? detailsJson;
  final DateTime createdAt;

  const HistoryEntry({
    this.id,
    this.patientId,
    required this.module,
    required this.calculatorId,
    required this.title,
    required this.summary,
    this.detailsJson,
    required this.createdAt,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'patient_id': patientId,
      'module': module,
      'calculator_id': calculatorId,
      'title': title,
      'summary': summary,
      'details_json': detailsJson,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory HistoryEntry.fromMap(Map<String, Object?> map) {
    return HistoryEntry(
      id: map['id'] as int?,
      patientId: map['patient_id'] as String?,
      module: map['module'] as String? ?? '',
      calculatorId: map['calculator_id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      summary: map['summary'] as String? ?? '',
      detailsJson: map['details_json'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as int?) ?? 0,
      ),
    );
  }
}
