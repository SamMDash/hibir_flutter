
import 'package:flutter/material.dart';

import '../../models/patient.dart';
import '../../services/database_service.dart';
import 'patient_detail_screen.dart';

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  late Future<List<Patient>> _patients;

  @override
  void initState() {
    super.initState();
    _refreshPatientList();
  }

  void _refreshPatientList() {
    setState(() {
      _patients = DatabaseService.instance.getAllPatients();
    });
  }

  Future<void> _showAddPatientDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    String sex = 'Male';
    final locationController = TextEditingController();
    final diagnosisController = TextEditingController();

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Patient'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Patient Name'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Please enter a name' : null,
                      ),
                      TextFormField(
                        controller: ageController,
                        decoration: const InputDecoration(labelText: 'Age'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Please enter age';
                          if (int.tryParse(value.trim()) == null) return 'Please enter a valid number';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: sex,
                        decoration: const InputDecoration(labelText: 'Sex'),
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male')),
                          DropdownMenuItem(value: 'Female', child: Text('Female')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => sex = val);
                          }
                        },
                      ),
                      TextFormField(
                        controller: locationController,
                        decoration: const InputDecoration(labelText: 'Location (e.g. Ward 3, Bed 5)'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Please enter a location' : null,
                      ),
                      TextFormField(
                        controller: diagnosisController,
                        decoration: const InputDecoration(labelText: 'Diagnosis'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Please enter a diagnosis' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      final newPatient = Patient(
                        name: nameController.text.trim(),
                        age: int.parse(ageController.text.trim()),
                        sex: sex,
                        location: locationController.text.trim(),
                        diagnosis: diagnosisController.text.trim(),
                      );
                      await DatabaseService.instance.insertPatient(newPatient);
                      if (context.mounted) {
                        Navigator.of(context).pop(true);
                      }
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (added == true) {
      _refreshPatientList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ward Round'),
      ),
      body: FutureBuilder<List<Patient>>(
        future: _patients,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No patients yet.'));
          }

          final patients = snapshot.data!;
          return ListView.builder(
            itemCount: patients.length,
            itemBuilder: (context, index) {
              final patient = patients[index];
              return ListTile(
                title: Text(patient.name),
                subtitle: Text(patient.diagnosis),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PatientDetailScreen(patient: patient),
                    ),
                  );
                  _refreshPatientList();
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPatientDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}