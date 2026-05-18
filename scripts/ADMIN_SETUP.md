# Create Admin Account

**Credentials:**
- Email: `admin@mail.com`
- Password: `admin1234`
- Role: `admin`

## Step 1: Enable Firebase Authentication (one-time)

Firebase Auth is not activated yet on project `nfc-attendance-4066f`.

1. Open: https://console.firebase.google.com/project/nfc-attendance-4066f/authentication
2. Click **Get started**
3. Open **Sign-in method** tab
4. Enable **Email/Password** → Save

## Step 2: Run the create script

```powershell
cd p021\scripts
powershell -ExecutionPolicy Bypass -File create_admin_after_auth_enabled.ps1
```

This creates:
- Firebase Auth user `admin@mail.com`
- Firestore document `admins/{uid}` with `email` and `role: admin`

## Step 3: Sign in to the app

Use the login screen with the credentials above.

## Alternative (service account)

1. Firebase Console → Project Settings → Service accounts → **Generate new private key**
2. Save as `scripts/serviceAccountKey.json`
3. Run: `node scripts/create_admin.mjs`
