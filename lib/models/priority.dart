import '../exceptions/task_exceptions.dart';

/// Niveau de priorité d'une tâche.
///
/// L'ordre de déclaration (low < medium < high) est utilisé directement
/// via `Priority.index` pour le tri des tâches.
enum Priority { low, medium, high }

/// Utilitaires de conversion texte <-> [Priority].
extension PriorityX on Priority {
  /// Convertit une chaîne ("low", "medium", "high", insensible à la casse)
  /// en [Priority].
  ///
  /// Lève une [InvalidTaskException] si la valeur ne correspond à rien.
  static Priority parse(String value) {
    switch (value.toLowerCase().trim()) {
      case 'low':
        return Priority.low;
      case 'medium':
        return Priority.medium;
      case 'high':
        return Priority.high;
      default:
        throw InvalidTaskException(
          'priorité inconnue "$value" (attendu : low, medium ou high)',
        );
    }
  }
}
