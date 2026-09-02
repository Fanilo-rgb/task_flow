import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/enums.dart';
import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String projectId;
  final Task? existingTask;
  const TaskFormScreen({super.key, required this.projectId, this.existingTask});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  TaskPriority _priority = TaskPriority.moyenne;
  TaskStatus _status = TaskStatus.todo;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? TaskPriority.moyenne;
    _status = t?.status ?? TaskStatus.todo;
    _dueDate = t?.dueDate;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Modifier la tâche' : 'Nouvelle tâche')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TaskPriority>(
            initialValue: _priority,
            decoration: const InputDecoration(labelText: 'Priorité'),
            items: TaskPriority.values
                .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                .toList(),
            onChanged: (v) => setState(() => _priority = v!),
          ),
          const SizedBox(height: 12),
          if (isEditing)
            DropdownButtonFormField<TaskStatus>(
              // "En retard" n'apparaît pas ici : c'est calculé automatiquement
              // (Task.effectiveStatus) à partir de la date d'échéance, jamais
              // choisi manuellement par l'utilisateur.
              initialValue:
                  _status == TaskStatus.late ? TaskStatus.todo : _status,
              decoration: const InputDecoration(labelText: 'Statut'),
              items: TaskStatus.values
                  .where((s) => s != TaskStatus.late)
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_dueDate == null
                ? "Pas d'échéance"
                : "Échéance : ${_fmtDueDate(_dueDate!)}"),
            subtitle: _dueDate != null
                ? const Text('Appuie pour changer la date/l\'heure')
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_dueDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: "Retirer l'échéance",
                    onPressed: () => setState(() => _dueDate = null),
                  ),
                const Icon(Icons.calendar_today),
              ],
            ),
            onTap: () async {
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: _dueDate ?? DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
              );
              if (pickedDate == null || !mounted) return;

              // On demande aussi l'heure : une échéance à "00:00" déclencherait
              // une notification quasi tout de suite considérée "passée" si
              // choisie pour aujourd'hui. L'heure rend l'échéance (et donc le
              // rappel) réellement exploitable.
              final pickedTime = await showTimePicker(
                context: context,
                initialTime: _dueDate != null
                    ? TimeOfDay.fromDateTime(_dueDate!)
                    : const TimeOfDay(hour: 9, minute: 0),
              );

              setState(() {
                _dueDate = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  pickedTime?.hour ?? 9,
                  pickedTime?.minute ?? 0,
                );
              });
            },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submit,
            child: Text(isEditing ? 'Enregistrer' : 'Créer la tâche'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty) return;
    final vm = ref.read(taskViewModelProvider.notifier);

    if (widget.existingTask == null) {
      vm.addTask(
        projectId: widget.projectId,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
      );
    } else {
      final updated = widget.existingTask!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        priority: _priority,
        status: _status,
        dueDate: _dueDate,
      );
      vm.updateTask(updated);
    }
    Navigator.pop(context);
  }

  String _fmtDueDate(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day}/${d.month}/${d.year} à $hh:$mm';
  }
}
