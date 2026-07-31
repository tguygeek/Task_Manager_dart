import '../exceptions/task_exceptions.dart';
import 'priority.dart';
import 'simple_task.dart';
import 'urgent_task.dart';

/// Représentation abstraite d'une tâche.
///
/// `Task` implémente l'interface [Comparable] pour permettre le tri par
/// priorité (`list.sort()`), et sert de classe de base à [SimpleTask]
/// et [UrgentTask] (héritage).
abstract class Task implements Comparable<Task> {
  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    this.completed = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now() {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('le titre ne peut pas être vide');
    }
  }

  /// Reconstruit une tâche (concrète) à partir de sa représentation JSON.
  ///
  /// Le champ `type` décide de la sous-classe instanciée : c'est ce mécanisme
  /// qui permet de retrouver dynamiquement [SimpleTask] ou [UrgentTask]
  /// lors de la désérialisation depuis le fichier de persistance.
  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'simple';
    switch (type) {
      case 'urgent':
        return UrgentTask.fromJson(json);
      case 'simple':
        return SimpleTask.fromJson(json);
      default:
        throw InvalidTaskException('type de tâche inconnu dans le JSON : "$type"');
    }
  }

  final String id;
  String title;
  Priority priority;
  DateTime? dueDate;
  bool completed;
  final DateTime createdAt;

  /// Discriminant utilisé pour la (dé)sérialisation JSON.
  /// Chaque sous-classe concrète doit fournir sa propre valeur.
  String get type;

  /// Marque la tâche comme terminée.
  void markCompleted() => completed = true;

  /// Vrai si la tâche a une échéance dépassée et n'est pas terminée.
  bool get isOverdue =>
      !completed && dueDate != null && dueDate!.isBefore(DateTime.now());

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'completed': completed,
        'createdAt': createdAt.toIso8601String(),
      };

  /// Tri par priorité croissante (low < medium < high), utilisé par défaut
  /// via `list.sort()`. Les appelants qui veulent la priorité haute en
  /// premier trient avec l'ordre inversé : `list.sort((a, b) => b.compareTo(a))`.
  @override
  int compareTo(Task other) => priority.index.compareTo(other.priority.index);

  @override
  String toString() {
    final status = completed ? '[x]' : '[ ]';
    final due = dueDate != null ? ' (échéance : ${_formatDate(dueDate!)})' : '';
    return '$status $title — priorité : ${priority.name}$due';
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
