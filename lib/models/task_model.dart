import 'package:hive/hive.dart';
import '../core/enums.dart';

class Task extends HiveObject {
  String id;
  String projectId;
  String title;
  String description;
  TaskPriority priority;
  DateTime? dueDate;
  TaskStatus status;
  DateTime createdAt;
  DateTime? finishedAt;

  Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.moyenne,
    this.dueDate,
    this.status = TaskStatus.todo,
    DateTime? createdAt,
    this.finishedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isOverdue =>
      status != TaskStatus.done &&
      dueDate != null &&
      dueDate!.isBefore(DateTime.now());

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  TaskStatus get effectiveStatus =>
      isOverdue ? TaskStatus.late : status;

  Task copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? finishedAt,
  }) {
    return Task(
      id: id,
      projectId: projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 1;

  @override
  Task read(BinaryReader reader) {
    final map = reader.readMap();
    return Task(
      id: map['id'] as String,
      projectId: map['projectId'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      priority: TaskPriorityX.fromStorage(map['priority'] as String),
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'] as String)
          : null,
      status: TaskStatusX.fromStorage(map['status'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      finishedAt: map['finishedAt'] != null
          ? DateTime.parse(map['finishedAt'] as String)
          : null,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer.writeMap({
      'id': obj.id,
      'projectId': obj.projectId,
      'title': obj.title,
      'description': obj.description,
      'priority': obj.priority.storageValue,
      'dueDate': obj.dueDate?.toIso8601String(),
      'status': obj.status.storageValue,
      'createdAt': obj.createdAt.toIso8601String(),
      'finishedAt': obj.finishedAt?.toIso8601String(),
    });
  }
}
