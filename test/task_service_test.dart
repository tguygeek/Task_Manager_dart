import 'dart:io';

import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/priority.dart';
import 'package:task_manager_cli/repository/json_task_repository.dart';
import 'package:task_manager_cli/services/task_service.dart';
import 'package:test/test.dart';

void main() {
  late String filePath;
  late JsonTaskRepository repository;
  late TaskService service;

  setUp(() {
    // Un fichier temporaire distinct par test pour ne jamais partager d'état.
    filePath = 'test_tasks_${DateTime.now().microsecondsSinceEpoch}.json';
    repository = JsonTaskRepository(filePath: filePath);
    service = TaskService(repository);
  });

  tearDown(() async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('addTask persiste une tâche et on la retrouve dans la liste', () async {
    await service.addTask(title: 'Lire un livre', priority: Priority.low);

    final tasks = await service.listTasks();

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Lire un livre');
    expect(await File(filePath).exists(), isTrue);
  });

  test('addTask avec un titre vide lève InvalidTaskException', () {
    expect(
      () => service.addTask(title: '', priority: Priority.medium),
      throwsA(isA<InvalidTaskException>()),
    );
  });

  test('completeTask marque la tâche comme terminée et persiste le changement', () async {
    final task = await service.addTask(title: 'Nettoyer', priority: Priority.medium);

    final completed = await service.completeTask(task.id);
    expect(completed.completed, isTrue);

    // On relit via un nouveau dépôt pointant sur le même fichier pour
    // s'assurer que la modification a bien été persistée sur disque.
    final freshRepository = JsonTaskRepository(filePath: filePath);
    final reloaded = await freshRepository.getById(task.id);
    expect(reloaded.completed, isTrue);
  });

  test('completeTask sur un id inconnu lève TaskNotFoundException', () {
    expect(
      () => service.completeTask('id-inexistant'),
      throwsA(isA<TaskNotFoundException>()),
    );
  });

  test('deleteTask retire la tâche du dépôt', () async {
    final task = await service.addTask(title: 'À supprimer', priority: Priority.low);

    await service.deleteTask(task.id);

    final tasks = await service.listTasks();
    expect(tasks.any((t) => t.id == task.id), isFalse);
  });

  test('listTasks trie par priorité décroissante par défaut (high en premier)', () async {
    await service.addTask(title: 'Basse', priority: Priority.low);
    await service.addTask(
      title: 'Haute',
      priority: Priority.high,
      dueDate: DateTime.now().add(const Duration(days: 2)),
    );

    final tasks = await service.listTasks();

    expect(tasks.first.priority, Priority.high);
  });

  test('listTasks trie par date quand sortBy = "date"', () async {
    final loin = DateTime.now().add(const Duration(days: 10));
    final proche = DateTime.now().add(const Duration(days: 1));

    await service.addTask(title: 'Loin', priority: Priority.low, dueDate: loin);
    await service.addTask(title: 'Proche', priority: Priority.low, dueDate: proche);

    final tasks = await service.listTasks(sortBy: 'date');

    expect(tasks.first.title, 'Proche');
  });
}
