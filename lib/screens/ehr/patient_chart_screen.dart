import 'package:flutter/material.dart';
import '../../models/fhir/patient.dart';
import '../../models/fhir/observation.dart';
import '../../models/fhir/condition.dart';
import '../../services/fhir_service.dart';

class PatientChartScreen extends StatefulWidget {
  final String patientId;

  const PatientChartScreen({super.key, required this.patientId});

  @override
  State<PatientChartScreen> createState() => _PatientChartScreenState();
}

class _PatientChartScreenState extends State<PatientChartScreen> {
  late Future<Patient> _patientFuture;
  late Future<List<Observation>> _observationsFuture;
  late Future<List<Condition>> _conditionsFuture;

  final FhirService _fhirService = FhirService();

  @override
  void initState() {
    super.initState();
    _patientFuture = _fhirService.getPatient(widget.patientId);
    _observationsFuture = _fhirService.getObservations(widget.patientId);
    _conditionsFuture = _fhirService.getConditions(widget.patientId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Chart'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPatientDetails(),
            const SizedBox(height: 24),
            _buildObservations(),
            const SizedBox(height: 24),
            _buildConditions(),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientDetails() {
    return FutureBuilder<Patient>(
      future: _patientFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return const Center(child: Text('Error loading patient details'));
        } else if (snapshot.hasData) {
          final patient = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(patient.fullName, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('MRN: ${patient.mrn}'),
              Text('Birth Date: ${patient.birthDate.toLocal().toString().split(' ')[0]}'),
              Text('Gender: ${patient.gender}'),
            ],
          );
        } else {
          return const Center(child: Text('No patient data found'));
        }
      },
    );
  }

  Widget _buildObservations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Observations', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        FutureBuilder<List<Observation>>(
          future: _observationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return const Center(child: Text('Error loading observations'));
            } else if (snapshot.hasData) {
              final observations = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: observations.length,
                itemBuilder: (context, index) {
                  final obs = observations[index];
                  return ListTile(
                    title: Text(obs.displayName),
                    subtitle: Text('${obs.value} ${obs.unit}'),
                    trailing: Text(obs.effectiveDateTime.toLocal().toString().split(' ')[0]),
                  );
                },
              );
            } else {
              return const Center(child: Text('No observations found'));
            }
          },
        ),
      ],
    );
  }

  Widget _buildConditions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Conditions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        FutureBuilder<List<Condition>>(
          future: _conditionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return const Center(child: Text('Error loading conditions'));
            } else if (snapshot.hasData) {
              final conditions = snapshot.data!;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: conditions.length,
                itemBuilder: (context, index) {
                  final cond = conditions[index];
                  return ListTile(
                    title: Text(cond.displayName),
                    subtitle: Text('Status: ${cond.clinicalStatus}'),
                    trailing: Text(cond.onsetDateTime.toLocal().toString().split(' ')[0]),
                  );
                },
              );
            } else {
              return const Center(child: Text('No conditions found'));
            }
          },
        ),
      ],
    );
  }
}