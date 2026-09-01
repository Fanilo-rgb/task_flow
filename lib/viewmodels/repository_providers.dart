import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/hive_service.dart';
import '../data/project_repository.dart';
import '../data/task_repository.dart';

// Ces providers exposent les repositories

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository(HiveService.projectsBox);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(HiveService.tasksBox);
});
