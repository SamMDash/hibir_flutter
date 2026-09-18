
import 'package:flutter/foundation.dart';

import 'clinical_task.dart';

@immutable
class Patient {
  final int? id;
  final String name;
  final int age;
  final String sex;
  final String location; // e.g., "Ward 5, Bed 10"
  final String diagnosis;
  final List<ClinicalTask> tasks;

  const Patient({
    this.id,
    required this.name,
    required this.age,
    required this.sex,
    required this.location,
    required this.diagnosis,
    this.tasks = const [],
  });

  // fromJson and toJson methods for database serialization
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as int?,
      name: json['name'] as String,
      age: json['age'] as int,
      sex: json['sex'] as String,
      location: json['location'] as String,
      diagnosis: json['diagnosis'] as String,
      tasks: (json['tasks'] as List<dynamic>?)
              ?.map((taskJson) => ClinicalTask.fromJson(taskJson as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'sex': sex,
      'location': location,
      'diagnosis': diagnosis,
      // Tasks will be stored in a separate table
    };
  }
}