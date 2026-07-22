# Task CLI (Dart)

Application en ligne de commande de gestion de tâches, écrite en **Dart pur** (sans Flutter).

## Fonctionnalités

- Ajouter une tâche (titre, priorité, date limite optionnelle)
- Lister les tâches, avec tri par priorité ou par date
- Marquer une tâche comme terminée
- Supprimer une tâche
- Persistance automatique dans un fichier `tasks.json`

## Architecture

- `Task` (classe abstraite) implémente les interfaces `Describable` et `JsonSerializable`
- `StandardTask` et `UrgentTask` héritent de `Task` — les tâches urgentes ont une priorité `high` forcée et une date limite obligatoire (constructeur plus contraignant que la classe parente)
- `Repository<T>` est une interface **générique**, implémentée par `TaskRepository` pour la persistance JSON
- Exceptions personnalisées : `TaskNotFoundException`, `DuplicateTaskException`, `InvalidTaskDataException`

## Installation

Nécessite le [Dart SDK](https://dart.dev/get-dart) (>= 3.0).

```bash
dart pub get
```

## Utilisation

```bash
# Ajouter une tâche standard
dart run bin/task_cli.dart add --title "Réviser Dart" --priority high --due 2026-08-01

# Ajouter une tâche urgente (priorité high automatique, date obligatoire)
dart run bin/task_cli.dart add --title "Corriger le bug en prod" --urgent --due 2026-07-24

# Lister les tâches
dart run bin/task_cli.dart list
dart run bin/task_cli.dart list --sort priority
dart run bin/task_cli.dart list --sort date

# Marquer une tâche comme terminée
dart run bin/task_cli.dart done <id>

# Supprimer une tâche
dart run bin/task_cli.dart delete <id>

# Aide
dart run bin/task_cli.dart help
```

Les tâches sont stockées dans `tasks.json`, créé automatiquement dans le dossier courant.

## Lancer les tests

```bash
dart test
```

8 tests unitaires couvrent : l'ajout, la détection de doublons, le marquage "terminé", la suppression, le tri par priorité, la persistance JSON (écriture + relecture), et la validation de la priorité.

## Structure du projet

```
task_cli/
├── bin/
│   └── task_cli.dart          # Point d'entrée CLI
├── lib/
│   ├── task_cli.dart           # Fichier barrel (exports publics)
│   └── src/
│       ├── exceptions/
│       │   └── task_exceptions.dart
│       ├── models/
│       │   ├── interfaces.dart      # Describable, JsonSerializable
│       │   ├── priority.dart
│       │   ├── task.dart            # Classe abstraite de base
│       │   ├── standard_task.dart   # Sous-classe concrète
│       │   └── urgent_task.dart     # Sous-classe concrète
│       ├── repository/
│       │   ├── repository.dart      # Interface générique Repository<T>
│       │   └── task_repository.dart # Implémentation JSON
│       └── utils.dart
├── test/
│   └── task_repository_test.dart
├── pubspec.yaml
└── README.md
```
