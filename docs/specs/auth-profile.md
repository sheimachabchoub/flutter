# Spec — F1 Auth (inscription + connexion)

| Field | Value |
|---|---|
| ID | F1 |
| Status | Approved |
| Owner | <ton nom> |
| Depends on | none |

> Version ajustée pour le devoir « Brancher StudyBuddy sur Firebase Authentication ».
> Par rapport à la spec d'origine : 3 champs à l'inscription (pas de confirmation),
> le nom est enregistré dans le profil Firebase Auth (`displayName`) et **rien n'est écrit dans Firestore**.
> Mot de passe oublié et écran profil sont reportés (§ 9).

## 1. Goal

Chaque étudiant a un compte privé (e-mail + mot de passe) pour que ses matières et ses notes lui appartiennent, et l'app s'ouvre directement sur l'accueil quand il revient.

## 2. User stories

- En tant que visiteur, je crée un compte avec mon nom complet, mon e-mail et un mot de passe.
- En tant qu'utilisateur, je me connecte avec mon e-mail et mon mot de passe, puis j'arrive sur l'accueil.
- En tant qu'utilisateur, je reste connecté quand je relance l'app, et je peux me déconnecter.

## 3. Acceptance criteria

**Formulaires (login et inscription)**
- [ ] **AC1** — Chaque écran est un `Form` piloté par une `GlobalKey<FormState>`. Chaque `TextFormField` a un `validator` **et** un `onSaved`. Les valeurs envoyées à Firebase viennent de `onSaved` (aucun `TextEditingController`).
- [ ] **AC2** — À la soumission : `validate()` → si valide, `save()` → appel au Cubit. Si un champ est invalide, son message s'affiche sous le champ et **aucun appel réseau** n'est fait.

**Règles de validation** (pure Dart, dans `domain`)

| Champ | Règle | Message |
|---|---|---|
| Nom complet | non vide, 2 à 40 caractères après trim | « Le nom est obligatoire » · « Le nom doit contenir entre 2 et 40 caractères » |
| E-mail | non vide, format `x@y.z` | « L'e-mail est obligatoire » · « Format d'e-mail invalide » |
| Mot de passe | non vide, ≥ 6 caractères (minimum imposé par Firebase) | « Le mot de passe est obligatoire » · « Le mot de passe doit contenir au moins 6 caractères » |

À la connexion, le mot de passe est seulement « non vide » (on ne révèle pas la règle de longueur).

**Inscription (`/register`)**
- [ ] **AC3** — Avec un nom, un e-mail et un mot de passe valides, quand je touche *Créer mon compte*, un compte est créé dans Firebase Authentication, son `displayName` reçoit le nom complet, et j'arrive sur l'accueil (`/subjects`).
- [ ] **AC4** — Aucune autre donnée n'est stockée : **aucune écriture dans Firestore**.
- [ ] **AC5** — Avec un e-mail déjà utilisé, je vois « Cet e-mail est déjà utilisé » et je reste sur la page.

**Connexion (`/login`)**
- [ ] **AC6** — Avec des identifiants corrects, quand je touche *Se connecter*, j'arrive sur l'accueil (`/subjects`).
- [ ] **AC7** — Avec un mauvais e-mail ou mot de passe, je vois « E-mail ou mot de passe incorrect » (jamais lequel des deux est faux).

**États de l'écran (les deux formulaires)**
- [ ] **AC8** — Pendant l'appel, le bouton affiche un indicateur de chargement et il est désactivé : impossible de soumettre deux fois.
- [ ] **AC9** — En cas d'échec, un message d'erreur lisible en français est visible. Aucune trace ni code brut n'est affiché.

**Session**
- [ ] **AC10** — Si j'étais connecté, quand je relance l'app, j'arrive sur `/subjects` sans voir `/login`.
- [ ] **AC11** — Déconnecté, si j'ouvre une route protégée, je suis redirigé vers `/login`. Connecté, `/login` et `/register` me renvoient vers `/subjects`.
- [ ] **AC12** — Sur l'accueil, je vois « Bonjour, <nom> » et un bouton *Se déconnecter* qui me ramène sur `/login`.

## 4. UI

| Screen | Content | States |
|---|---|---|
| Login `/login` | e-mail, mot de passe (afficher/masquer), *Se connecter*, lien vers l'inscription | idle · loading (bouton désactivé + indicateur) · erreurs sous les champs · erreur Firebase (message) |
| Inscription `/register` | nom complet, e-mail, mot de passe (afficher/masquer), *Créer mon compte*, lien vers la connexion | idle · loading · erreurs sous les champs · erreur Firebase (message) |
| Accueil `/subjects` (provisoire) | « Bonjour, <nom> », *Se déconnecter* | — (le contenu réel arrive avec F2) |

## 5. Data

- Entity `AppUser { id, email, displayName }` (displayName nullable).
- Firebase Authentication uniquement : `createUserWithEmailAndPassword`, `User.updateDisplayName`, `signInWithEmailAndPassword`, `signOut`, `authStateChanges`.
- Firestore : **rien** (ni lecture ni écriture) dans ce devoir.

## 6. Architecture slice

- domain : `entities/app_user.dart` ; `repositories/auth_repository.dart` (`authStateChanges`, `currentUser`, `signIn`, `register`, `signOut`) ; use cases `SignIn`, `Register`, `SignOut`, `WatchAuthState` ; `validators/auth_validators.dart`.
- data : `models/app_user_model.dart` (`fromFirebaseUser`, `toEntity`) ; `repositories/auth_repository_impl.dart` (FirebaseAuth seulement) ; `auth_error_messages.dart` (code `FirebaseAuthException` → message français).
- presentation : `LoginCubit` + `LoginState`, `RegisterCubit` + `RegisterState`, `SessionCubit` (utilisateur courant + déconnexion) ; pages `LoginPage`, `RegisterPage`, `HomePage` (provisoire).
- core : `error/failure.dart`, `di/injection.dart`, `router/app_router.dart` (`redirect` + `refreshListenable` sur l'état d'auth), `theme/app_theme.dart` ; `main.dart` (`Firebase.initializeApp`), `app.dart`.

## 7. Errors and edge cases

| Code `FirebaseAuthException` | Message affiché |
|---|---|
| `email-already-in-use` | Cet e-mail est déjà utilisé. |
| `invalid-email` | Format d'e-mail invalide. |
| `weak-password` | Mot de passe trop faible (6 caractères minimum). |
| `invalid-credential`, `wrong-password`, `user-not-found`, `INVALID_LOGIN_CREDENTIALS` | E-mail ou mot de passe incorrect. |
| `user-disabled` | Ce compte a été désactivé. |
| `too-many-requests` | Trop de tentatives. Patientez un moment. |
| `network-request-failed` | Pas de connexion. Réessayez. |
| `operation-not-allowed` | La connexion par e-mail n'est pas activée. |
| tout autre code / erreur inattendue | Une erreur est survenue. Réessayez. |

- E-mail avec espaces ou majuscules : trim + minuscules avant l'envoi.
- Le compte est créé mais `updateDisplayName` échoue : on déconnecte et on affiche une erreur (pas de compte sans nom côté session).

## 8. Tests required

- Validators : nom, e-mail, mot de passe (cas valides et invalides).
- Use cases : `SignIn`, `Register`, `SignOut` — succès + échec (mock `AuthRepository`).
- Data : traduction des codes d'erreur en messages français.
- Cubits : `LoginCubit` et `RegisterCubit` émettent `[loading, success]` et `[loading, failure]`.
- Widget : la page de login affiche un indicateur et un bouton désactivé en état loading ; un formulaire invalide n'appelle pas le Cubit.

## 9. Out of scope

Mot de passe oublié, écran profil et modification du nom, écriture du profil dans Firestore (`users/{uid}`, traité en séance), connexion Google/Apple, vérification de l'e-mail, suppression de compte.

## 10. Open questions

- None.
