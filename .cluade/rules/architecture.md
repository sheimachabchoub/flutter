---
trigger: glob
globs: "lib/**/*.dart"
description: "Lite Clean Architecture rules for every Dart file under lib/"
---

# Rule — Architecture (Lite Clean)

Full explanation: `docs/architecture.md`. This rule is the checklist.

## Folders

- Feature code lives in `lib/features/<feature>/{domain,data,presentation}/`.
- Shared code lives in `lib/core/` (di, router, error, ai, theme). Nothing feature-specific in `core/`.
- One public class per file. File names in `snake_case.dart`, matching the class.

## Layer rules

| Layer | May import | Must NOT import |
|---|---|---|
| domain | `dart:*`, `equatable`, other domain files, `core/error` (pure Dart) | `flutter`, `firebase_*`, `cloud_firestore`, `data/`, `presentation/` |
| data | domain, Firebase SDKs, `core/error` | `presentation/`, `flutter/material.dart` |
| presentation | domain, `flutter_bloc`, `go_router`, Flutter | `data/`, Firebase SDKs |

## Domain

- Entities extend `Equatable`, have `final` fields and a `const` constructor.
- Repositories are `abstract interface class` contracts.
- One use case per user action, with a single `call()` method. Name it as a verb: `SignIn`, `CreateNote`, `SummarizeNote`.

## Data

- Models (`NoteModel`) know Firestore: `fromMap`, `toMap`, `toEntity()`. Entities never do.
- Repository implementations catch `FirebaseException` / `FirebaseAuthException` and throw a `Failure` from `core/error/failure.dart`.
- A separate datasource class is added **only** when one repository uses two sources. Otherwise, the repository calls Firebase directly.

## Wiring

- Register everything in `lib/core/di/injection.dart` with `get_it`: repositories and use cases as lazy singletons, Cubits as factories.
- Pages get their Cubit with `BlocProvider(create: (_) => sl<XCubit>())`.

## Not in this project

No `Either`/`dartz`/`fpdart`, no `freezed`, no code generation, no extra mapper classes, no "base use case" generics. Keep it lite.
