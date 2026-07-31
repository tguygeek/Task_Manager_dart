import 'priority.dart';
import 'task.dart';

/// Tâche « classique » : basse ou moyenne priorité (la haute priorité est
/// automatiquement représentée par [UrgentTask], voir [TaskService]).
class SimpleTask extends Task {
  SimpleTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.completed,
    super.createdAt,
  });

  factory SimpleTask.fromJson(Map<String, dynamic> json) => SimpleTask(
        id: json['id'] as String,
        title: json['title'] as String,
        priority: PriorityX.parse(json['priority'] as String),
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'] as String)
            : null,
        completed: json['completed'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );

  @override
  String get type => 'simple';
}
