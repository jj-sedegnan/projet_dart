import '../exceptions/task_exceptions.dart';

/// Niveau de priorité d'une tâche.
enum Priority { low, medium, high }

/// Ajoute un libellé texte lisible à [Priority].
extension PriorityLabel on Priority {
  String get label => toString().split('.').last;
}

/// Convertit une chaîne ("low", "medium", "high") en [Priority].
///
/// Lève une [InvalidTaskDataException] si la valeur ne correspond à
/// aucune priorité connue.
Priority priorityFromString(String value) {
  switch (value.trim().toLowerCase()) {
    case 'low':
      return Priority.low;
    case 'medium':
      return Priority.medium;
    case 'high':
      return Priority.high;
    default:
      throw InvalidTaskDataException(
        'Priorité invalide: "$value". Valeurs acceptées: low, medium, high.',
      );
  }
}
