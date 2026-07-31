import '../exceptions/task_exceptions.dart';
import 'priority.dart';
import 'task.dart';

/// Tâche urgente : toujours de priorité [Priority.high], avec une échéance
/// obligatoire. Ajoute une logique métier propre (niveau de criticité,
/// affichage avec avertissement) qui illustre le polymorphisme sur [Task].
class UrgentTask extends Task {
  UrgentTask({
    required String id,
    required String title,
    required DateTime dueDate,
    bool completed = false,
    DateTime? createdAt,
  }) : super(
          id: id,
          title: title,
          priority: Priority.high,
          dueDate: dueDate,
          completed: completed,
          createdAt: createdAt,
        ) {
    if (dueDate.isBefore(DateTime.now()) && !completed) {
      throw InvalidTaskException(
        'une tâche urgente ne peut pas avoir une échéance déjà dépassée',
      );
    }
  }

  factory UrgentTask.fromJson(Map<String, dynamic> json) => UrgentTask(
        id: json['id'] as String,
        title: json['title'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        completed: json['completed'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );

  @override
  String get type => 'urgent';

  /// Une tâche urgente est « critique » si son échéance est à moins de
  /// 3 heures et qu'elle n'est pas encore terminée.
  bool get isCritical =>
      !completed &&
      dueDate != null &&
      dueDate!.difference(DateTime.now()).inHours < 3;

  @override
  String toString() {
    final base = super.toString();
    if (completed) return base;
    return isCritical ? '$base 🚨 CRITIQUE' : '$base ⚠ URGENT';
  }
}
