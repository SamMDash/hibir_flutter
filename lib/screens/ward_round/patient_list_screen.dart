
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../constants/theme.dart';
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
                      const SizedBox(height: AppTheme.spaceSm),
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
                      const SizedBox(height: AppTheme.spaceSm),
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
                      const SizedBox(height: AppTheme.spaceSm),
                      TextFormField(
                        controller: locationController,
                        decoration: const InputDecoration(labelText: 'Location (e.g. Ward 3, Bed 5)'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty ? 'Please enter a location' : null,
                      ),
                      const SizedBox(height: AppTheme.spaceSm),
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
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Widget buildSliverAppBar() {
      return SliverAppBar(
        expandedHeight: 140,
        pinned: true,
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshPatientList,
            tooltip: 'Refresh patient list',
          ),
        ],
        flexibleSpace: FlexibleSpaceBar(
          titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
          title: Text(
            'Ward Round',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          background: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryColor.withAlpha(30),
                  cs.surface,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spaceMd,
                        vertical: AppTheme.spaceXs,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: Text(
                        '🏥 Inpatient • Ward Management',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      'Active Inpatient Census & Daily Tracking',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GlassScaffold(
      backgroundColor: cs.surface,
      body: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: TextStyle(
            color: cs.onSurface,
            decoration: TextDecoration.none,
            fontFamily: theme.textTheme.bodyMedium?.fontFamily,
          ),
          child: FutureBuilder<List<Patient>>(
            future: _patients,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CustomScrollView(
                  slivers: [
                    buildSliverAppBar(),
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                );
              } else if (snapshot.hasError) {
                return CustomScrollView(
                  slivers: [
                    buildSliverAppBar(),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceXxl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 56,
                                color: cs.error,
                              ),
                              const SizedBox(height: AppTheme.spaceLg),
                              Text(
                                'Failed to load patients',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceSm),
                              Text(
                                snapshot.error.toString(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceMd),
                              FilledButton.icon(
                                onPressed: _refreshPatientList,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return CustomScrollView(
                  slivers: [
                    buildSliverAppBar(),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spaceXxl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: cs.outlineVariant,
                              ),
                              const SizedBox(height: AppTheme.spaceLg),
                              Text(
                                'No Patients Yet',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spaceSm),
                              Text(
                                'Tap + below to add your first patient for ward round tracking.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              final patients = snapshot.data!;
              return CustomScrollView(
                slivers: [
                  buildSliverAppBar(),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.spaceLg,
                      AppTheme.spaceSm,
                      AppTheme.spaceLg,
                      AppTheme.spaceXxl,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final patient = patients[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                            child: Card(
                              color: cs.surfaceContainerLow,
                              elevation: 0,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          PatientDetailScreen(patient: patient),
                                    ),
                                  );
                                  _refreshPatientList();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: cs.primaryContainer,
                                        child: Text(
                                          patient.name.isNotEmpty
                                              ? patient.name[0].toUpperCase()
                                              : '?',
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: cs.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppTheme.spaceMd),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              patient.name,
                                              style: theme.textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: AppTheme.spaceXs),
                                            Text(
                                              'Age: ${patient.age} · ${patient.sex} · ${patient.location}',
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: cs.onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(height: AppTheme.spaceXs),
                                            Text(
                                              patient.diagnosis,
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: patients.length,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      bodyOverlays: [
        Positioned(
          bottom: 24,
          right: 24,
          child: FloatingActionButton(
            onPressed: _showAddPatientDialog,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
