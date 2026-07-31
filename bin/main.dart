import 'dart:io';

import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/priority.dart';
import 'package:task_manager_cli/repository/json_task_repository.dart';
import 'package:task_manager_cli/services/task_service.dart';

Future<void> main(List<String> args) async {
  final repository = JsonTaskRepository(filePath: 'tasks.json');
  final service = TaskService(repository);

  print('=== Gestionnaire de tâches (Dart CLI) ===');

  var running = true;
  while (running) {
    _printMenu();
    final choice = stdin.readLineSync()?.trim();
    try {
      switch (choice) {
        case '1':
          await _handleAdd(service);
          break;
        case '2':
          await _handleList(service);
          break;
        case '3':
          await _handleComplete(service);
          break;
        case '4':
          await _handleDelete(service);
          break;
        case '5':
        case 'q':
        case 'quit':
          running = false;
          print('Au revoir !');
          break;
        default:
          print('Choix invalide.\n');
      }
    } on AppException catch (e) {
      // Toutes les erreurs métier (InvalidTaskException, TaskNotFoundException,
      // PersistenceException) sont interceptées ici et affichées proprement,
      // sans jamais faire planter l'application.
      print('Erreur : $e\n');
    }
  }
}

void _printMenu() {
  print('''
1. Ajouter une tâche
2. Lister les tâches
3. Marquer une tâche comme terminée
4. Supprimer une tâche
5. Quitter''');
  stdout.write('Votre choix > ');
}

Future<void> _handleAdd(TaskService service) async {
  stdout.write('Titre : ');
  final title = stdin.readLineSync() ?? '';

  stdout.write('Priorité (low/medium/high) : ');
  final priorityInput = stdin.readLineSync() ?? 'low';
  final priority = PriorityX.parse(priorityInput);

  stdout.write('Date limite (AAAA-MM-JJ, vide = aucune) : ');
  final dueInput = stdin.readLineSync()?.trim();
  DateTime? dueDate;
  if (dueInput != null && dueInput.isNotEmpty) {
    dueDate = DateTime.tryParse(dueInput);
    if (dueDate == null) {
      print('Format de date invalide, la date sera ignorée.');
    }
  }

  final task = await service.addTask(
    title: title,
    priority: priority,
    dueDate: dueDate,
  );
  print('Tâche ajoutée avec l\'id ${task.id}\n');
}

Future<void> _handleList(TaskService service) async {
  stdout.write('Trier par (priority/date) [priority] : ');
  final input = stdin.readLineSync()?.trim();
  final sortBy = (input == null || input.isEmpty) ? 'priority' : input;

  final tasks = await service.listTasks(sortBy: sortBy);
  if (tasks.isEmpty) {
    print('Aucune tâche pour le moment.\n');
    return;
  }
  for (final task in tasks) {
    print('[${task.id}] $task');
  }
  print('');
}

Future<void> _handleComplete(TaskService service) async {
  stdout.write('Id de la tâche à marquer comme terminée : ');
  final id = stdin.readLineSync()?.trim() ?? '';
  final task = await service.completeTask(id);
  print('Tâche "${task.title}" marquée comme terminée.\n');
}

Future<void> _handleDelete(TaskService service) async {
  stdout.write('Id de la tâche à supprimer : ');
  final id = stdin.readLineSync()?.trim() ?? '';
  await service.deleteTask(id);
  print('Tâche supprimée.\n');
}
