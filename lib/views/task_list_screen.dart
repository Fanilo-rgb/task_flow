import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/enums.dart';
import '../viewmodels/task_viewmodel.dart';
import 'task_form_screen.dart';

class TaskListScreen extends ConsumerWidget {
  final String projectId;
  final String projectTitle;
  const TaskListScreen(
      {super.key, required this.projectId, required this.projectTitle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(filteredTasksByProjectProvider(projectId));
    final statusFilter = ref.watch(taskStatusFilterProvider);
    final priorityFilter = ref.watch(taskPriorityFilterProvider);
    final hasActiveFilter = statusFilter != null || priorityFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(projectTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher une tâche...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              onChanged: (value) =>
                  ref.read(taskSearchQueryProvider.notifier).state = value,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(hasActiveFilter
                ? Icons.filter_alt
                : Icons.filter_alt_outlined),
            tooltip: 'Filtrer',
            onPressed: () => _showFilterSheet(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          if (hasActiveFilter) const _ActiveFiltersBar(),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text(hasActiveFilter
                        ? 'Aucune tâche ne correspond à ces filtres.'
                        : 'Aucune tâche pour ce projet.'),
                  )
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Dismissible(
                        key: ValueKey(task.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => ref
                            .read(taskViewModelProvider.notifier)
                            .deleteTask(task.id),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.status == TaskStatus.done,
                            onChanged: (checked) {
                              ref
                                  .read(taskViewModelProvider.notifier)
                                  .changeStatus(
                                      task.id,
                                      checked == true
                                          ? TaskStatus.done
                                          : TaskStatus.todo);
                            },
                          ),
                          title: Text(
                            task.title,
                            style: task.status == TaskStatus.done
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough)
                                : null,
                          ),
                          subtitle: Row(
                            children: [
                              _StatusChip(status: task.effectiveStatus),
                              const SizedBox(width: 6),
                              if (task.dueDate != null)
                                Text(
                                  'échéance ${_fmt(task.dueDate!)}',
                                  style: TextStyle(
                                    color:
                                        task.isOverdue ? Colors.red : null,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                          trailing: _PriorityDot(priority: task.priority),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TaskFormScreen(
                                projectId: projectId,
                                existingTask: task,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TaskFormScreen(projectId: projectId),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (_) => const _FilterSheet(),
    );
  }

  String _fmt(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year} à $hh:$mm';
  }
}

/// Bandeau récapitulatif des filtres actifs, avec un bouton pour tout
/// réinitialiser d'un coup.
class _ActiveFiltersBar extends ConsumerWidget {
  const _ActiveFiltersBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(taskStatusFilterProvider);
    final priority = ref.watch(taskPriorityFilterProvider);
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.filter_alt, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              [
                if (status != null) 'Statut : ${status.label}',
                if (priority != null) 'Priorité : ${priority.label}',
              ].join(' · '),
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(taskStatusFilterProvider.notifier).state = null;
              ref.read(taskPriorityFilterProvider.notifier).state = null;
            },
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
  }
}

/// Feuille de filtres : choix du statut et de la priorité.
/// Contient uniquement de l'UI ; l'état vit dans les providers Riverpod
/// (taskStatusFilterProvider / taskPriorityFilterProvider), pas ici.
class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusFilter = ref.watch(taskStatusFilterProvider);
    final priorityFilter = ref.watch(taskPriorityFilterProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtrer par statut',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tous'),
                  selected: statusFilter == null,
                  onSelected: (_) =>
                      ref.read(taskStatusFilterProvider.notifier).state =
                          null,
                ),
                for (final s in TaskStatus.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: statusFilter == s,
                    onSelected: (_) =>
                        ref.read(taskStatusFilterProvider.notifier).state = s,
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Filtrer par priorité',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Toutes'),
                  selected: priorityFilter == null,
                  onSelected: (_) =>
                      ref.read(taskPriorityFilterProvider.notifier).state =
                          null,
                ),
                for (final p in TaskPriority.values)
                  ChoiceChip(
                    label: Text(p.label),
                    selected: priorityFilter == p,
                    onSelected: (_) =>
                        ref.read(taskPriorityFilterProvider.notifier).state =
                            p,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TaskStatus status;
  const _StatusChip({required this.status});

  Color get _color {
    switch (status) {
      case TaskStatus.todo:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.done:
        return Colors.green;
      case TaskStatus.late:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.label,
        style: TextStyle(
            color: _color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _PriorityDot extends StatelessWidget {
  final TaskPriority priority;
  const _PriorityDot({required this.priority});

  Color get _color {
    switch (priority) {
      case TaskPriority.faible:
        return Colors.green;
      case TaskPriority.moyenne:
        return Colors.orange;
      case TaskPriority.haute:
        return Colors.deepOrange;
      case TaskPriority.urgente:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
    );
  }
}
