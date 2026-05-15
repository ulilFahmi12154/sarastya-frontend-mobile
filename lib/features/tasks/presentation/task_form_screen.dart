import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/task_model.dart';
import '../provider/task_provider.dart';

class TaskFormArgs {
  const TaskFormArgs({required this.projectId, this.task});

  final String projectId;
  final TaskModel? task;
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({required this.args, super.key});

  static const routeName = '/task-form';

  final TaskFormArgs args;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  static const _statuses = ['Todo', 'Doing', 'Done'];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _priorityController = TextEditingController();
  final _dueDateController = TextEditingController();

  late String _status;
  late DateTime _dueDate;

  bool get _isEditing => widget.args.task != null;

  @override
  void initState() {
    super.initState();

    final task = widget.args.task;
    _titleController.text = task?.title ?? '';
    _contentController.text = task?.content ?? '';
    _priorityController.text = (task?.priority ?? 1).toString();
    _status = _statuses.contains(task?.status) ? task!.status : 'Todo';
    _dueDate =
        task?.dueDate ??
        DateFormatter.dateOnlyWithMidday(
          DateTime.now().add(const Duration(days: 7)),
        );
    _syncDueDateField();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _priorityController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted || pickedDate == null) return;

    setState(() {
      _dueDate = DateFormatter.dateOnlyWithMidday(pickedDate);
      _syncDueDateField();
    });
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final priority = int.tryParse(_priorityController.text.trim()) ?? 1;
    final task = TaskModel(
      id: widget.args.task?.id ?? '',
      projectId: widget.args.projectId,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      status: _status,
      priority: priority,
      dueDate: _dueDate,
    );

    final provider = context.read<TaskProvider>();
    final success = _isEditing
        ? await provider.updateTask(widget.args.task!.id, task)
        : await provider.createTask(task);

    if (!mounted) return;
    if (provider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    if (success) {
      _showSnackBar(
        _isEditing ? 'Task berhasil diupdate.' : 'Task berhasil dibuat.',
      );
      Navigator.of(context).pop(true);
    } else {
      _showSnackBar(provider.errorMessage ?? 'Gagal menyimpan task.');
    }
  }

  void _syncDueDateField() {
    _dueDateController.text = DateFormatter.formatDate(_dueDate);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Task' : 'Create Task')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  prefixIcon: Icons.check_circle_outline,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Title wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _contentController,
                  label: 'Content',
                  prefixIcon: Icons.subject_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(Icons.track_changes_outlined),
                  ),
                  items: _statuses
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _status = value);
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _priorityController,
                  label: 'Priority',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.priority_high,
                  validator: (value) {
                    final priority = int.tryParse((value ?? '').trim());
                    if (priority == null) return 'Priority wajib angka.';
                    if (priority < 0) return 'Priority minimal 0.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _dueDateController,
                  label: 'Due date',
                  prefixIcon: Icons.event_outlined,
                  readOnly: true,
                  onTap: _pickDueDate,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 24),
                Consumer<TaskProvider>(
                  builder: (context, provider, _) {
                    return AppButton(
                      label: _isEditing ? 'Update Task' : 'Create Task',
                      icon: Icons.save_outlined,
                      isLoading: provider.isLoading,
                      onPressed: _submit,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
