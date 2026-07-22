import 'dart:io';

import 'package:task_cli/task_cli.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late String filePath;
  late TaskRepository repo;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('task_cli_test_');
    filePath = '${tempDir.path}/tasks.json';
    repo = TaskRepository(filePath);
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  test('ajoute une tâche standard et la retrouve', () {
    final task = StandardTask(id: '1', title: 'Faire les courses', priority: Priority.low);
    repo.add(task);

    final all = repo.getAll();
    expect(all.length, 1);
    expect(all.first.title, 'Faire les courses');
  });

  test('lève une exception pour un identifiant en double', () {
    repo.add(StandardTask(id: '1', title: 'A', priority: Priority.low));

    expect(
      () => repo.add(StandardTask(id: '1', title: 'B', priority: Priority.high)),
      throwsA(isA<DuplicateTaskException>()),
    );
  });

  test('marque une tâche comme terminée', () {
    repo.add(StandardTask(id: '1', title: 'Réviser Dart', priority: Priority.medium));
    repo.markAsDone('1');

    expect(repo.findById('1')!.completed, isTrue);
  });

  test('lève une exception si la tâche à terminer est introuvable', () {
    expect(() => repo.markAsDone('inconnue'), throwsA(isA<TaskNotFoundException>()));
  });

  test('supprime une tâche existante', () {
    repo.add(StandardTask(id: '1', title: 'À supprimer', priority: Priority.low));
    repo.deleteById('1');

    expect(repo.getAll(), isEmpty);
  });

  test('trie les tâches par priorité décroissante', () {
    repo.add(StandardTask(id: '1', title: 'Basse', priority: Priority.low));
    repo.add(StandardTask(id: '2', title: 'Haute', priority: Priority.high));
    repo.add(StandardTask(id: '3', title: 'Moyenne', priority: Priority.medium));

    final sorted = repo.sortByPriority();
    expect(sorted.map((t) => t.id).toList(), ['2', '3', '1']);
  });

  test('persiste les tâches dans le fichier JSON et les recharge', () {
    repo.add(UrgentTask(id: '1', title: 'Urgence', dueDate: DateTime(2026, 12, 31)));

    final reloaded = TaskRepository(filePath);
    final tasks = reloaded.getAll();

    expect(tasks.length, 1);
    expect(tasks.first, isA<UrgentTask>());
    expect(tasks.first.priority, Priority.high);
  });

  test('rejette une priorité invalide', () {
    expect(() => priorityFromString('urgentissime'), throwsA(isA<InvalidTaskDataException>()));
  });
}
