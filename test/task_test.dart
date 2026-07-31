import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/priority.dart';
import 'package:task_manager_cli/models/simple_task.dart';
import 'package:task_manager_cli/models/task.dart';
import 'package:task_manager_cli/models/urgent_task.dart';
import 'package:test/test.dart';

void main() {
  group('SimpleTask', () {
    test('toJson puis Task.fromJson redonne une tâche équivalente', () {
      final task = SimpleTask(
        id: '1',
        title: 'Faire les courses',
        priority: Priority.medium,
        dueDate: DateTime(2026, 8, 10),
      );

      final rebuilt = Task.fromJson(task.toJson());

      expect(rebuilt, isA<SimpleTask>());
      expect(rebuilt.title, task.title);
      expect(rebuilt.priority, task.priority);
      expect(rebuilt.dueDate, task.dueDate);
    });

    test('un titre vide lève InvalidTaskException', () {
      expect(
        () => SimpleTask(id: '2', title: '   ', priority: Priority.low),
        throwsA(isA<InvalidTaskException>()),
      );
    });
  });

  group('UrgentTask', () {
    test('a toujours la priorité high, quel que soit le constructeur utilisé', () {
      final task = UrgentTask(
        id: '3',
        title: 'Livrer le projet',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(task.priority, Priority.high);
    });

    test('une échéance déjà dépassée lève InvalidTaskException', () {
      expect(
        () => UrgentTask(
          id: '4',
          title: 'Trop tard',
          dueDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
        throwsA(isA<InvalidTaskException>()),
      );
    });

    test('la sérialisation JSON conserve le type "urgent"', () {
      final task = UrgentTask(
        id: '5',
        title: 'Urgent',
        dueDate: DateTime.now().add(const Duration(hours: 5)),
      );

      final json = task.toJson();
      expect(json['type'], 'urgent');

      final rebuilt = Task.fromJson(json);
      expect(rebuilt, isA<UrgentTask>());
    });
  });

  group('Tri (Comparable)', () {
    test('compareTo trie par priorité croissante (low < high)', () {
      final low = SimpleTask(id: 'a', title: 'A', priority: Priority.low);
      final high = SimpleTask(id: 'b', title: 'B', priority: Priority.high);

      expect(low.compareTo(high), lessThan(0));
      expect(high.compareTo(low), greaterThan(0));
    });
  });
}
