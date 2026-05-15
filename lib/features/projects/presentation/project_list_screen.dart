import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/provider/auth_provider.dart';
import '../models/project_model.dart';
import '../provider/project_provider.dart';
import '../widgets/project_card.dart';
import 'project_detail_screen.dart';
import 'project_form_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  static const routeName = '/projects';

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProjects();
    });
  }

  Future<void> _loadProjects({bool showError = false}) async {
    final projectProvider = context.read<ProjectProvider>();
    final success = await projectProvider.fetchProjects();

    if (!mounted) return;
    if (projectProvider.isUnauthorized) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      return;
    }

    if (!success && showError) {
      _showSnackBar(projectProvider.errorMessage ?? 'Gagal memuat project.');
    }
  }

  Future<void> _openProjectForm([ProjectModel? project]) async {
    final result = await Navigator.of(
      context,
    ).pushNamed(ProjectFormScreen.routeName, arguments: project);

    if (!mounted) return;
    if (result == true) {
      await _loadProjects();
    }
  }

  Future<void> _deleteProject(ProjectModel project) async {
    final confirmed = await _confirm(
      title: 'Delete project?',
      message: 'Project "${project.name}" akan dihapus.',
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

    _showSnackBar(
      success
          ? 'Project berhasil dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus project.',
    );
  }

  Future<void> _logout() async {
    final confirmed = await _confirm(
      title: 'Logout?',
      message: 'Sesi di perangkat ini akan diakhiri.',
    );
    if (!mounted || !confirmed) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final email = authProvider.email ?? '-';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('TaskFlow'),
                Text(
                  'Login sebagai $email',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<ProjectProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading && provider.projects.isEmpty) {
              return const LoadingView(message: 'Memuat project...');
            }

            if (provider.errorMessage != null && provider.projects.isEmpty) {
              return ErrorView(
                message: provider.errorMessage!,
                onRetry: () => _loadProjects(showError: true),
              );
            }

            return RefreshIndicator(
              onRefresh: () => _loadProjects(showError: true),
              child: provider.projects.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.72,
                          child: EmptyState(
                            title: 'Belum ada project',
                            message: 'Buat project pertama untuk mulai.',
                            icon: Icons.folder_open_outlined,
                            action: AppButton(
                              label: 'Create Project',
                              icon: Icons.add,
                              fullWidth: false,
                              onPressed: () => _openProjectForm(),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: provider.projects.length,
                      itemBuilder: (context, index) {
                        final project = provider.projects[index];
                        return ProjectCard(
                          project: project,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              ProjectDetailScreen.routeName,
                              arguments: project.id,
                            );
                          },
                          onEdit: () => _openProjectForm(project),
                          onDelete: () => _deleteProject(project),
                        );
                      },
                    ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProjectForm(),
        icon: const Icon(Icons.add),
        label: const Text('Project'),
      ),
    );
  }
}
