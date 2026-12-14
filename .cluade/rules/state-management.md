---
trigger: glob
globs: "lib/features/**/presentation/**/*.dart"
description: "Cubit and UI rules for pages, widgets, Cubits and states"
---

# Rule — State management (Cubit-first)

## Cubit

- One Cubit per screen or flow. It receives use cases through its constructor, never repositories or Firebase.
- State = one immutable class extending `Equatable`:

```dart
enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({this.status = NotesStatus.initial, this.notes = const [], this.errorMessage});
  final NotesStatus status;
  final List<Note> notes;
  final String? errorMessage;

  NotesState copyWith({NotesStatus? status, List<Note>? notes, String? errorMessage}) => NotesState(
        status: status ?? this.status,
        notes: notes ?? this.notes,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, notes, errorMessage];
}
```

- Every async method: emit `loading` → call use case → emit `success` **or** catch `Failure` and emit `failure` with a user-readable message.
- Never emit after `close()` (check `isClosed` after an `await` when needed).
- Use Bloc (with events) only if the spec explicitly asks for it.

## UI

- Pages: `BlocProvider` at the top, then `BlocBuilder` for UI and `BlocListener` for one-off effects (navigation, snackbars).
- Every screen handles 4 states: loading, empty, error (with retry), success.
- Widgets are `StatelessWidget` unless they own purely visual state (animation controller, text controller, password toggle).
- Navigation with `context.go()` / `context.push()` from `go_router` only. Route paths come from `core/router/app_router.dart`.
- No business rules in widgets: validation helpers live in domain or in the Cubit.
- Extract a widget when a `build` method passes ~60 lines.
