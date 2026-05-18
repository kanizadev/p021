/**
 * Enables Email/Password auth and creates admin user using Firebase CLI credentials.
 */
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

function loadRefreshToken() {
  const configPath = join(homedir(), '.config', 'configstore', 'firebase-tools.json');
  const config = JSON.parse(readFileSync(configPath, 'utf8'));
  const tokens = config.tokens;
  if (!tokens?.refresh_token) {
    throw new Error('Run: npx firebase-tools@latest login');
  }
  return tokens.refresh_token;
}

async function getAccessToken(refreshToken) {
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      client_id: CLIENT_ID,
      client_secret: CLIENT_SECRET,
      refresh_token: refreshToken,
      grant_type: 'refresh_token',
    }),
  });
  const data = await res.json();
  if (!data.access_token) {
    throw new Error(`Token error: ${JSON.stringify(data)}`);
  }
  return data.access_token;
}

async function parseJsonSafe(res) {
  const text = await res.text();
  try {
    return JSON.parse(text);
  } catch {
    throw new Error(`HTTP ${res.status}: ${text.slice(0, 200)}`);
  }
}

async function enableApis(accessToken) {
  for (const api of [
    'identitytoolkit.googleapis.com',
    'firebase.googleapis.com',
  ]) {
    const url = `https://serviceusage.googleapis.com/v1/projects/${PROJECT_ID}/services/${api}:enable`;
    const res = await fetch(url, {
      method: 'POST',
      headers: { Authorization: `Bearer ${accessToken}` },
    });
    if (res.ok) {
      console.log(`Enabled API: ${api}`);
    } else {
      const body = await parseJsonSafe(res);
      console.warn(`API ${api}:`, body.error?.message || res.status);
    }
  }
}

async function initializeIdentityPlatform(accessToken) {
  const url = `https://identitytoolkit.googleapis.com/v2/projects/${PROJECT_ID}/identityPlatform:initialize`;
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: '{}',
  });
  if (res.ok) {
    console.log('Identity Platform initialized.');
    return;
  }
  const body = await parseJsonSafe(res);
  if (body.error?.message?.includes('ALREADY_EXISTS')) {
    console.log('Identity Platform already initialized.');
    return;
  }
  console.warn('Initialize warning:', body.error?.message || body);
}

async function enableEmailPassword(accessToken) {
  await enableApis(accessToken);
  await initializeIdentityPlatform(accessToken);

  const url = `https://identitytoolkit.googleapis.com/v2/projects/${PROJECT_ID}/config?updateMask=signIn.email.enabled,signIn.email.passwordRequired`;
  const res = await fetch(url, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      signIn: {
        email: { enabled: true, passwordRequired: true },
      },
    }),
  });
  if (!res.ok) {
    const body = await parseJsonSafe(res);
    throw new Error(
      `Enable email auth failed (${res.status}): ${body.error?.message || JSON.stringify(body)}`,
    );
  }
  console.log('Email/Password sign-in enabled.');
}

async function createAuthUser(accessToken) {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts`;
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      email: EMAIL,
      password: PASSWORD,
      emailVerified: true,
    }),
  });

  if (res.ok) {
    const data = await res.json();
    return data.localId || data.name?.split('/').pop();
  }

  const err = await parseJsonSafe(res);
  if (err.error?.message?.includes('EMAIL_EXISTS') || res.status === 409) {
    console.log('Auth user exists — looking up UID...');
    return lookupUserByEmail(accessToken);
  }
  throw new Error(`Create user failed: ${JSON.stringify(err)}`);
}

async function lookupUserByEmail(accessToken) {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:query`;
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email: EMAIL }),
  });
  const data = await res.json();
  const user = data.users?.[0];
  if (!user) throw new Error('User exists but could not be found');
  const uid = user.localId || user.name?.split('/').pop();

  // Reset password
  await fetch(
    `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts/${uid}?updateMask=password`,
    {
      method: 'PATCH',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ password: PASSWORD }),
    },
  );
  console.log('Password updated for existing user.');
  return uid;
}

async function writeAdminDoc(accessToken, uid) {
  const url = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/admins?documentId=${uid}`;
  const res = await fetch(url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      fields: {
        email: { stringValue: EMAIL },
        role: { stringValue: ROLE },
      },
    }),
  });

  if (res.ok) {
    console.log('Firestore admins document created.');
    return;
  }
  if (res.status === 409) {
    console.log('Firestore admins document already exists.');
    return;
  }
  const text = await res.text();
  throw new Error(`Firestore write failed (${res.status}): ${text}`);
}

async function main() {
  const refreshToken = loadRefreshToken();
  const accessToken = await getAccessToken(refreshToken);

  await enableEmailPassword(accessToken);
  const uid = await createAuthUser(accessToken);
  await writeAdminDoc(accessToken, uid);

  console.log('\n✓ Admin account ready');
  console.log('  Email:   ', EMAIL);
  console.log('  Password:', PASSWORD);
  console.log('  Role:    ', ROLE);
  console.log('  UID:     ', uid);
}

main().catch((e) => {
  console.error(e.message || e);
  process.exit(1);
});
