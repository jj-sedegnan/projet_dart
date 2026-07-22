import 'dart:io';

import 'package:task_cli/task_cli.dart';

void main(List<String> arguments) {
  final repo = TaskRepository('tasks.json');

  if (arguments.isEmpty) {
    printUsage();
    return;
  }

  final command = arguments[0];
  final rest = arguments.sublist(1);

  try {
    switch (command) {
      case 'add':
        _handleAdd(repo, rest);
        break;
      case 'list':
        _handleList(repo, rest);
        break;
      case 'done':
        _handleDone(repo, rest);
        break;
      case 'delete':
        _handleDelete(repo, rest);
        break;
      case 'help':
        printUsage();
        break;
      default:
        stderr.writeln('Commande inconnue: "$command"');
        printUsage();
        exit(1);
    }
  } on TaskNotFoundException catch (e) {
    stderr.writeln(e);
    exit(1);
  } on DuplicateTaskException catch (e) {
    stderr.writeln(e);
    exit(1);
  } on InvalidTaskDataException catch (e) {
    stderr.writeln(e);
    exit(1);
  }
}

/// Parse des arguments du style `--clé valeur` en une Map.
Map<String, String> _parseOptions(List<String> args) {
  final options = <String, String>{};
  var i = 0;
  while (i < args.length) {
    final arg = args[i];
    if (arg.startsWith('--')) {
      final key = arg.substring(2);
      if (i + 1 < args.length && !args[i + 1].startsWith('--')) {
        options[key] = args[i + 1];
        i += 2;
      } else {
        options[key] = 'true';
        i += 1;
      }
    } else {
      i += 1;
    }
  }
  return options;
}

void _handleAdd(TaskRepository repo, List<String> args) {
  final options = _parseOptions(args);
  final title = options['title'];
  if (title == null || title.trim().isEmpty) {
    throw InvalidTaskDataException(
      'Le titre est obligatoire (--title "...").',
    );
  }

  final isUrgent = options['urgent'] == 'true';

  final dueRaw = options['due'];
  DateTime? due;
  if (dueRaw != null) {
    try {
      due = DateTime.parse(dueRaw);
    } catch (_) {
      throw InvalidTaskDataException(
        'Date invalide: "$dueRaw". Format attendu: AAAA-MM-JJ.',
      );
    }
  }

  final id = DateTime.now().microsecondsSinceEpoch.toString();

  Task task;
  if (isUrgent) {
    if (due == null) {
      throw InvalidTaskDataException(
        'Une tâche urgente nécessite une date limite (--due AAAA-MM-JJ).',
      );
    }
    task = UrgentTask(id: id, title: title, dueDate: due);
  } else {
    final priorityRaw = options['priority'] ?? 'medium';
    final priority = priorityFromString(priorityRaw);
    task = StandardTask(id: id, title: title, priority: priority, dueDate: due);
  }

  repo.add(task);
  print('Tâche ajoutée (id: $id).');
}

void _handleList(TaskRepository repo, List<String> args) {
  final options = _parseOptions(args);
  final sortBy = options['sort'];

  List<Task> tasks;
  if (sortBy == 'priority') {
    tasks = repo.sortByPriority();
  } else if (sortBy == 'date') {
    tasks = repo.sortByDueDate();
  } else {
    tasks = repo.getAll();
  }

  if (tasks.isEmpty) {
    print('Aucune tâche enregistrée.');
    return;
  }

  for (final task in tasks) {
    print('${task.id}: ${task.describe()}');
  }
}

void _handleDone(TaskRepository repo, List<String> args) {
  if (args.isEmpty) {
    throw InvalidTaskDataException('Usage: done <id>');
  }
  repo.markAsDone(args[0]);
  print('Tâche ${args[0]} marquée comme terminée.');
}

void _handleDelete(TaskRepository repo, List<String> args) {
  if (args.isEmpty) {
    throw InvalidTaskDataException('Usage: delete <id>');
  }
  repo.deleteById(args[0]);
  print('Tâche ${args[0]} supprimée.');
}

void printUsage() {
  print('''
Usage: dart run bin/task_cli.dart <commande> [options]

Commandes:
  add --title "Titre" [--priority low|medium|high] [--due AAAA-MM-JJ] [--urgent]
  list [--sort priority|date]
  done <id>
  delete <id>
  help
''');
}
