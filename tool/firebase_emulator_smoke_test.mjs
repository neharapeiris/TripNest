const projectId = 'tripnest-esoft-2026';
const databaseId = 'tripnest';
const authBase = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const firestoreBase = `http://127.0.0.1:8080/v1/projects/${projectId}/databases/${databaseId}/documents`;

async function signUp(email) {
  const response = await fetch(`${authBase}/accounts:signUp?key=fake-api-key`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password: 'TripNest123!', returnSecureToken: true }),
  });
  const body = await response.json();
  if (!response.ok) throw new Error(`Auth emulator sign-up failed: ${JSON.stringify(body)}`);
  return body;
}

function tripFields(title = 'Colombo to Kandy') {
  return {
    id: { stringValue: 'trip-1' },
    title: { stringValue: title },
    destination: { stringValue: 'Kandy, Sri Lanka' },
    startDate: { stringValue: '2027-01-12T00:00:00.000' },
    endDate: { stringValue: '2027-01-18T00:00:00.000' },
    travellers: { integerValue: '2' },
    notes: { stringValue: '' },
  };
}

function journalFields(image = null) {
  return {
    id: { stringValue: 'journal-1' },
    title: { stringValue: 'Sunset' },
    location: { stringValue: 'Galle' },
    description: { stringValue: 'A travel memory' },
    date: { stringValue: '2027-01-12T00:00:00.000' },
    image: image === null ? { nullValue: null } : { stringValue: image },
  };
}

async function firestoreRequest(method, path, token, fields) {
  return fetch(`${firestoreBase}/${path}`, {
    method,
    headers: {
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(fields ? { 'Content-Type': 'application/json' } : {}),
    },
    ...(fields ? { body: JSON.stringify({ fields }) } : {}),
  });
}

async function assertAllowed(response, label) {
  if (!response.ok) {
    throw new Error(`${label} should succeed, got ${response.status}: ${await response.text()}`);
  }
}

async function assertDenied(response, label) {
  if (response.ok) throw new Error(`${label} unexpectedly succeeded`);
}

const userA = await signUp('tripnest-a@example.test');
const userB = await signUp('tripnest-b@example.test');

const unauthenticatedWrite = await firestoreRequest(
  'POST',
  `users/${userA.localId}/trips?documentId=trip-1`,
  null,
  tripFields(),
);
await assertDenied(unauthenticatedWrite, 'Unauthenticated Firestore write');

const createTrip = await firestoreRequest(
  'POST',
  `users/${userA.localId}/trips?documentId=trip-1`,
  userA.idToken,
  tripFields(),
);
await assertAllowed(createTrip, 'Owner Firestore create');

const updateTrip = await firestoreRequest(
  'PATCH',
  `users/${userA.localId}/trips/trip-1`,
  userA.idToken,
  tripFields('Colombo to Ella'),
);
await assertAllowed(updateTrip, 'Owner Firestore update');

const invalidUpdate = await firestoreRequest(
  'PATCH',
  `users/${userA.localId}/trips/trip-1`,
  userA.idToken,
  tripFields('x'.repeat(121)),
);
await assertDenied(invalidUpdate, 'Invalid Firestore update');

const crossUserRead = await firestoreRequest(
  'GET',
  `users/${userA.localId}/trips/trip-1`,
  userB.idToken,
);
await assertDenied(crossUserRead, 'Cross-user Firestore read');

const journalWrite = await firestoreRequest(
  'POST',
  `users/${userA.localId}/journal?documentId=journal-1`,
  userA.idToken,
  journalFields(),
);
await assertAllowed(journalWrite, 'Owner journal write without Cloud Storage');

const invalidJournalImage = await firestoreRequest(
  'PATCH',
  `users/${userA.localId}/journal/journal-1`,
  userA.idToken,
  journalFields('C:/private/journal-photo.jpg'),
);
await assertDenied(invalidJournalImage, 'Local photo path in Firestore');

console.log('Firebase Emulator Smoke Test passed: Auth sign-up, Firestore owner writes, access rules, and journal write without Cloud Storage.');
