import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../constants/theme.dart';
import '../../models/clinical_task.dart';
import '../../models/patient.dart';
import '../../services/database_service.dart';
import '../ward_round/patient_detail_screen.dart';

/// EHR-style patient chart screen backed by local SQLite database.
///
/// Previously used a mock FHIR API (`https://fhir.hibir.health/fhir`) which
/// always failed. Now shows all ward-round patients with their clinical tasks.
class PatientChartScreen extends StatefulWidget {
  /// [patientId] is kept for API compatibility with callers, but is no longer
  /// used to fetch remote data. Pass any value; the screen loads all patients.
  final String patientId;

  const PatientChartScreen({super.key, required this.patientId});

  @override
  State<PatientChartScreen> createState() => _PatientChartScreenState();
}

class _PatientChartScreenState extends State<PatientChartScreen> {
  late Future<List<Patient>> _patientsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _patientsFuture = DatabaseService.instance.getAllPatients();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Chart (EHR)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
        ],
      ),
      body: FutureBuilder<List<Patient>>(
        future: _patientsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _load,
            );
          }

          final patients = snapshot.data ?? [];

          if (patients.isEmpty) {
            return _EmptyView(colorScheme: colorScheme, theme: theme);
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: patients.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _PatientChartCard(
                patient: patients[index],
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PatientDetailScreen(patient: patients[index]),
                    ),
                  );
                  _load();
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// Patient chart card
// ============================================================================

class _PatientChartCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const _PatientChartCard({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FutureBuilder<List<ClinicalTask>>(
      future: patient.id != null
          ? DatabaseService.instance.getTasksForPatient(patient.id!)
          : Future.value([]),
      builder: (context, taskSnap) {
        final tasks = taskSnap.data ?? [];
        final pendingCount =
            tasks.where((t) => t.status != TaskStatus.done).length;
        final doneCount = tasks.where((t) => t.status == TaskStatus.done).length;
        final overdueCount = tasks.where((t) {
          if (t.status == TaskStatus.done) return false;
          final now = DateTime.now();
          return t.dueDate.isBefore(DateTime(now.year, now.month, now.day));
        }).length;

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: overdueCount > 0
                    ? AppTheme.errorColor.withValues(alpha: 0.4)
                    : colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor:
                          colorScheme.primaryContainer,
                      child: Text(
                        patient.name.isNotEmpty
                            ? patient.name[0].toUpperCase()
                            : '?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
                          Text(
                            '${patient.age} yrs · ${patient.sex} · ${patient.location}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (overdueCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$overdueCount overdue',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.outlineVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Diagnosis chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_hospital_rounded,
                        size: 13,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          patient.diagnosis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                // Task summary (only if there are tasks)
                if (tasks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _TaskStat(
                        count: pendingCount,
                        label: 'Pending',
                        color: AppTheme.warningColor,
                        icon: Icons.pending_rounded,
                      ),
                      const SizedBox(width: 12),
                      _TaskStat(
                        count: doneCount,
                        label: 'Done',
                        color: AppTheme.successColor,
                        icon: Icons.check_circle_rounded,
                      ),
                      if (overdueCount > 0) ...[
                        const SizedBox(width: 12),
                        _TaskStat(
                          count: overdueCount,
                          label: 'Overdue',
                          color: AppTheme.errorColor,
                          icon: Icons.warning_amber_rounded,
                        ),
                      ],
                      const Spacer(),
                      // Next due date
                      if (tasks.isNotEmpty) ...[
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _nextDueLabel(tasks),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _nextDueLabel(List<ClinicalTask> tasks) {
    final pending = tasks
        .where((t) => t.status != TaskStatus.done)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (pending.isEmpty) return 'All done';
    final d = pending.first.dueDate;
    return 'Next: ${DateFormat('dd MMM').format(d)}';
  }
}

// ============================================================================
// Task stat chip
// ============================================================================

class _TaskStat extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final IconData icon;

  const _TaskStat({
    required this.count,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(
          '$count $label',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Empty / Error states
// ============================================================================

class _EmptyView extends StatelessWidget {
  final ColorScheme colorScheme;
  final ThemeData theme;

  const _EmptyView({required this.colorScheme, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 72,
              color: colorScheme.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No patients on record',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add patients via the Ward Round screen to see their charts here.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load data',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}