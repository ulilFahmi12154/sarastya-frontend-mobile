import '../../../core/constants/api_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../models/project_model.dart';

class ProjectService {
  ProjectService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<ProjectModel>> getProjects() async {
    final response = await _apiClient.get(ApiConstants.projects);
    return _extractList(
      response,
    ).whereType<Map<String, dynamic>>().map(ProjectModel.fromJson).toList();
  }

  Future<ProjectModel> getProjectById(String id) async {
    final response = await _apiClient.get(ApiConstants.projectById(id));
    final data = _extractMap(response);
    return ProjectModel.fromJson(data);
  }

  Future<ProjectModel> createProject(ProjectModel project) async {
    final response = await _apiClient.post(
      ApiConstants.projects,
      body: project.toJson(),
    );
    final data = _extractMap(response, fallback: project.toJson());
    return ProjectModel.fromJson(data);
  }

  Future<ProjectModel> updateProject(String id, ProjectModel project) async {
    final response = await _apiClient.put(
      ApiConstants.projectById(id),
      body: project.toJson(),
    );
    final data = _extractMap(response, fallback: project.toJson()..['id'] = id);
    return ProjectModel.fromJson(data);
  }

  Future<void> deleteProject(String id) async {
    await _apiClient.delete(ApiConstants.projectById(id));
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) return response;
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        final items = data['items'] ?? data['projects'];
        if (items is List) return items;
      }
    }
    return const [];
  }

  Map<String, dynamic> _extractMap(
    dynamic response, {
    Map<String, dynamic>? fallback,
  }) {
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is Map<String, dynamic>) return data;
      if (!response.containsKey('success')) return response;
    }
    if (fallback != null) return fallback;
    throw AppException('Data project tidak valid.');
  }
}
