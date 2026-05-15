import '../../../core/utils/date_formatter.dart';
import '../../tasks/models/task_model.dart';

class ProjectModel {
  const ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.tasks = const [],
  });

  final String id;
  final String name;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final List<TaskModel> tasks;

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final projectId = _readString(json, ['id', 'projectId']);
    return ProjectModel(
      id: projectId,
      name: _readString(json, ['name']),
      description: _readString(json, ['description']),
      startDate: DateFormatter.tryParse(json['startDate']),
      endDate: DateFormatter.tryParse(json['endDate']),
      createdAt: DateFormatter.tryParse(json['createdAt']),
      tasks: _parseTasks(json['tasks'], projectId),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'startDate': startDate == null
          ? null
          : DateFormatter.formatApiDate(startDate!),
      'endDate': endDate == null ? null : DateFormatter.formatApiDate(endDate!),
    };
  }

  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    List<TaskModel>? tasks,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      tasks: tasks ?? this.tasks,
    );
  }

  static List<TaskModel> _parseTasks(dynamic value, String projectId) {
    if (value is! List) return const [];

    return value.whereType<Map<String, dynamic>>().map((taskJson) {
      final task = TaskModel.fromJson(taskJson);
      if (task.projectId.isEmpty && projectId.isNotEmpty) {
        return task.copyWith(projectId: projectId);
      }
      return task;
    }).toList();
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return '';
  }
}
