import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/project_service.dart';
import '../models/project_model.dart';

class ProjectProvider extends ChangeNotifier {
  ProjectProvider({required ProjectService projectService})
    : _projectService = projectService;

  final ProjectService _projectService;

  List<ProjectModel> projects = [];
  ProjectModel? selectedProject;
  bool isLoading = false;
  String? errorMessage;
  bool isUnauthorized = false;

  Future<bool> fetchProjects() async {
    return _run(() async {
      projects = await _projectService.getProjects();
    });
  }

  Future<bool> fetchProjectById(String id) async {
    return _run(() async {
      selectedProject = await _projectService.getProjectById(id);
    });
  }

  Future<bool> createProject(ProjectModel project) async {
    return _run(() async {
      final createdProject = await _projectService.createProject(project);
      projects = [createdProject, ...projects];
    });
  }

  Future<bool> updateProject(String id, ProjectModel project) async {
    return _run(() async {
      final updatedProject = await _projectService.updateProject(id, project);
      projects = projects
          .map((item) => item.id == id ? updatedProject : item)
          .toList();
      if (selectedProject?.id == id) selectedProject = updatedProject;
    });
  }

  Future<bool> deleteProject(String id) async {
    return _run(() async {
      await _projectService.deleteProject(id);
      projects = projects.where((project) => project.id != id).toList();
      if (selectedProject?.id == id) selectedProject = null;
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    isUnauthorized = false;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (error) {
      errorMessage = _messageFrom(error);
      isUnauthorized = error is UnauthorizedException;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _messageFrom(Object error) {
    if (error is AppException) return error.message;
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
