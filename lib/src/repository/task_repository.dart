import 'dart:convert';
import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// Dépôt de tâches persistées dans un fichier JSON local.
///
/// Implémente l'interface générique [Repository] spécialisée pour [Task].
class TaskRepository implements Repository<Task> {
  final String filePath;
  final List<Task> _tasks = [];

  TaskRepository(this.filePath) {
    _load();
  }

  void _load() {
    final file = File(filePath);
    if (!file.existsSync()) return;

    final content = file.readAsStringSync().trim();
    if (content.isEmpty) return;

    final decoded = jsonDecode(content) as List<dynamic>;
    _tasks
      ..clear()
      ..addAll(decoded.map((e) => Task.fromJson(e as Map<String, dynamic>)));
  }

  void _save() {
    final file = File(filePath);
    file.parent.createSync(recursive: true);
    final data = _tasks.map((t) => t.toJson()).toList();
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));
  }

  @override
  void add(Task item) {
    if (_tasks.any((t) => t.id == item.id)) {
      throw DuplicateTaskException(item.id);
    }
    _tasks.add(item);
    _save();
  }

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  Task? findById(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  void update(Task item) {
    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    _tasks[index] = item;
    _save();
  }

  @override
  void deleteById(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    _tasks.removeAt(index);
    _save();
  }

  /// Marque la tâche identifiée par [id] comme terminée.
  void markAsDone(String id) {
    final task = findById(id);
    if (task == null) throw TaskNotFoundException(id);
    task.completed = true;
    _save();
  }

  /// Retourne une copie triée des tâches, priorité haute en premier.
  List<Task> sortByPriority() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return sorted;
  }

  /// Retourne une copie triée des tâches par date limite croissante
  /// (les tâches sans date limite sont placées en fin de liste).
  List<Task> sortByDueDate() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return sorted;
  }
}
