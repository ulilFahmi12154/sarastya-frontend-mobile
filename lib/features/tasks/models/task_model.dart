import '../../../core/utils/date_formatter.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.content,
    required this.status,
    required this.priority,
    this.dueDate,
  });

  final String id;
  final String projectId;
  final String title;
  final String content;
  final String status;
  final int priority;
  final DateTime? dueDate;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: _readString(json, ['id', 'taskId']),
      projectId: _readString(json, ['projectId', 'projectID']),
      title: _readString(json, ['title']),
      content: _readString(json, ['content', 'description']),
      status: _readStatus(json['status']),
      priority: _readInt(json, ['priority']),
      dueDate: DateFormatter.tryParse(json['dueDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'projectId': projectId,
      'title': title,
      'content': content,
      'status': _statusToApiValue(status),
      'priority': priority,
      'dueDate': dueDate == null ? null : DateFormatter.formatApiDate(dueDate!),
    };
  }

  TaskModel copyWith({
    String? id,
    String? projectId,
    String? title,
    String? content,
    String? status,
    int? priority,
    DateTime? dueDate,
  }) {
    return TaskModel(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      content: content ?? this.content,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }

  static int _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static String _readStatus(dynamic value) {
    if (value is int) return _statusFromApiValue(value);
    if (value is num) return _statusFromApiValue(value.toInt());

    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return 'Todo';

    final numericStatus = int.tryParse(text);
    if (numericStatus != null) return _statusFromApiValue(numericStatus);

    switch (text.toLowerCase()) {
      case 'doing':
        return 'Doing';
      case 'done':
        return 'Done';
      case 'todo':
      default:
        return 'Todo';
    }
  }

  static int _statusToApiValue(String status) {
    switch (status) {
      case 'Doing':
        return 1;
      case 'Done':
        return 2;
      case 'Todo':
      default:
        return 0;
    }
  }

  static String _statusFromApiValue(int status) {
    switch (status) {
      case 1:
        return 'Doing';
      case 2:
        return 'Done';
      case 0:
      default:
        return 'Todo';
    }
  }
}
