import '../utils.dart';
import 'priority.dart';
import 'task.dart';

/// Tâche urgente : priorité forcée à [Priority.high] et date limite
/// obligatoire. Ajoute une notion d'heures d'escalade et un indicateur
/// de retard ([isOverdue]).
class UrgentTask extends Task {
  final int escalationHours;

  UrgentTask({
    required super.id,
    required super.title,
    required DateTime super.dueDate,
    super.completed = false,
    this.escalationHours = 24,
  }) : super(priority: Priority.high);

  /// Vrai si la date limite est dépassée et que la tâche n'est pas terminée.
  bool get isOverdue =>
      dueDate != null && !completed && DateTime.now().isAfter(dueDate!);

  @override
  String describe() {
    final status = completed ? '[X]' : '[ ]';
    final overdueTag = isOverdue ? ' ⚠ EN RETARD' : '';
    return '$status 🔥 $title - priorité: ${priority.label} '
        '- échéance: ${formatDate(dueDate!)}$overdueTag';
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['escalationHours'] = escalationHours;
    return json;
  }

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      completed: json['completed'] as bool? ?? false,
      escalationHours: json['escalationHours'] as int? ?? 24,
    );
  }
}
