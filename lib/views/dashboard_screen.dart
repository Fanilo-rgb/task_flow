import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/project_viewmodel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueToday = ref.watch(tasksDueTodayProvider);
    final overdue = ref.watch(tasksOverdueProvider);
    final allTasks = ref.watch(taskViewModelProvider);
    final projects = ref.watch(projectViewModelProvider);
    final completedCount =
        allTasks.where((t) => t.status.name == 'done').length;
    final progress = allTasks.isEmpty ? 0.0 : completedCount / allTasks.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: "Aujourd'hui",
                  value: '${dueToday.length}',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'En retard',
                  value: '${overdue.length}',
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Progression globale',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress, minHeight: 10),
          const SizedBox(height: 4),
          Text('${(progress * 100).toStringAsFixed(0)}% des tâches terminées'
              ' ($completedCount/${allTasks.length})'),
          const SizedBox(height: 24),
          Text('Projets (${projects.length})',
              style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(label),
          ],
        ),
      ),
    );
  }
}
