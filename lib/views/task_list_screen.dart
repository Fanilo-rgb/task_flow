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
    final tasks = ref.watch(tasksByProjectProvider(projectId));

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
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('Aucune tâche pour ce projet.'))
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
                        ref.read(taskViewModelProvider.notifier).changeStatus(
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
                    subtitle: Text(
                      '${task.priority.label}'
                      '${task.dueDate != null ? ' · échéance ${_fmt(task.dueDate!)}' : ''}',
                      style: TextStyle(
                        color: task.isOverdue ? Colors.red : null,
                      ),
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

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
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
