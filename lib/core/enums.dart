import 'package:flutter/material.dart';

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

  // Couleur associée au statut
  Color get color {
    switch (this) {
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

  // Couleur de propriété
  Color get color {
    switch (this) {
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

  String get storageValue => name;

  static TaskPriority fromStorage(String value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.moyenne,
    );
  }
}
