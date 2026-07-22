/// Exception levée lorsqu'aucune tâche ne correspond à l'identifiant fourni.
class TaskNotFoundException implements Exception {
  final String taskId;

  TaskNotFoundException(this.taskId);

  @override
  String toString() =>
      'TaskNotFoundException: aucune tâche trouvée avec l\'identifiant "$taskId".';
}

/// Exception levée lorsqu'on tente d'ajouter une tâche avec un identifiant
/// déjà utilisé par une autre tâche.
class DuplicateTaskException implements Exception {
  final String taskId;

  DuplicateTaskException(this.taskId);

  @override
  String toString() =>
      'DuplicateTaskException: une tâche avec l\'identifiant "$taskId" existe déjà.';
}

/// Exception levée lorsque des données de tâche fournies par
/// l'utilisateur (priorité, date, titre, etc.) sont invalides.
class InvalidTaskDataException implements Exception {
  final String message;

  InvalidTaskDataException(this.message);

  @override
  String toString() => 'InvalidTaskDataException: $message';
}
