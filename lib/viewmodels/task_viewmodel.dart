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
    _syncNotification(task);
  }

  void updateTask(Task updated) {
    ref.read(taskRepositoryProvider).save(updated);
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
    _syncNotification(updated);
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
    ref.read(notificationServiceProvider).cancelForTask(taskId);
  }

  /// Programme/annule la notification d'échéance dans le ViewModel (et pas
  /// dans la View) pour respecter MVVM : la View ne doit rien savoir des
  /// notifications, elle appelle juste addTask/updateTask normalement.
  void _syncNotification(Task task) {
    final notifier = ref.read(notificationServiceProvider);
    if (task.dueDate == null || task.status == TaskStatus.done) {
      notifier.cancelForTask(task.id);
      return;
    }
    // On annule puis reprogramme : évite les doublons si l'échéance a changé.
    notifier.cancelForTask(task.id);
    notifier.scheduleForTask(
      taskId: task.id,
      taskTitle: task.title,
      dueDate: task.dueDate!,
    );
  }
}

final taskViewModelProvider =
    NotifierProvider<TaskViewModel, List<Task>>(TaskViewModel.new);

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

final taskStatusFilterProvider = StateProvider<TaskStatus?>((ref) => null);
final taskPriorityFilterProvider = StateProvider<TaskPriority?>((ref) => null);

final filteredTasksByProjectProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final tasks = ref.watch(tasksByProjectProvider(projectId));
  final query = ref.watch(taskSearchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(taskStatusFilterProvider);
  final priorityFilter = ref.watch(taskPriorityFilterProvider);

  return tasks.where((t) {
    final matchesQuery = query.isEmpty ||
        t.title.toLowerCase().contains(query) ||
        t.description.toLowerCase().contains(query);
    final matchesStatus =
        statusFilter == null || t.effectiveStatus == statusFilter;
    final matchesPriority =
        priorityFilter == null || t.priority == priorityFilter;
    return matchesQuery && matchesStatus && matchesPriority;
  }).toList();
});

final tasksByDayProvider = Provider<Map<DateTime, List<Task>>>((ref) {
  final tasks = ref.watch(taskViewModelProvider);
  final Map<DateTime, List<Task>> byDay = {};
  for (final t in tasks) {
    if (t.dueDate == null) continue;
    final key = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
    byDay.putIfAbsent(key, () => []).add(t);
  }
  return byDay;
});

final tasksCompletedSortedProvider = Provider<List<Task>>((ref) {
  final completed = List<Task>.from(ref.watch(tasksCompletedProvider));
  completed.sort((a, b) {
    final aDate = a.finishedAt ?? a.createdAt;
    final bDate = b.finishedAt ?? b.createdAt;
    return bDate.compareTo(aDate);
  });
  return completed;
});
