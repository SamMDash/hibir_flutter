
import 'package:flutter/foundation.dart';

enum TaskStatus {
  todo,
  inProgress,
  done,
}

@immutable
class ClinicalTask {
  final int? id;
  final int patientId;
  final String description;
  final TaskStatus status;
  final DateTime dueDate;

  const ClinicalTask({
    this.id,
    required this.patientId,
    required this.description,
    this.status = TaskStatus.todo,
    required this.dueDate,
  });

  ClinicalTask copyWith({
    int? id,
    int? patientId,
    String? description,
    TaskStatus? status,
    DateTime? dueDate,
  }) {
    return ClinicalTask(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      description: description ?? this.description,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  // fromJson and toJson methods for database serialization
  factory ClinicalTask.fromJson(Map<String, dynamic> json) {
    return ClinicalTask(
      id: json['id'] as int?,
      patientId: json['patientId'] as int,
      description: json['description'] as String,
      status: TaskStatus.values.byName(json['status'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'description': description,
      'status': status.name,
      'dueDate': dueDate.toIso8601String(),
    };
  }
}