/// Interface générique décrivant les opérations CRUD de base pour
/// un dépôt d'éléments de type [T].
abstract class Repository<T> {
  void add(T item);
  List<T> getAll();
  T? findById(String id);
  void update(T item);
  void deleteById(String id);
}
