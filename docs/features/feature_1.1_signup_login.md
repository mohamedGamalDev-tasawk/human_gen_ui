# Feature 1.1 — Sign up / log in

Type: `Core` · Priority: `P0` · Backend: Firebase

## Overview
Entry point to the app. Every other feature (habits, check-ins, coaching history) is scoped to an authenticated user, so this has to ship first and be rock solid — no AI involved here, deliberately, since auth is exactly the kind of load-bearing path that should never depend on GenUI.

## User stories
- As a new user, I want to create an account with email/password or a one-tap social login, so I can start onboarding quickly.
- As a returning user, I want to be signed in automatically on app relaunch, so I don't re-authenticate every time.
- As a user, I want a clear error message if my email/password is wrong, so I know what to fix.
- As a user, I want to reset my password if I forget it.

## Acceptance criteria
1. User can sign up with email + password (min 8 characters).
2. User can sign up / log in with Google in one tap.
3. User can sign up / log in with Sign in with Apple (required by App Store guidelines if any other social login is offered).
4. Session persists across app restarts without re-entering credentials.
5. User can request a password reset email.
6. Auth errors (wrong password, email already in use, network failure, weak password) show a specific, human-readable message — never a raw Firebase error code.
7. Signing out clears local session and returns to the login screen.
8. If email verification is required, unverified users see a "verify your email" prompt but are not hard-blocked from a limited app experience (avoid killing onboarding momentum).

## UI flow
```
Splash (check auth state)
  → authenticated → Home
  → not authenticated → Welcome screen
        → [Continue with Google] → Home (on success)
        → [Continue with Apple]  → Home (on success)
        → [Sign up with email]   → Email/password form → Home
        → [Log in]               → Email/password form → Home
              → [Forgot password?] → Reset email sent confirmation
```

## Data model
No custom Firestore document is required just for auth — Firebase Auth manages the user record itself (`uid`, `email`, `providerData`, `emailVerified`). A corresponding `users/{uid}` Firestore profile document is created on first successful sign-in (see feature 6.1 for its shape), triggered from a Cloud Function `onCreate` auth trigger or client-side right after first login.

## Technical implementation (Flutter + Firebase)

**Packages:** `firebase_core`, `firebase_auth`, `google_sign_in`, `sign_in_with_apple`.

**Session state:** listen to `FirebaseAuth.instance.authStateChanges()` at the app root (e.g. wrapped around `MaterialApp` with a `StreamBuilder`) to route between the auth flow and the main app. Firebase persists the session locally by default — no manual token storage needed.

**Email/password:**
```dart
await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
```

**Google sign-in:**
```dart
final googleUser = await GoogleSignIn().signIn();
final googleAuth = await googleUser!.authentication;
final credential = GoogleAuthProvider.credential(
  accessToken: googleAuth.accessToken,
  idToken: googleAuth.idToken,
);
await FirebaseAuth.instance.signInWithCredential(credential);
```

**Apple sign-in:** use `sign_in_with_apple` to get an `AuthorizationCredentialAppleID`, then wrap it in `OAuthProvider("apple.com").credential(...)` and pass to `signInWithCredential`.

**Error mapping:** catch `FirebaseAuthException`, switch on `e.code` (`user-not-found`, `wrong-password`, `email-already-in-use`, `weak-password`, `network-request-failed`, `invalid-email`) and map each to a specific UI string — never surface `e.message` directly to the user.

## Edge cases
- User tries Google sign-in with an email that already has a password account → Firebase throws `account-exists-with-different-credential`; prompt them to log in with the original method and offer to link providers afterward.
- No network at launch → show a retry state, don't hang on the splash screen indefinitely.
- Apple sign-in on Android → hide the Apple button; it's iOS-only.

## Security
- Enforce Firestore security rules so a user can only read/write documents under `users/{their own uid}` — set this up before any other Firestore-backed feature ships, since it's much harder to retrofit later.
- Enable App Check (Firebase) before public launch to reduce abuse of the free tier.

## Out of scope (this feature)
- Onboarding conversation content (feature 1.2)
- Account deletion flow (feature 1.4)
- Multi-factor auth (not needed for MVP)

## Dependencies
- None — this is the first feature to implement.
