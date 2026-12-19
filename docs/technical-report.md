# TripNest Technical Report

> Assessment draft. Firebase Authentication and the Firestore database/rules are configured. The project stays on Firebase's Spark plan; journal photos are stored only on each device.

## Cover

**Project:** TripNest — Travel Planning and Expense Manager  
**Module:** [Add module and course details]  
**Student:** [Add name and student ID]  
**Submission date:** [Add date]

## Contents

1. Overview
2. Features and screens
3. Architecture
4. Local storage and online synchronization
5. Data fields
6. Third-party libraries
7. Testing
8. Issues and fixes
9. Evidence and submission links
10. References

## 1. Overview

TripNest is a Flutter travel-planning app for organizing trips, tracking expenses, preparing a packing checklist, and saving travel memories. Local records and the pending-operation queue use SharedPreferences. Signed-in users can synchronize their records through Firebase Authentication and Cloud Firestore.

Firebase project `tripnest-esoft-2026` has email/password Authentication enabled and a named Firestore Enterprise Native database `tripnest` in `asia-south1` (Mumbai). Owner-only Firestore rules are deployed and retained. TripNest remains on the Firebase Spark plan and does not use Firebase Cloud Storage. Journal photos are copied into the app's private documents directory and their file paths remain in the local cache; Firestore stores journal metadata with `image: null`.

## 2. Features and screens

| Screen | User workflow | CRUD |
|---|---|---|
| Dashboard | View the TripNest landing screen and navigate to app features | Read |
| Trips | Plan a trip with destination, dates, traveller count, and notes | Create, read, delete |
| Expenses & Budget | Set a budget, record categorized expenses, and review totals | Create, read, update budget, delete |
| Packing Checklist | Add categorized items, mark packed, and remove items | Create, read, update, delete |
| Travel Journal | Save dated memories with a title, location, story, and optional photo | Create, read, delete |
| Destinations | Browse curated destination content | Read |

Email/password registration, sign-in, password reset, and sign-out are available through Firebase Authentication.

## 3. Architecture

```mermaid
flowchart TD
  AUTH[Firebase email/password Auth] --> GATE[AuthGate]
  GATE --> UI[Flutter feature screens]
  UI --> STORE[StorageService]
  STORE --> LOCAL[SharedPreferences per-user cache]
  STORE --> QUEUE[Durable per-user sync queue]
  QUEUE --> SYNC[FirebaseSyncService]
  SYNC --> DB[Firestore Enterprise database: tripnest]
  UI --> PHOTOS[Local app documents: journal photos]
```

On sign-in, the app binds local cache keys to the authenticated UID, drains queued writes, and pulls the user’s Firestore collections. Local edits update SharedPreferences immediately and queue an idempotent upsert/delete. The app retries pending writes after edits, at sign-in, and periodically while signed in. Each user’s database path is scoped to `users/{uid}`.

## 4. Local storage and online synchronization

Each feature loads its user-scoped local cache first. Creates, edits, and deletes save locally and replace older pending operations for the same document. `FirebaseSyncService` writes the queue to `users/{uid}/{collection}/{documentId}`, removes operations after acknowledgement, then refreshes the local cache from Firestore. A network error leaves the corresponding operation queued for retry. Each user’s database path is scoped to `users/{uid}`.

Firestore offline cache is not the only offline mechanism: SharedPreferences preserves UI records and the app’s durable queue across restarts. Journal photos are copied from the picker cache into the app's private documents directory. Their local file paths are retained in the local journal cache, while Firestore stores `image: null`; photo files are device-local and are not synchronized.

## 5. Data fields

| Collection | Fields |
|---|---|
| trips | `id`, `title`, `destination`, `startDate`, `endDate`, `travellers`, `notes` |
| expenses | `id`, `title`, `amount`, `category`, `date` |
| packing | `id`, `name`, `category`, `done` |
| journal | `id`, `title`, `location`, `description`, `date`, `image` (null in Firestore; local file path in device cache) |
| settings/budget | `id`, `amount` |

Dates are ISO strings. Server rules validate field types, required and allowed keys, size limits, categories, positive numeric ranges, and document identity. The full model is in [firestore-data-model.md](firestore-data-model.md).

## 6. Third-party libraries

- Flutter SDK and Material widgets — application UI.
- `firebase_core` — Firebase initialization.
- `firebase_auth` — email/password accounts.
- `cloud_firestore` — Firestore client.
- `shared_preferences` — local per-user cache and queue.
- `flutter_riverpod` — package present in the project; feature state remains screen-managed.
- `go_router` — navigation.
- `image_picker` — selecting a journal photo.
- `flutter_test` — widget and unit tests.

## 7. Testing

Run `flutter test` from the project root. Run Firebase security smoke tests with Android Studio’s bundled JDK 25+:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
npx -y firebase-tools@latest emulators:exec --project=tripnest-esoft-2026 --only auth,firestore "node tool/firebase_emulator_smoke_test.mjs"
```

| Case | Expected result | Current result |
|---|---|---|
| Save and reload a trip containing dates | Stable ID and DateTime return from local cache | Passed |
| Edit then delete while offline | Queue keeps only the latest operation | Passed |
| Save a budget | Budget returns locally and an upsert is queued | Passed |
| Render the dashboard | Main dashboard labels are visible | Passed |
| Firebase Auth emulator sign-up | Test account receives a UID and token | Passed |
| Firestore access | Owner create/update allowed; anonymous write, invalid update, and cross-user read denied | Passed |
| Journal metadata sync without Firebase Storage | Owner can sync journal fields with `image: null`; a local file path is rejected by unchanged rules | Passed |
| Live Firestore rules deployment | Rules compile and deploy to the named Enterprise database | Passed |

## 8. Issues and fixes

- **Expense dialog controller disposed during route animation:** moved controllers into dialog-owned state so their lifetime matches the dialog.
- **Offline queue failed to encode DateTime data:** added an ISO date encoder and covered it with a storage test.
- **Data disappeared after leaving a screen:** feature screens now load and persist records and budgets locally.
- **User data could mix between accounts:** local caches and queue keys are now scoped to the signed-in UID; Firestore rules enforce UID ownership.

## 9. Evidence and submission links

- **Source repository:** [Add public repository link]
- **Release APK:** [Add public Google Drive view link]
- **Presentation:** [Add public Google Drive view link]
- **Demonstration video:** [Add share link]
- **Screenshots / wireframes:** [Add final app screenshots]

These items still need final app screenshots, correct release signing, and publication/hosting.

## 10. References

- Flutter documentation: https://docs.flutter.dev/
- Firebase for Flutter: https://firebase.google.com/docs/flutter/setup
- Firebase Authentication: https://firebase.google.com/docs/auth
- Cloud Firestore: https://firebase.google.com/docs/firestore
- Shared Preferences package: https://pub.dev/packages/shared_preferences
- Riverpod documentation: https://riverpod.dev/
- Image Picker package: https://pub.dev/packages/image_picker
