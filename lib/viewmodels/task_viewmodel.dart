import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/enums.dart';
import '../models/task_model.dart';
import 'repository_providers.dart';

const _uuid = Uuid();

class TaskViewModel extends Notifier<List<Task>> {
  @override
  List<Task> build() {
    return ref.read(taskRepositoryProvider).getAll();
  }

  void addTask({
    required String projectId,
    required String title,
    String description = '',
    TaskPriority priority = TaskPriority.moyenne,
    DateTime? dueDate,
  }) {
    final task = Task(
      id: _uuid.v4(),
      projectId: projectId,
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
    );
    ref.read(taskRepositoryProvider).save(task);
    state = [task, ...state];
  }

  void updateTask(Task updated) {
    ref.read(taskRepositoryProvider).save(updated);
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
  }

  void changeStatus(String taskId, TaskStatus newStatus) {
    final task = state.firstWhere((t) => t.id == taskId);
    final updated = task.copyWith(
      status: newStatus,
      finishedAt: newStatus == TaskStatus.done ? DateTime.now() : null,
    );
    updateTask(updated);
  }

  void deleteTask(String taskId) {
    ref.read(taskRepositoryProvider).delete(taskId);
    state = state.where((t) => t.id != taskId).toList();
  }
}

final taskViewModelProvider =
    NotifierProvider<TaskViewModel, List<Task>>(TaskViewModel.new);

// Recherche et filtres.

final tasksByProjectProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final tasks = ref.watch(taskViewModelProvider);
  return tasks.where((t) => t.projectId == projectId).toList();
});

final tasksDueTodayProvider = Provider<List<Task>>((ref) {
  return ref.watch(taskViewModelProvider).where((t) => t.isDueToday).toList();
});

final tasksOverdueProvider = Provider<List<Task>>((ref) {
  return ref.watch(taskViewModelProvider).where((t) => t.isOverdue).toList();
});

final tasksCompletedProvider = Provider<List<Task>>((ref) {
  return ref
      .watch(taskViewModelProvider)
      .where((t) => t.status == TaskStatus.done)
      .toList();
});

final taskSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredTasksProvider = Provider<List<Task>>((ref) {
  final query = ref.watch(taskSearchQueryProvider).toLowerCase();
  final tasks = ref.watch(taskViewModelProvider);
  if (query.isEmpty) return tasks;
  return tasks
      .where((t) =>
          t.title.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query))
      .toList();
});
