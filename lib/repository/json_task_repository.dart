import 'dart:convert';
import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// Implémentation de [Repository]<[Task]> qui persiste les tâches dans un
/// fichier JSON local.
///
/// Les données sont gardées en mémoire (`_cache`) après le premier chargement
/// pour éviter de relire le fichier à chaque opération ; chaque mutation
/// réécrit intégralement le fichier (stratégie simple, suffisante pour une
/// application CLI mono-utilisateur).
class JsonTaskRepository implements Repository<Task> {
  JsonTaskRepository({String filePath = 'tasks.json'}) : _file = File(filePath);

  final File _file;
  List<Task>? _cache;

  Future<List<Task>> _load() async {
    if (_cache != null) return _cache!;
    try {
      if (!await _file.exists()) {
        _cache = <Task>[];
        return _cache!;
      }
      final content = await _file.readAsString();
      if (content.trim().isEmpty) {
        _cache = <Task>[];
        return _cache!;
      }
      final decoded = jsonDecode(content) as List<dynamic>;
      _cache = decoded
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
      return _cache!;
    } on FormatException catch (e) {
      throw PersistenceException('fichier JSON corrompu (${e.message})');
    } on IOException catch (e) {
      throw PersistenceException('lecture du fichier impossible ($e)');
    }
  }

  Future<void> _save(List<Task> tasks) async {
    try {
      final jsonList = tasks.map((t) => t.toJson()).toList();
      const encoder = JsonEncoder.withIndent('  ');
      await _file.writeAsString(encoder.convert(jsonList));
    } on IOException catch (e) {
      throw PersistenceException('écriture du fichier impossible ($e)');
    }
  }

  @override
  Future<void> add(Task item) async {
    final tasks = await _load();
    tasks.add(item);
    await _save(tasks);
  }

  @override
  Future<List<Task>> getAll() async => List<Task>.unmodifiable(await _load());

  @override
  Future<Task> getById(String id) async {
    final tasks = await _load();
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    throw TaskNotFoundException(id);
  }

  @override
  Future<void> update(Task item) async {
    final tasks = await _load();
    final index = tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    tasks[index] = item;
    await _save(tasks);
  }

  @override
  Future<void> delete(String id) async {
    final tasks = await _load();
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    tasks.removeAt(index);
    await _save(tasks);
  }
}
