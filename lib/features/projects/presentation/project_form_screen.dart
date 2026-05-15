import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/project_model.dart';
import '../provider/project_provider.dart';

class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({this.project, super.key});

  static const routeName = '/project-form';

  final ProjectModel? project;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  late DateTime _startDate;
  late DateTime _endDate;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    final now = DateFormatter.dateOnlyWithMidday(DateTime.now());
    final project = widget.project;

    _nameController.text = project?.name ?? '';
    _descriptionController.text = project?.description ?? '';
    _startDate = project?.startDate ?? now;
    _endDate = project?.endDate ?? now.add(const Duration(days: 30));
    _syncDateFields();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStartDate}) async {
    final initialDate = isStartDate ? _startDate : _endDate;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted || pickedDate == null) return;

    setState(() {
      final normalized = DateFormatter.dateOnlyWithMidday(pickedDate);
      if (isStartDate) {
        _startDate = normalized;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = normalized;
      }
      _syncDateFields();
    });
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      _showSnackBar('End date tidak boleh sebelum start date.');
      return;
    }

    final project = ProjectModel(
      id: widget.project?.id ?? '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
    );

    final provider = context.read<ProjectProvider>();
    final success = _isEditing
        ? await provider.updateProject(widget.project!.id, project)
        : await provider.createProject(project);

    if (!mounted) return;
    if (provider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    if (success) {
      _showSnackBar(
        _isEditing ? 'Project berhasil diupdate.' : 'Project berhasil dibuat.',
      );
      Navigator.of(context).pop(true);
    } else {
      _showSnackBar(provider.errorMessage ?? 'Gagal menyimpan project.');
    }
  }

  void _syncDateFields() {
    _startDateController.text = DateFormatter.formatDate(_startDate);
    _endDateController.text = DateFormatter.formatDate(_endDate);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Project' : 'Create Project'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _nameController,
                  label: 'Name',
                  prefixIcon: Icons.folder_outlined,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Name wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  prefixIcon: Icons.notes_outlined,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _startDateController,
                  label: 'Start date',
                  prefixIcon: Icons.event_available_outlined,
                  readOnly: true,
                  onTap: () => _pickDate(isStartDate: true),
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _endDateController,
                  label: 'End date',
                  prefixIcon: Icons.event_busy_outlined,
                  readOnly: true,
                  onTap: () => _pickDate(isStartDate: false),
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                const SizedBox(height: 24),
                Consumer<ProjectProvider>(
                  builder: (context, provider, _) {
                    return AppButton(
                      label: _isEditing ? 'Update Project' : 'Create Project',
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
