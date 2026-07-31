/// Exception de base pour toutes les erreurs métier de l'application.
///
/// Toutes les exceptions personnalisées héritent de cette classe, ce qui
/// permet de les intercepter collectivement (`on AppException catch (e)`)
/// tout en gardant des types précis pour un traitement fin si besoin.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Levée lorsqu'une tâche demandée (par son id) n'existe pas dans le dépôt.
class TaskNotFoundException extends AppException {
  TaskNotFoundException(String id)
      : super('Aucune tâche trouvée avec l\'identifiant "$id".');
}

/// Levée lorsqu'une tâche est créée ou modifiée avec des données invalides
/// (titre vide, priorité inconnue, échéance incohérente, ...).
class InvalidTaskException extends AppException {
  InvalidTaskException(String detail) : super('Tâche invalide : $detail');
}

/// Levée en cas d'échec de lecture/écriture du fichier de persistance JSON.
class PersistenceException extends AppException {
  PersistenceException(String detail)
      : super('Erreur de persistance : $detail');
}
