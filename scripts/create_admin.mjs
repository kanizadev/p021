/**
 * Creates Firebase Auth user + admins/{uid} document.
 * Run: node scripts/create_admin.mjs
 * Requires: firebase login (or GOOGLE_APPLICATION_CREDENTIALS service account)
 */
import { initializeApp, applicationDefault, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { readFileSync, existsSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const PROJECT_ID = 'nfc-attendance-4066f';
const EMAIL = 'admin@mail.com';
const PASSWORD = 'admin1234';
const ROLE = 'admin';

function initApp() {
  const serviceAccountPath = join(__dirname, 'serviceAccountKey.json');
  if (existsSync(serviceAccountPath)) {
    const serviceAccount = JSON.parse(readFileSync(serviceAccountPath, 'utf8'));
    initializeApp({
      credential: cert(serviceAccount),
      projectId: PROJECT_ID,
    });
    return;
  }
  initializeApp({
    credential: applicationDefault(),
    projectId: PROJECT_ID,
  });
}

async function main() {
  initApp();
  const auth = getAuth();
  const db = getFirestore();

  let user;
  try {
    user = await auth.createUser({
      email: EMAIL,
      password: PASSWORD,
      emailVerified: true,
    });
    console.log('Created Auth user:', user.uid);
  } catch (e) {
    if (e.code === 'auth/email-already-exists') {
      user = await auth.getUserByEmail(EMAIL);
      await auth.updateUser(user.uid, { password: PASSWORD });
      console.log('Auth user already exists, password updated:', user.uid);
    } else {
      throw e;
    }
  }

  await db.collection('admins').doc(user.uid).set(
    { email: EMAIL, role: ROLE },
    { merge: true },
  );
  console.log('Firestore admins document written.');
  console.log('\nAdmin ready to sign in:');
  console.log('  Email:   ', EMAIL);
  console.log('  Password:', PASSWORD);
  console.log('  UID:     ', user.uid);
}

main().catch((err) => {
  console.error('Failed:', err.message || err);
  if (err.message?.includes('Could not load the default credentials')) {
    console.error('\nFix: Download service account key from Firebase Console →');
    console.error('Project Settings → Service accounts → Generate new private key');
    console.error('Save as: scripts/serviceAccountKey.json');
    console.error('Then run: node scripts/create_admin.mjs');
  }
  process.exit(1);
});
