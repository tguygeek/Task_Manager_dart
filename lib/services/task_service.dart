import '../exceptions/task_exceptions.dart';
import '../models/priority.dart';
import '../models/simple_task.dart';
import '../models/task.dart';
import '../models/urgent_task.dart';
import '../repository/repository.dart';
import '../util/id_generator.dart';

/// Couche métier : valide les entrées, orchestre les règles de gestion
/// (ex. la priorité "high" crée automatiquement une [UrgentTask]) et
/// délègue la persistance au [Repository]<[Task]> injecté.
class TaskService {
  TaskService(this._repository);

  final Repository<Task> _repository;

  /// Ajoute une nouvelle tâche.
  ///
  /// Lève [InvalidTaskException] si le titre est vide ou si l'échéance
  /// d'une tâche urgente est déjà dépassée.
  Future<Task> addTask({
    required String title,
    required Priority priority,
    DateTime? dueDate,
  }) async {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('le titre ne peut pas être vide');
    }

    final id = IdGenerator.next();
    final Task task;
    if (priority == Priority.high) {
      task = UrgentTask(
        id: id,
        title: title.trim(),
        dueDate: dueDate ?? DateTime.now().add(const Duration(hours: 24)),
      );
    } else {
      task = SimpleTask(
        id: id,
        title: title.trim(),
        priority: priority,
        dueDate: dueDate,
      );
    }

    await _repository.add(task);
    return task;
  }

  /// Retourne toutes les tâches triées.
  ///
  /// `sortBy` accepte `'priority'` (par défaut, priorité haute en premier)
  /// ou `'date'` (échéance la plus proche en premier, tâches sans échéance
  /// en dernier).
  Future<List<Task>> listTasks({String sortBy = 'priority'}) async {
    final tasks = (await _repository.getAll()).toList();

    if (sortBy == 'date') {
      tasks.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
    } else {
      tasks.sort((a, b) => b.compareTo(a));
    }

    return tasks;
  }

  /// Marque une tâche comme terminée.
  ///
  /// Lève [TaskNotFoundException] si l'id n'existe pas.
  Future<Task> completeTask(String id) async {
    final task = await _repository.getById(id);
    task.markCompleted();
    await _repository.update(task);
    return task;
  }

  /// Supprime une tâche.
  ///
  /// Lève [TaskNotFoundException] si l'id n'existe pas.
  Future<void> deleteTask(String id) async {
    await _repository.delete(id);
  }
}
