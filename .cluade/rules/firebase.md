---
trigger: model_decision
description: "Apply when the task touches Firebase Auth, Cloud Firestore, App Check or Firebase AI Logic (Gemini)"
---

# Rule — Firebase (Auth, Firestore, AI Logic)

## General

- Firebase is configured with `flutterfire configure`; `lib/firebase_options.dart` is generated, never edited by hand.
- Firebase SDK calls appear **only** in `features/*/data/`. Domain and presentation never import Firebase.
- Before writing Firebase code, check current docs (Firebase MCP server, Developer Knowledge MCP or a Firebase skill). Don't rely on memory: these APIs change.

## Auth

- Email + password only (v1). Listen to `authStateChanges()` in the auth repository; the router redirects based on it.
- Map `FirebaseAuthException.code` to a friendly `AuthFailure` message (wrong password, email in use, weak password, network).

## Firestore

- Data model is fixed in `docs/architecture.md` (§ Data model). **Ask before changing it.**
- Everything is under `users/{uid}/...`. Never query another user's data.
- Write `createdAt` / `updatedAt` with `FieldValue.serverTimestamp()`.
- Security rules must keep: `allow read, write: if request.auth != null && request.auth.uid == uid;` Ask before editing them.

## AI Logic (Gemini)

- Package `firebase_ai`, backend Gemini Developer API (`FirebaseAI.googleAI()`).
- The model name lives in **one** constant: `lib/core/ai/ai_config.dart`. Check the Firebase AI Logic "models" page before setting or changing it. Never copy a model name from a skill example or from memory: models get retired.
- **App Check is required** for Firebase AI Logic. Use the debug provider in development and register the debug token in the Firebase console.
- Quizzes and flashcards use **structured output** (`responseMimeType: 'application/json'` + `responseSchema`). Parse defensively: if JSON is invalid, throw `AiFailure`, never crash.
- Never send more than the note's title and content to the model. No user email, no uid.
- AI calls cost quota: no automatic calls on page load; the user taps a button.
