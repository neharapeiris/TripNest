# Firestore Security Model

## Account boundary

Each account's data is stored beneath `users/{uid}`. Clients must be signed in, and rules compare the Firebase Authentication UID with the path UID. No public data access is required by the app.

## Collections

| Path | Fields | Constraints |
|---|---|---|
| `users/{uid}/trips/{id}` | id, title, destination, startDate, endDate, travellers, notes | Dates are ISO strings; title <=120 chars; destination <=160; travellers 1–50; notes <=2,000. |
| `users/{uid}/expenses/{id}` | id, title, amount, category, date | Amount >0 and <=1,000,000,000; category is Food, Transport, Accommodation, Shopping, Activities, or Other. |
| `users/{uid}/packing/{id}` | id, name, category, done | Category is Essentials, Clothing, Toiletries, Electronics, or Documents; done is boolean. |
| `users/{uid}/journal/{id}` | id, title, location, description, date, image | Description <=5,000 chars; `image` is null in Firestore because photos remain on the device. |
| `users/{uid}/settings/budget` | id, amount | amount >0 and <=1,000,000,000,000. |

The UI reads each user's collection without filters or ordering. Writes use the stable document ID assigned by the local store. Dates are ISO strings in Firestore and become DateTime values when loaded into the local cache.

## Journal photos

Journal photos are copied into the app's private documents directory under `journal_photos/`. The local journal record retains that device-local file path. Firestore receives `image: null`, so journal text and metadata sync across a user's devices while photos remain on the device where they were added. No Firebase Storage bucket, SDK, or rules are used.

## Adversarial emulator checks

The Firebase Auth and Firestore emulator smoke test passed:

| Attack or operation | Expected | Observed |
|---|---|---|
| Unauthenticated Firestore create | Deny | Denied |
| Owner Firestore create and update with valid fields | Allow | Allowed |
| Update a trip with a title longer than 120 characters | Deny | Denied |
| Different user reads another user's trip | Deny | Denied |
| Owner writes journal metadata with no photo in Firestore | Allow | Allowed |
| Local device file path is submitted as a Firestore photo value | Deny | Denied |

The deployed Firestore rules compiled successfully and are active on the named Enterprise database. The Firestore rules file is unchanged by the local-photo implementation.

## Review status

I've set up prototype Security Rules to keep the data in Firestore safe. They are designed for authenticated per-user document paths with constrained schemas. Review and verify them before broadly sharing your app.
