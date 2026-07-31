/// Génère des identifiants uniques et lisibles pour les tâches, sans
/// dépendance externe (pas de package `uuid`).
class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  static String next() {
    _counter += 1;
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    return '$timestamp-$_counter';
  }
}
