import 'package:hive/hive.dart';
import 'package:task_flow/models/project_model.dart';

class ProjectRepository {
  final Box<Project> box;
  ProjectRepository(this.box);

  List<Project> getAll() =>
      box.values.where((p) => !p.isArchived).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Project? getById(String id) =>
      box.values.where((p) => p.id == id).firstOrNull;

  Future<void> save(Project project) => box.put(project.id, project);

  Future<void> delete(String id) => box.delete(id);
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
