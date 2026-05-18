import { readFileSync } from 'fs';
import { homedir } from 'os';
import { join } from 'path';

const PROJECT_ID = 'nfc-attendance-4066f';
const EMAIL = 'admin@mail.com';
const PASSWORD = 'admin1234';
const ROLE = 'admin';
const CLIENT_ID =
  '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com';
const CLIENT_SECRET = 'j9iVZfS8kkCEFUPaAeJV0sAi';

async function getAccessToken() {
  const config = JSON.parse(
    readFileSync(join(homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'),
  );
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      client_id: CLIENT_ID,
      client_secret: CLIENT_SECRET,
      refresh_token: config.tokens.refresh_token,
      grant_type: 'refresh_token',
    }),
  });
  const data = await res.json();
  if (!data.access_token) throw new Error(JSON.stringify(data));
  return data.access_token;
}

async function createUser(token) {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts`;
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      email: EMAIL,
      password: PASSWORD,
      emailVerified: true,
    }),
  });
  const text = await res.text();
  let data;
  try {
    data = JSON.parse(text);
  } catch {
    throw new Error(`Create user HTTP ${res.status}: ${text.slice(0, 300)}`);
  }
  if (res.ok) {
    return data.localId || data.name?.split('/').pop();
  }
  if (data.error?.message?.includes('EMAIL_EXISTS')) {
    return lookupAndResetPassword(token);
  }
  throw new Error(data.error?.message || text);
}

async function lookupAndResetPassword(token) {
  const res = await fetch(
    `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:query`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ email: EMAIL }),
    },
  );
  const data = await res.json();
  const user = data.users?.[0];
  if (!user) throw new Error('User exists but not found');
  const uid = user.localId;
  await fetch(
    `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts/${uid}?updateMask=password`,
    {
      method: 'PATCH',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ password: PASSWORD }),
    },
  );
  console.log('Existing user found, password set.');
  return uid;
}

async function writeAdminDoc(token, uid) {
  const res = await fetch(
    `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/admins?documentId=${uid}`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        fields: {
          email: { stringValue: EMAIL },
          role: { stringValue: ROLE },
        },
      }),
    },
  );
  if (res.ok || res.status === 409) return;
  throw new Error(`Firestore: ${res.status} ${await res.text()}`);
}

const token = await getAccessToken();
const uid = await createUser(token);
await writeAdminDoc(token, uid);

console.log('\nSUCCESS - Admin account ready');
console.log('  Email:   ', EMAIL);
console.log('  Password:', PASSWORD);
console.log('  Role:    ', ROLE);
console.log('  UID:     ', uid);
