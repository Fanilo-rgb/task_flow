import 'package:hive/hive.dart';
import 'package:task_flow/models/task_model.dart';
import '../core/enums.dart';

class TaskRepository {
  final Box<Task> box;
  TaskRepository(this.box);

  List<Task> getAll() => box.values.toList();

  List<Task> getByProject(String projectId) =>
      box.values.where((t) => t.projectId == projectId).toList();

  List<Task> getDueToday() => box.values.where((t) => t.isDueToday).toList();

  List<Task> getOverdue() => box.values.where((t) => t.isOverdue).toList();

  List<Task> getCompleted() =>
      box.values.where((t) => t.status == TaskStatus.done).toList();

  List<Task> search(String query) {
    final q = query.toLowerCase();
    return box.values
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q))
        .toList();
  }

  Future<void> save(Task task) => box.put(task.id, task);

  Future<void> delete(String id) => box.delete(id);
}
