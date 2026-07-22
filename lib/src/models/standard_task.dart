import '../utils.dart';
import 'priority.dart';
import 'task.dart';

/// Tâche standard : titre, priorité au choix, date limite optionnelle.
class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.completed = false,
  });

  @override
  String describe() {
    final status = completed ? '[X]' : '[ ]';
    final due = dueDate != null ? ' (échéance: ${formatDate(dueDate!)})' : '';
    return '$status $title - priorité: ${priority.label}$due';
  }

  factory StandardTask.fromJson(Map<String, dynamic> json) {
    return StandardTask(
      id: json['id'] as String,
      title: json['title'] as String,
      priority: priorityFromString(json['priority'] as String),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      completed: json['completed'] as bool? ?? false,
    );
  }
}
