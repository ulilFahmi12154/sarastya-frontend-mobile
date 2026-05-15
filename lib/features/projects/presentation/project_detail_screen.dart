import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/provider/auth_provider.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/presentation/task_form_screen.dart';
import '../../tasks/provider/task_provider.dart';
import '../../tasks/widgets/task_card.dart';
import '../models/project_model.dart';
import '../provider/project_provider.dart';
import 'project_form_screen.dart';
import 'project_list_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({required this.projectId, super.key});

  static const routeName = '/project-detail';

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetail();
    });
  }

  Future<void> _loadDetail({bool showError = false}) async {
    final projectProvider = context.read<ProjectProvider>();
    final taskProvider = context.read<TaskProvider>();

    await Future.wait([
      projectProvider.fetchProjectById(widget.projectId),
      taskProvider.fetchTasks(),
    ]);

    if (!mounted) return;
    if (projectProvider.isUnauthorized || taskProvider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    if (showError &&
        (projectProvider.errorMessage != null ||
            taskProvider.errorMessage != null)) {
      _showSnackBar(
        projectProvider.errorMessage ??
            taskProvider.errorMessage ??
            'Gagal memuat detail project.',
      );
    }
  }

  Future<void> _openProjectForm(ProjectModel project) async {
    final result = await Navigator.of(
      context,
    ).pushNamed(ProjectFormScreen.routeName, arguments: project);

    if (!mounted) return;
    if (result == true) {
      await _loadDetail();
    }
  }

  Future<void> _openTaskForm({TaskModel? task}) async {
    final result = await Navigator.of(context).pushNamed(
      TaskFormScreen.routeName,
      arguments: TaskFormArgs(projectId: widget.projectId, task: task),
    );

    if (!mounted) return;
    if (result == true) {
      await _loadDetail();
    }
  }

  Future<void> _deleteProject(ProjectModel project) async {
    final confirmed = await _confirm(
      title: 'Delete project?',
      message: 'Project "${project.name}" dan task terkait akan dihapus.',
    );
    if (!mounted || !confirmed) return;

    final provider = context.read<ProjectProvider>();
    final success = await provider.deleteProject(project.id);

    if (!mounted) return;
    if (provider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    if (success) {
      _showSnackBar('Project berhasil dihapus.');
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(ProjectListScreen.routeName, (route) => false);
    } else {
      _showSnackBar(provider.errorMessage ?? 'Gagal menghapus project.');
    }
  }

  Future<void> _deleteTask(TaskModel task) async {
    final confirmed = await _confirm(
      title: 'Delete task?',
      message: 'Task "${task.title}" akan dihapus.',
    );
    if (!mounted || !confirmed) return;

    final provider = context.read<TaskProvider>();
    final success = await provider.deleteTask(task.id);

    if (!mounted) return;
    if (provider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    _showSnackBar(
      success
          ? 'Task berhasil dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus task.',
    );
    if (success) await _loadDetail();
  }

  Future<void> _updateTaskStatus(TaskModel task, String status) async {
    if (task.status == status) return;
    if (task.id.isEmpty) {
      _showSnackBar('Task belum memiliki ID valid.');
      return;
    }

    final provider = context.read<TaskProvider>();
    final success = await provider.updateTask(
      task.id,
      task.copyWith(status: status),
    );

    if (!mounted) return;
    if (provider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    _showSnackBar(
      success
          ? 'Status task diupdate.'
          : provider.errorMessage ?? 'Gagal mengupdate status.',
    );
    if (success) await _loadDetail();
  }

  Future<bool> _confirm({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  List<TaskModel> _mergeTasks(ProjectModel project, List<TaskModel> allTasks) {
    final merged = <TaskModel>[];
    final seen = <String>{};

    void addTask(TaskModel task) {
      final key = task.id.isNotEmpty
          ? task.id
          : '${task.projectId}-${task.title}-${task.dueDate}';
      if (seen.add(key)) merged.add(task);
    }

    for (final task in project.tasks) {
      addTask(
        task.projectId.isEmpty ? task.copyWith(projectId: project.id) : task,
      );
    }
    for (final task in allTasks.where((task) => task.projectId == project.id)) {
      addTask(task);
    }

    return merged;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ProjectProvider, TaskProvider>(
      builder: (context, projectProvider, taskProvider, _) {
        final project = projectProvider.selectedProject;
        final isInitialLoading =
            (projectProvider.isLoading || taskProvider.isLoading) &&
            project == null;

        return Scaffold(
          appBar: AppBar(
            title: Text(project?.name ?? 'Project Detail'),
            actions: [
              if (project != null) ...[
                IconButton(
                  tooltip: 'Edit project',
                  onPressed: () => _openProjectForm(project),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete project',
                  onPressed: () => _deleteProject(project),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ],
          ),
          body: SafeArea(
            child: isInitialLoading
                ? const LoadingView(message: 'Memuat detail project...')
                : project == null
                ? ErrorView(
                    message:
                        projectProvider.errorMessage ??
                        'Project tidak ditemukan.',
                    onRetry: () => _loadDetail(showError: true),
                  )
                : _ProjectDetailBody(
                    project: project,
                    tasks: _mergeTasks(project, taskProvider.tasks),
                    onRefresh: () => _loadDetail(showError: true),
                    onAddTask: () => _openTaskForm(),
                    onEditTask: (task) => _openTaskForm(task: task),
                    onDeleteTask: _deleteTask,
                    onStatusChanged: _updateTaskStatus,
                  ),
          ),
          floatingActionButton: project == null
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openTaskForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Task'),
                ),
        );
      },
    );
  }
}

class _ProjectDetailBody extends StatelessWidget {
  const _ProjectDetailBody({
    required this.project,
    required this.tasks,
    required this.onRefresh,
    required this.onAddTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onStatusChanged,
  });

  final ProjectModel project;
  final List<TaskModel> tasks;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddTask;
  final ValueChanged<TaskModel> onEditTask;
  final ValueChanged<TaskModel> onDeleteTask;
  final void Function(TaskModel task, String status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (project.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      project.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _DetailDate(
                        label: 'Start',
                        value: DateFormatter.formatDate(project.startDate),
                      ),
                      _DetailDate(
                        label: 'End',
                        value: DateFormatter.formatDate(project.endDate),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tasks',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '${tasks.length}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            SizedBox(
              height: 360,
              child: EmptyState(
                title: 'Belum ada task',
                message: 'Tambahkan task untuk project ini.',
                icon: Icons.checklist_outlined,
                action: AppButton(
                  label: 'Create Task',
                  icon: Icons.add,
                  fullWidth: false,
                  onPressed: onAddTask,
                ),
              ),
            )
          else
            ...tasks.map(
              (task) => TaskCard(
                task: task,
                onEdit: () => onEditTask(task),
                onDelete: () => onDeleteTask(task),
                onStatusChanged: (status) => onStatusChanged(task, status),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailDate extends StatelessWidget {
  const _DetailDate({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
