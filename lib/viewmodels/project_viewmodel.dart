import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';
import 'repository_providers.dart';

const _uuid = Uuid();

class ProjectViewModel extends Notifier<List<Project>> {
  @override
  List<Project> build() {
    return ref.read(projectRepositoryProvider).getAll();
  }

  void addProject(String title) {
    final project = Project(id: _uuid.v4(), title: title);
    ref.read(projectRepositoryProvider).save(project);
    state = [project, ...state];
  }

  void renameProject(String id, String newTitle) {
    final repo = ref.read(projectRepositoryProvider);
    final project = repo.getById(id);
    if (project == null) return;
    final updated = project.copyWith(title: newTitle);
    repo.save(updated);
    state = [
      for (final p in state)
        if (p.id == id) updated else p,
    ];
  }

  void archiveProject(String id) {
    final repo = ref.read(projectRepositoryProvider);
    final project = repo.getById(id);
    if (project == null) return;
    repo.save(project.copyWith(isArchived: true));
    state = state.where((p) => p.id != id).toList();
  }
}

final projectViewModelProvider =
    NotifierProvider<ProjectViewModel, List<Project>>(ProjectViewModel.new);
