---
trigger: glob
globs: "test/**/*.dart"
description: "Testing rules: structure, mocks, Cubit tests"
---

# Rule — Testing

- `test/` mirrors `lib/`: `lib/features/notes/domain/usecases/create_note.dart` → `test/features/notes/domain/usecases/create_note_test.dart`.
- Pattern **Arrange / Act / Assert**, one behavior per test, test names describe behavior: `'emits [loading, failure] when repository throws NetworkFailure'`.
- Mock with `mocktail` only (`class MockNotesRepository extends Mock implements NotesRepository {}`). Register fallback values in `setUpAll` when needed.
- Cubits are tested with `blocTest` from `bloc_test` (`build`, `act`, `expect`, `verify`).
- No real Firebase in unit tests. Firebase is reached only in data-layer repository implementations, which are mocked from above.

## Minimum per feature

| What | Tests |
|---|---|
| Each use case | 1 success + 1 failure |
| Each Cubit method | success path + failure path (states in order) |
| Each page | 1 widget test: renders the loading and error states |

A test that was red and turned green proves something. Don't write a test that cannot fail.
