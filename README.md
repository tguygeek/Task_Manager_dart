# Task Manager CLI (Dart)

Application en ligne de commande de gestion de tâches, écrite en **Dart pur**
(aucune dépendance Flutter, aucun package tiers en dépendance de production).

## Fonctionnalités

- Ajouter une tâche (titre, priorité `low`/`medium`/`high`, échéance optionnelle)
- Lister toutes les tâches, triées par priorité ou par date d'échéance
- Marquer une tâche comme terminée
- Supprimer une tâche
- Persistance automatique dans un fichier JSON local (`tasks.json`)

## Architecture

```
lib/
  models/
    priority.dart        # enum Priority + parsing
    task.dart             # classe abstraite Task, implémente Comparable<Task>
    simple_task.dart      # Task -> SimpleTask (priorités low/medium)
    urgent_task.dart      # Task -> UrgentTask (priorité high, échéance obligatoire)
  exceptions/
    task_exceptions.dart  # AppException, InvalidTaskException,
                           # TaskNotFoundException, PersistenceException
  repository/
    repository.dart           # interface générique Repository<T>
    json_task_repository.dart # Repository<Task> persistant en JSON
  services/
    task_service.dart     # logique métier (validation, tri, orchestration)
  util/
    id_generator.dart     # génération d'identifiants uniques
bin/
  main.dart                # point d'entrée CLI interactif
test/
  task_test.dart            # tests sur les modèles
  task_service_test.dart    # tests sur le service + le dépôt JSON
```

### Choix techniques (exigences du projet)

- **Classes abstraites + héritage** : `Task` est abstraite ; `SimpleTask` et
  `UrgentTask` en héritent et redéfinissent `type` et `toString()`.
- **Interface** : `Task` implémente `Comparable<Task>` (tri natif Dart), et
  `JsonTaskRepository` implémente l'interface générique `Repository<Task>`.
- **Génériques** : `Repository<T>` définit un contrat CRUD réutilisable pour
  n'importe quelle entité, pas seulement les tâches.
- **Exceptions personnalisées** : `InvalidTaskException`,
  `TaskNotFoundException`, `PersistenceException`, toutes basées sur
  `AppException`, interceptées proprement dans `bin/main.dart`.
- **Tests unitaires** : 11 tests avec le package `test`, couvrant modèles,
  service métier et persistance.

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) >= 3.0.0

## Installation

```bash
git clone <url-du-repo>
cd task_manager_cli
dart pub get
```

## Lancer l'application

```bash
dart run bin/main.dart
```

Un menu interactif s'affiche :

```
1. Ajouter une tâche
2. Lister les tâches
3. Marquer une tâche comme terminée
4. Supprimer une tâche
5. Quitter
```

Les données sont automatiquement sauvegardées dans `tasks.json`, créé à la
racine du projet au premier ajout.

## Lancer les tests

```bash
dart test
```

Pour un rapport détaillé :

```bash
dart test --reporter expanded
```

## Exemple d'utilisation

```
=== Gestionnaire de tâches (Dart CLI) ===
1. Ajouter une tâche
2. Lister les tâches
3. Marquer une tâche comme terminée
4. Supprimer une tâche
5. Quitter
Votre choix > 1
Titre : Préparer la soutenance
Priorité (low/medium/high) : high
Date limite (AAAA-MM-JJ, vide = aucune) : 2026-08-15
Tâche ajoutée avec l'id 1753900000000000-1

Votre choix > 2
Trier par (priority/date) [priority] :
[1753900000000000-1] [ ] Préparer la soutenance — priorité : high (échéance : 2026-08-15 00:00) ⚠ URGENT
```
