import '../../../core/constants/api_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../models/task_model.dart';

class TaskService {
  TaskService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<TaskModel>> getTasks() async {
    final response = await _apiClient.get(ApiConstants.tasks);
    return _extractList(
      response,
    ).whereType<Map<String, dynamic>>().map(TaskModel.fromJson).toList();
  }

  Future<TaskModel> getTaskById(String id) async {
    final response = await _apiClient.get(ApiConstants.taskById(id));
    return TaskModel.fromJson(_extractMap(response));
  }

  Future<TaskModel> createTask(TaskModel task) async {
    final response = await _apiClient.post(
      ApiConstants.tasks,
      body: task.toJson(),
    );
    final data = _extractMap(response, fallback: task.toJson());
    return TaskModel.fromJson(data);
  }

  Future<TaskModel> updateTask(String id, TaskModel task) async {
    final response = await _apiClient.put(
      ApiConstants.taskById(id),
      body: task.toJson(),
    );
    final data = _extractMap(response, fallback: task.toJson()..['id'] = id);
    return TaskModel.fromJson(data);
  }

  Future<void> deleteTask(String id) async {
    await _apiClient.delete(ApiConstants.taskById(id));
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) return response;
    if (response is Map<String, dynamic>) {
      final data = response['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        final items = data['items'] ?? data['tasks'];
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
    throw AppException('Data task tidak valid.');
  }
}
