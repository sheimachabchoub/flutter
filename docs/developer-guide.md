# StudyBuddy — Developer & AI Workflow Guide

Welcome to **StudyBuddy**. This guide explains how the project is organized, how the AI-assisted development kit works, and the exact workflow you should follow as a developer to build features cleanly from start to finish.

---

## 1. How This Repository Works

StudyBuddy is a Flutter + Firebase mobile app (Material 3, Lite Clean Architecture, Cubit) designed to be built **spec-first** with an AI coding agent as your pair programmer.

You do **not** need a specific AI tool. The repository uses shared standards so the exact same project files steer **Antigravity, Claude Code, Cursor, Codex, GitHub Copilot, OpenCode, Kilo, and Cline**.

### Your role vs. the agent's role

- **You (the developer)** own the specs, approve every implementation plan, review diffs, run final checks, and are responsible for every line you push.
- **The AI agent** drafts plans, writes tests and code strictly within the approved spec and architecture rules, and reviews branches.

---

## 2. The AI Ecosystem (5 Layers + Prompts)

Understanding where each piece of information lives prevents confusion and keeps the agent accurate:

| Layer | Question it answers | Where it lives | Loaded when | Who edits it |
|---|---|---|---|---|
| **1. Specs** | *What* are we building and how do we verify it? | `docs/specs/*.md` | When working on that feature | You (agent may draft via Prompt 02) |
| **2. Instructions** | What must every agent *always* know about this repo? | `AGENTS.md` (+ `CLAUDE.md` bridge) | Every session, automatically | Maintainer / You (keep short) |
| **3. Rules** | Which constraints apply to *these files or topics*? | `.agents/rules/*.md` | By file glob or topic | Maintainer / You |
| **4. Skills** | *How* do I perform this kind of task well? | `.agents/skills/` (+ `.claude/skills/`) | On demand when task matches | Installed via `skills.sh`, **never edited** |
| **5. MCP Servers** | Which *live tools and data* can the agent access? | Per-tool config (see `docs/ai/mcp.md`) | Agent calls them during work | Configured per developer |
| **Prompts** *(action)* | *What do I ask the agent right now?* | `docs/prompts/*.md` | When you paste one into chat | You |

### Conflict resolution rule

> **If an installed skill disagrees with our `.agents/rules/` or `AGENTS.md`, our rules always win.**  
> Never edit an installed skill file to fix a conflict; document the override in `.agents/rules/` if needed.

### Where to find existing docs

- **Product scope & out-of-scope:** `docs/product/overview.md`
- **Feature list, routes & build order:** `docs/product/features.md`
- **Architecture, layers & Firestore data model:** `docs/architecture.md`
- **Feature specs:** `docs/specs/` (`auth-profile.md`, `subjects-notes.md`, `ai-study-tools.md`, `_template.md`)
- **AI setup details:** `docs/ai/ecosystem.md`, `docs/ai/tool-setup.md`, `docs/ai/mcp.md`, `docs/ai/skills-catalog.md`
- **Ready-to-use prompts:** `docs/prompts/` (`01-bootstrap.md` → `04-review.md`)

---

## 3. First-Time Developer Setup

### Prerequisites

- **Flutter & Dart SDK** (Dart 3.9+ for the Dart MCP server)
- **Node.js** (for `npx skills` and the Firebase MCP server)
- **Firebase CLI & FlutterFire CLI** (`flutterfire configure`)
- **One AI coding tool** from the supported list (Antigravity, Claude Code, Cursor, Codex, Copilot, OpenCode, Kilo, or Cline)

### Step-by-step setup

1. **Clone and fetch packages:**
   ```bash
   git clone <repo-url>
   cd study_buddy_ai_starter
   flutter pub get
   ```

2. **Connect your own Firebase project:**
   ```bash
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` (never edit it by hand).

3. **Set up Firebase App Check (required for Gemini AI):**
   - Enable **App Check** in your Firebase Console.
   - In development, use the **debug provider** and register the debug token printed in your app logs under *Firebase Console → App Check → Apps → Manage debug tokens*. Without this, `firebase_ai` calls will fail.

4. **Install skills (if not already committed in `.agents/skills/`):**
   - If `skills-lock.json` and `.agents/skills/` are already committed, `git pull` gives you the exact set.
   - Otherwise, install the teacher-approved shortlist from `docs/ai/skills-catalog.md`:
     ```bash
     npx skills add <owner/repo> --skill <skill-name> -a universal -a claude-code
     ```
     *(On Windows without Developer Mode enabled, add `--copy` if symlinks fail.)*

5. **Configure MCP servers for your tool:**
   - Follow `docs/ai/mcp.md` to add the **Dart & Flutter** (`dart mcp-server`) and **Firebase** (`npx -y firebase-tools@latest mcp`) servers to your tool's config file.
   - *(Safety note: the Firebase MCP server uses your Firebase login—always point it at a dev project.)*

6. **Optional — Using OpenCode, Kilo, or Cline with OpenRouter / Groq:**
   - Create an API key on OpenRouter or Groq and paste it in your tool's settings (never commit keys to the repo).
   - Pick a model that supports **tool calling**. Smaller models need shorter prompts focused on one spec at a time; always run `flutter analyze` and `flutter test` yourself.

7. **Verify your setup with the Check Prompt:**
   Open a new agent session at the **project root** and paste:
   ```text
   Without changing any file, tell me:
   1. which instruction files you loaded (AGENTS.md? CLAUDE.md? rules?),
   2. which skills you can see,
   3. which MCP servers and tools you can use,
   4. in 3 lines, what StudyBuddy is and which spec comes first.
   ```
   If any item comes back empty, fix that layer before writing code (`docs/ai/tool-setup.md`).

---

## 4. The Spec-Driven Development Workflow

Every piece of work follows this loop:

```text
Spec (docs/specs/) ─► Prompt 03 ─► Plan ─► You Approve ─► Tests First ─► Code ─► Format/Analyze/Test ─► Prompt 04 Review ─► PR
```

### Phase 1: Bootstrap (only if starting from an empty `lib/`)

If the `core/` skeleton and feature folders do not exist yet, run **`docs/prompts/01-bootstrap.md`**:
- The agent proposes `flutter pub add` commands for the packages in `docs/architecture.md` § 9 and **waits for your OK**.
- Creates `lib/core/` (`ai/ai_config.dart`, `di/injection.dart`, `error/failure.dart`, `router/app_router.dart`, `theme/app_theme.dart`), updates `main.dart` and `app.dart`, and creates empty `domain/`, `data/`, `presentation/` folders for `auth`, `subjects`, `notes`, and `study_tools`.

### Phase 2: Follow the Build Order

Implement features in the order defined in `docs/product/features.md`:
1. **F1 — Auth & profile** (`docs/specs/auth-profile.md`) — gates all other screens.
2. **F2 — Subjects & notes** (`docs/specs/subjects-notes.md`) — F2.1 → F2.6.
3. **F3 — AI study tools** (`docs/specs/ai-study-tools.md`) — F3.1 → F3.2 → F3.3.
4. **Should / Could items** or custom features.

> **Adding your own feature?** Never invent code without a spec. Use **`docs/prompts/02-write-spec.md`** first. The agent checks `docs/product/overview.md` for out-of-scope conflicts, asks up to 5 clarifying questions, writes `docs/specs/<feature-name>.md` from `_template.md`, and updates `docs/product/features.md`.

### Phase 3: Implement a Spec (`docs/prompts/03-implement-spec.md`)

1. **Plan & Approve:** Paste Prompt 03 with the spec filename (e.g., `auth-profile.md`). The agent reads `AGENTS.md`, `docs/architecture.md`, the spec, and the relevant `.agents/rules/*.md`, then gives you a **layer-by-layer plan** (`domain → data → presentation → core wiring`) and test list. **Review and approve before it writes code.**
2. **Tests First (Red → Green):**
   - Domain entities, repository contracts, and use cases + unit tests.
   - Data models and repository implementations (talking to Firebase).
   - Presentation Cubits + `blocTest` tests, then pages and widgets + widget tests.
3. **Wire DI & Routing:** Register repositories, use cases, and Cubits in `lib/core/di/injection.dart` and add routes in `lib/core/router/app_router.dart`.
4. **Verify & Tick Criteria:** Run formatting, static analysis, and tests, then tick off the met Acceptance Criteria (`- [x]`) in the spec file.

### Phase 4: Pre-PR Code Review (`docs/prompts/04-review.md`)

Before opening a Pull Request:
1. Open a **brand-new chat/session** (so the reviewer has no bias from writing the code).
2. Paste **`docs/prompts/04-review.md`**.
3. The agent reviews `git diff main...HEAD` without editing files and outputs a severity table (`blocker` / `should fix` / `nit`) checking spec compliance, layer imports, 4-state UI handling, `Failure` mapping, test quality, Firebase/AI safety, and readability.
4. Fix all blockers, re-run checks, and paste the review summary into your PR description.

---

## 5. Architecture & Coding Rules (Cheat Sheet)

StudyBuddy uses **Lite Clean Architecture + Cubit**.

### Folder layout

```text
lib/
├── main.dart                     # Firebase.initializeApp, App Check, initDependencies, runApp
├── app.dart                      # MaterialApp.router + theme
├── firebase_options.dart         # Generated by flutterfire configure
├── core/
│   ├── ai/ai_config.dart         # Single Gemini model constant + limits
│   ├── di/injection.dart         # get_it registrations
│   ├── error/failure.dart        # Sealed Failure classes
│   ├── router/app_router.dart    # go_router + auth redirect
│   └── theme/app_theme.dart
└── features/
    ├── auth/
    ├── subjects/
    ├── notes/
    └── study_tools/
        ├── domain/               # entities · repositories (abstract) · usecases
        ├── data/                 # models (fromMap/toMap/toEntity) · repositories (impl)
        └── presentation/         # cubit · pages · widgets
```

### Layer import rules (strictly enforced)

| Layer | Allowed imports | Forbidden imports |
|---|---|---|
| **domain** | `dart:*`, `equatable`, other `domain/`, `core/error` | `flutter`, `firebase_*`, `cloud_firestore`, `data/`, `presentation/` |
| **data** | `domain/`, Firebase SDKs, `core/error` | `presentation/`, `flutter/material.dart` |
| **presentation** | `domain/`, `flutter_bloc`, `go_router`, Flutter | `data/`, Firebase SDKs |

### Key conventions

- **One public class per file** (`snake_case.dart` matching the class name).
- **Use cases:** One class per user action with a single `call()` method, named as a verb (`SignIn`, `CreateNote`, `SummarizeNote`).
- **Errors:** Data layer catches `FirebaseException` / `FirebaseAuthException` and throws a sealed `Failure` (`AuthFailure`, `NetworkFailure`, `NotFoundFailure`, `ValidationFailure`, `AiFailure`). Cubits catch `Failure` and emit a failure state with `f.message`. Raw exceptions must never reach the UI.
- **State management (Cubit-first):**
  - One Cubit per screen/flow; receives **use cases** (never repositories or Firebase).
  - Immutable `Equatable` state with `copyWith`.
  - Check `isClosed` after `await` before emitting.
  - Every screen handles **4 states**: `loading`, `empty`, `error` (with retry), and `success`.
  - Use `StatelessWidget` unless managing purely visual state (e.g., `TextEditingController`, password visibility toggle). Extract widgets when `build()` exceeds ~60 lines.
- **Deliberately NOT used:** No `Either`/`dartz`/`fpdart`, no `freezed`, no `build_runner`, no `setState` for feature state, no `print()`, no `dynamic`.

---

## 6. Firebase, Firestore & Gemini AI Guardrails

### Cloud Firestore
- **Data model is fixed** in `docs/architecture.md` § 8 (`users/{uid}`, `users/{uid}/subjects/{subjectId}`, `users/{uid}/subjects/{subjectId}/notes/{noteId}`).
- Never query another user's data.
- Write `createdAt` and `updatedAt` using `FieldValue.serverTimestamp()`.
- When deleting a subject, batch-delete its notes first in the repository (Firestore client SDK does not cascade-delete subcollections).

### Firebase AI Logic (Gemini)
- Use `firebase_ai` with `FirebaseAI.googleAI()`.
- **Model name:** Defined in **one place only** (`lib/core/ai/ai_config.dart`), verified against the official Firebase AI Logic models documentation. Never hardcode a model name from memory or copy one from a skill example.
- **Privacy:** Never send more than the note's `title` and `content` to Gemini (never `uid`, `email`, or personal data).
- **Structured output:** Quizzes and flashcards must use `responseMimeType: 'application/json'` + `responseSchema`, with defensive JSON parsing that throws `AiFailure` on invalid output.
- **Cost/Quota:** AI calls only happen on explicit user action (button tap), never automatically on page load.

---

## 7. Testing & Definition of Done

### Testing rules (`.agents/rules/testing.md`)

- `test/` mirrors `lib/` (e.g., `lib/features/notes/domain/usecases/create_note.dart` → `test/features/notes/domain/usecases/create_note_test.dart`).
- Use **Arrange / Act / Assert**, `mocktail` for mocks, and `bloc_test` (`blocTest`) for Cubits.
- **No real Firebase** in unit tests.
- **Minimum coverage per feature:**
  - Every use case: at least **1 success + 1 failure** test.
  - Every Cubit method: **success path + failure path** (verifying emitted states in order).
  - Every page: at least **1 widget test** verifying loading and error states.

### Commands to run before every commit / PR

```bash
dart format .
flutter analyze
flutter test
```

### Definition of Done checklist

- [ ] Every acceptance criterion in the feature's spec is met and ticked
- [ ] `dart format .` applied
- [ ] `flutter analyze` reports **0 issues**
- [ ] All unit, Cubit, and widget tests pass (`flutter test`)
- [ ] UI handles loading, empty, error, and success states
- [ ] No layer violations (domain is pure Dart)
- [ ] Reviewed with `docs/prompts/04-review.md` in a fresh session

---

## 8. Boundaries — Always Ask Before Doing These

Both you and the agent must stop and confirm before:
1. Adding any package (`flutter pub add <name>`).
2. Changing Firestore security rules.
3. Changing the Firestore data model.
4. Deleting files.
5. Touching `android/` or `ios/` native configuration.
6. Building anything listed under **Out of scope for v1** in `docs/product/overview.md` (e.g., AI tutor chat, note sharing, PDFs/images/voice, social login, push notifications).
