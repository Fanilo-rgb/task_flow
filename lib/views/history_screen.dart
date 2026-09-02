import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/project_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(tasksCompletedSortedProvider);
    final projects = ref.watch(projectViewModelProvider);

    String projectTitleFor(String projectId) {
      final match = projects.where((p) => p.id == projectId);
      return match.isEmpty ? 'Projet supprimé' : match.first.title;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: completed.isEmpty
          ? const Center(child: Text('Aucune tâche terminée pour le moment.'))
          : ListView.separated(
              itemCount: completed.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final task = completed[index];
                final finished = task.finishedAt;
                return ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(
                    task.title,
                    style: const TextStyle(
                        decoration: TextDecoration.lineThrough),
                  ),
                  subtitle: Text(
                    '${projectTitleFor(task.projectId)}'
                    '${finished != null ? ' · terminée le ${_fmt(finished)}' : ''}',
                  ),
                );
              },
            ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} à ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
