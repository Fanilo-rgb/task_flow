
enum TaskStatus { todo, inProgress, done, late }

extension TaskStatusX on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'À faire';
      case TaskStatus.inProgress:
        return 'En cours';
      case TaskStatus.done:
        return 'Terminée';
      case TaskStatus.late:
        return 'En retard';
    }
  }

  String get storageValue => name;

  static TaskStatus fromStorage(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.todo,
    );
  }
}

enum TaskPriority { faible, moyenne, haute, urgente }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.faible:
        return 'Faible';
      case TaskPriority.moyenne:
        return 'Moyenne';
      case TaskPriority.haute:
        return 'Haute';
      case TaskPriority.urgente:
        return 'Urgente';
    }
  }

  String get storageValue => name;

  static TaskPriority fromStorage(String value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.moyenne,
    );
  }
}
