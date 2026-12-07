
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../constants/theme.dart';
import '../../models/clinical_task.dart';
import '../../models/patient.dart';
import '../../services/database_service.dart';
import '../../widgets/specialty_header_banner.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  late Future<List<ClinicalTask>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _refreshTasks();
  }

  void _refreshTasks() {
    setState(() {
      _tasksFuture = DatabaseService.instance
          .getTasksForPatient(widget.patient.id!);
    });
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Task status helpers
  // ──────────────────────────────────────────────────────────────────────────

  TaskStatus _nextStatus(TaskStatus current) {
    switch (current) {
      case TaskStatus.todo:
        return TaskStatus.inProgress;
      case TaskStatus.inProgress:
        return TaskStatus.done;
      case TaskStatus.done:
        return TaskStatus.todo;
    }
  }

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return AppTheme.greyMedium;
      case TaskStatus.inProgress:
        return AppTheme.infoColor;
      case TaskStatus.done:
        return AppTheme.successColor;
    }
  }

  IconData _statusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Icons.radio_button_unchecked_rounded;
      case TaskStatus.inProgress:
        return Icons.play_circle_outline_rounded;
      case TaskStatus.done:
        return Icons.check_circle_rounded;
    }
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Add Task bottom sheet
  // ──────────────────────────────────────────────────────────────────────────

  Future<void> _showAddTaskSheet() async {
    final formKey = GlobalKey<FormState>();
    final descController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final sheetTheme = Theme.of(sheetCtx);
            final sheetCs = sheetTheme.colorScheme;
            return HibirGlassSurface(
              padding: EdgeInsets.zero,
              margin: const EdgeInsets.all(8),
              radius: AppTheme.radiusXl,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppTheme.spaceXl,
                  right: AppTheme.spaceXl,
                  top: AppTheme.spaceXl,
                  bottom: MediaQuery.viewInsetsOf(sheetCtx).bottom +
                      AppTheme.spaceXl,
                ),
                child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppTheme.spaceXl),
                        decoration: BoxDecoration(
                          color: sheetCs.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),

                    Text(
                      'Add Clinical Task',
                      style: sheetTheme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spaceLg),

                    // Description field
                    TextFormField(
                      controller: descController,
                      autofocus: true,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Task description',
                        hintText: 'e.g., Check CBC results, Adjust insulin dose…',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Please enter a description'
                              : null,
                    ),
                    const SizedBox(height: AppTheme.spaceLg),

                    // Due date picker row
                    InkWell(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: sheetCtx,
                          initialDate: selectedDate,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 1),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                          builder: (dateContext, child) {
                            final dateTheme = Theme.of(dateContext);
                            return Theme(
                              data: dateTheme.copyWith(
                                dialogTheme: dateTheme.dialogTheme.copyWith(
                                  backgroundColor: Colors.transparent,
                                  surfaceTintColor: Colors.transparent,
                                  elevation: 0,
                                ),
                              ),
                              child: HibirGlassSurface(
                                padding: EdgeInsets.zero,
                                margin: const EdgeInsets.all(8),
                                radius: AppTheme.radiusXl,
                                clipBehavior: Clip.antiAlias,
                                child: child ?? const SizedBox.shrink(),
                              ),
                            );
                          },
                        );
                        if (picked != null) {
                          setSheetState(() => selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceLg,
                          vertical: AppTheme.spaceMd,
                        ),
                        decoration: BoxDecoration(
                          color: sheetCs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(
                            color: sheetCs.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: sheetCs.primary,
                            ),
                            const SizedBox(width: AppTheme.spaceMd),
                            Text(
                              'Due: ${DateFormat('EEE, dd MMM yyyy').format(selectedDate)}',
                              style: sheetTheme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: sheetCs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXl),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (formKey.currentState?.validate() ?? false) {
                            final task = ClinicalTask(
                              patientId: widget.patient.id!,
                              description: descController.text.trim(),
                              dueDate: selectedDate,
                            );
                            await DatabaseService.instance.insertTask(task);
                            if (sheetCtx.mounted) {
                              Navigator.of(sheetCtx).pop();
                            }
                          }
                        },
                        icon: const Icon(Icons.add_task_rounded),
                        label: const Text('Add Task'),
                      ),
                    ),
                  ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    _refreshTasks();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Build
  // ──────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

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
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,

                surfaceTintColor: Colors.transparent,

                foregroundColor: cs.onSurface,

                elevation: 0,

                scrolledUnderElevation: 0,

                flexibleSpace: const HibirGlassSurface(
                  padding: EdgeInsets.zero,
                  margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  radius: AppTheme.radiusXl,
                  child: SizedBox.expand(),
                ),
                title: Text(
                  widget.patient.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: HibirGlassActionButton(
                      label: 'Add clinical task',
                      tooltip: 'Add task',
                      icon: const Icon(Icons.add_task_rounded),
                      onPressed: _showAddTaskSheet,
                      width: 48,
                      height: 48,
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: SpecialtyHeaderBanner(
                  badge: '🏥 Ward Round • ${widget.patient.location}',
                  subtitle: 'Age: ${widget.patient.age} · ${widget.patient.sex} · ${widget.patient.diagnosis}',
                  color: AppTheme.primaryColor,
                ),
              ),
              // ── Patient header card ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: _PatientHeaderCard(patient: widget.patient),
              ),

          // ── Quick actions row ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _QuickActionsRow(patient: widget.patient),
          ),

          // ── Tasks section title ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppTheme.spaceXl, AppTheme.spaceXl, AppTheme.spaceXl, AppTheme.spaceXs),
              child: Row(
                children: [
                  Icon(
                    Icons.checklist_rounded,
                    size: 20,
                    color: cs.primary,
                  ),
                  const SizedBox(width: AppTheme.spaceSm),
                  Text(
                    'Clinical Tasks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Tasks list ───────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
            sliver: FutureBuilder<List<ClinicalTask>>(
              future: _tasksFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppTheme.spaceXxl),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Text('Error loading tasks: ${snapshot.error}'),
                    ),
                  );
                }

                final tasks = snapshot.data ?? [];

                if (tasks.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _EmptyTasksPlaceholder(
                      onAddTask: _showAddTaskSheet,
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = tasks[index];
                      return _TaskTile(
                        task: task,
                        statusColor: _statusColor(task.status),
                        statusIcon: _statusIcon(task.status),
                        statusLabel: _statusLabel(task.status),
                        onToggleStatus: () async {
                          final next = _nextStatus(task.status);
                          await DatabaseService.instance
                              .updateTaskStatus(task.id!, next);
                          _refreshTasks();
                        },
                        onDelete: () async {
                          await DatabaseService.instance
                              .deleteTask(task.id!);
                          _refreshTasks();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Task removed')),
                            );
                          }
                        },
                      );
                    },
                    childCount: tasks.length,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  ),
      bodyOverlays: [
        Positioned(
          bottom: 24,
          right: 24,
          child: HibirGlassActionButton(
            label: 'Add clinical task',
            tooltip: 'Add Task',
            icon: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_task_rounded),
                SizedBox(width: 8),
                Text('Add Task'),
              ],
            ),
            onPressed: _showAddTaskSheet,
            width: 132,
            height: 56,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Patient Header Card
// ============================================================================

class _PatientHeaderCard extends StatelessWidget {
  final Patient patient;

  const _PatientHeaderCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(
          AppTheme.spaceLg, AppTheme.spaceLg, AppTheme.spaceLg, AppTheme.spaceXs),
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name row with avatar
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: cs.primary.withValues(alpha: 0.15),
                child: Text(
                  patient.name.isNotEmpty
                      ? patient.name[0].toUpperCase()
                      : '?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: cs.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spaceLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spaceXs),
                    // Age / Sex badge
                    Row(
                      children: [
                        _InfoChip(
                          label: '${patient.age} yrs',
                          icon: Icons.cake_rounded,
                          color: cs.primary,
                        ),
                        const SizedBox(width: AppTheme.spaceSm),
                        _InfoChip(
                          label: patient.sex,
                          icon: patient.sex.toLowerCase() == 'female'
                              ? Icons.female_rounded
                              : Icons.male_rounded,
                          color: patient.sex.toLowerCase() == 'female'
                              ? AppTheme.obgynColor
                              : AppTheme.medicineColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceLg),

          // Location row
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 16,
                color: cs.onPrimaryContainer.withValues(alpha: 0.8),
              ),
              const SizedBox(width: AppTheme.spaceSm),
              Expanded(
                child: Text(
                  patient.location,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onPrimaryContainer.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceMd),

          // Diagnosis chip
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceSm),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: cs.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_hospital_rounded,
                  size: 14,
                  color: cs.primary,
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Flexible(
                  child: Text(
                    patient.diagnosis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Info chip (age/sex badges)
// ============================================================================

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _InfoChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceXs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: AppTheme.spaceXs),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Quick Actions Row
// ============================================================================

class _QuickActionsRow extends StatelessWidget {
  final Patient patient;

  const _QuickActionsRow({required this.patient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final actions = [
      _QuickAction(
        icon: Icons.science_rounded,
        label: 'eGFR',
        color: AppTheme.infoColor,
        onTap: () => _showComingSoon(context, 'eGFR Calculator'),
      ),
      _QuickAction(
        icon: Icons.water_drop_rounded,
        label: 'DKA Protocol',
        color: AppTheme.warningColor,
        onTap: () => _showComingSoon(context, 'DKA Protocol'),
      ),
      _QuickAction(
        icon: Icons.favorite_rounded,
        label: 'Obs Chart',
        color: AppTheme.errorColor,
        onTap: () => _showComingSoon(context, 'Observations Chart'),
      ),
      _QuickAction(
        icon: Icons.medication_rounded,
        label: 'Formulary',
        color: AppTheme.successColor,
        onTap: () => _showComingSoon(context, 'Drug Formulary'),
      ),
    ];

    return Container(
      height: 90,
      margin: const EdgeInsets.symmetric(
          horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceSm),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTheme.spaceMd),
        itemBuilder: (context, index) {
          final a = actions[index];
          return GestureDetector(
            onTap: a.onTap,
            child: Container(
              width: 82,
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                border: Border.all(
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: cs.shadow.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spaceSm),
                    decoration: BoxDecoration(
                      color: a.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(a.icon, size: 20, color: a.color),
                  ),
                  const SizedBox(height: AppTheme.spaceSm),
                  Text(
                    a.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — coming soon'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

// ============================================================================
// Empty state placeholder
// ============================================================================

class _EmptyTasksPlaceholder extends StatelessWidget {
  final VoidCallback onAddTask;

  const _EmptyTasksPlaceholder({required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.playlist_add_check_circle_rounded,
            size: 64,
            color: cs.outlineVariant,
          ),
          const SizedBox(height: AppTheme.spaceLg),
          Text(
            'No tasks yet',
            style: theme.textTheme.titleMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppTheme.spaceSm),
          Text(
            'Tap the button below to add a clinical task',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spaceXl),
          FilledButton.icon(
            onPressed: onAddTask,
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Add First Task'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Task Tile
// ============================================================================

class _TaskTile extends StatelessWidget {
  final ClinicalTask task;
  final Color statusColor;
  final IconData statusIcon;
  final String statusLabel;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  const _TaskTile({
    required this.task,
    required this.statusColor,
    required this.statusIcon,
    required this.statusLabel,
    required this.onToggleStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDone = task.status == TaskStatus.done;
    final now = DateTime.now();
    final isOverdue =
        !isDone && task.dueDate.isBefore(DateTime(now.year, now.month, now.day));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXs),
      child: Slidable(
        key: ValueKey(task.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: 'Delete',
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(AppTheme.radiusLg),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onToggleStatus,
          child: Container(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(
                color: isDone
                    ? AppTheme.successColor.withValues(alpha: 0.3)
                    : cs.outlineVariant.withValues(alpha: 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status icon (tap to cycle)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    statusIcon,
                    size: 24,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: AppTheme.spaceMd),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      Text(
                        task.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: isDone
                              ? cs.onSurface.withValues(alpha: 0.5)
                              : cs.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spaceSm),

                      // Bottom row: status chip + due date
                      Row(
                        children: [
                          // Status chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceSm,
                              vertical: AppTheme.spaceXs,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                            ),
                            child: Text(
                              statusLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spaceSm),

                          // Due date
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: isOverdue
                                ? AppTheme.errorColor
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppTheme.spaceXs),
                          Text(
                            DateFormat('dd MMM').format(task.dueDate),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isOverdue
                                  ? AppTheme.errorColor
                                  : cs.onSurfaceVariant,
                              fontWeight:
                                  isOverdue ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          if (isOverdue) ...[
                            const SizedBox(width: AppTheme.spaceXs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppTheme.spaceXs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              ),
                              child: Text(
                                'Overdue',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.errorColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Chevron hint
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: cs.outlineVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
