import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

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
    final cs = theme.colorScheme;

    Widget buildSliverAppBar() {
      return SliverAppBar(
        expandedHeight: 140,
        pinned: true,
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
        ],
        flexibleSpace: FlexibleSpaceBar(
          titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
          title: Text(
            'Patient Chart',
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
                  AppTheme.medicineColor.withAlpha(30),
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
                        color: AppTheme.medicineColor.withAlpha(30),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: Text(
                        '📋 Records • Electronic Health Record',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.medicineColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    Text(
                      'Local SQLite Records & Task Tracking',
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
            future: _patientsFuture,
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
              }

              if (snapshot.hasError) {
                return CustomScrollView(
                  slivers: [
                    buildSliverAppBar(),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _ErrorView(
                        message: snapshot.error.toString(),
                        onRetry: _load,
                      ),
                    ),
                  ],
                );
              }

              final patients = snapshot.data ?? [];

              if (patients.isEmpty) {
                return CustomScrollView(
                  slivers: [
                    buildSliverAppBar(),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyView(colorScheme: cs, theme: theme),
                    ),
                  ],
                );
              }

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
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppTheme.spaceMd),
                            child: _PatientChartCard(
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
    final cs = theme.colorScheme;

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
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(
                color: overdueCount > 0
                    ? AppTheme.errorColor.withValues(alpha: 0.4)
                    : cs.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: cs.primaryContainer,
                      child: Text(
                        patient.name.isNotEmpty
                            ? patient.name[0].toUpperCase()
                            : '?',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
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
                          Text(
                            '${patient.age} yrs · ${patient.sex} · ${patient.location}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (overdueCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceSm,
                          vertical: AppTheme.spaceXs,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        ),
                        child: Text(
                          '$overdueCount overdue',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ),
                    const SizedBox(width: AppTheme.spaceXs),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: cs.outlineVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),

                // Diagnosis chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spaceMd,
                    vertical: AppTheme.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_hospital_rounded,
                        size: 13,
                        color: cs.primary,
                      ),
                      const SizedBox(width: AppTheme.spaceXs),
                      Flexible(
                        child: Text(
                          patient.diagnosis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.primary,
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
                  const SizedBox(height: AppTheme.spaceMd),
                  const Divider(height: 1),
                  const SizedBox(height: AppTheme.spaceMd),
                  Row(
                    children: [
                      _TaskStat(
                        count: pendingCount,
                        label: 'Pending',
                        color: AppTheme.warningColor,
                        icon: Icons.pending_rounded,
                      ),
                      const SizedBox(width: AppTheme.spaceMd),
                      _TaskStat(
                        count: doneCount,
                        label: 'Done',
                        color: AppTheme.successColor,
                        icon: Icons.check_circle_rounded,
                      ),
                      if (overdueCount > 0) ...[
                        const SizedBox(width: AppTheme.spaceMd),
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
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppTheme.spaceXs),
                        Text(
                          _nextDueLabel(tasks),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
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
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: AppTheme.spaceXs),
        Text(
          '$count $label',
          style: theme.textTheme.labelSmall?.copyWith(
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
        padding: const EdgeInsets.all(AppTheme.spaceXxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 72,
              color: colorScheme.outlineVariant,
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'No patients on record',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spaceSm),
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
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceXxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: AppTheme.spaceLg),
            Text(
              'Failed to load data',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spaceSm),
            Text(
              message,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spaceXl),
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
