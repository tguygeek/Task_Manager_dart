/// Interface générique définissant les opérations CRUD d'un dépôt
/// d'entités identifiables par un id `String`.
///
/// L'usage des génériques (`Repository<T>`) permet de réutiliser ce contrat
/// pour n'importe quel type d'entité, pas seulement [Task].
abstract class Repository<T> {
  Future<void> add(T item);

  Future<List<T>> getAll();

  Future<T> getById(String id);

  Future<void> update(T item);

  Future<void> delete(String id);
}
