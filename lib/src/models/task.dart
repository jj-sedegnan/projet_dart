import '../exceptions/task_exceptions.dart';
import 'interfaces.dart';
import 'priority.dart';
import 'standard_task.dart';
import 'urgent_task.dart';

/// Classe abstraite représentant une tâche.
///
/// Implémente [Describable] (affichage en CLI) et [JsonSerializable]
/// (persistance). Les sous-classes concrètes sont [StandardTask] et
/// [UrgentTask].
abstract class Task implements Describable, JsonSerializable {
  final String id;
  String title;
  Priority priority;
  DateTime? dueDate;
  bool completed;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    this.completed = false,
  });

  @override
  String describe();

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': runtimeType.toString(),
      'id': id,
      'title': title,
      'priority': priority.label,
      'dueDate': dueDate?.toIso8601String(),
      'completed': completed,
    };
  }

  /// Reconstruit une [Task] concrète (StandardTask ou UrgentTask) à
  /// partir de sa représentation JSON, en se basant sur le champ
  /// discriminant "type".
  static Task fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'StandardTask';
    switch (type) {
      case 'UrgentTask':
        return UrgentTask.fromJson(json);
      case 'StandardTask':
        return StandardTask.fromJson(json);
      default:
        throw InvalidTaskDataException('Type de tâche inconnu: "$type".');
    }
  }
}
