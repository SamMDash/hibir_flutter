
import 'package:flutter/material.dart';

import '../../models/patient.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(patient.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Age: ${patient.age}'),
            Text('Sex: ${patient.sex}'),
            Text('Location: ${patient.location}'),
            Text('Diagnosis: ${patient.diagnosis}'),
          ],
        ),
      ),
    );
  }
}