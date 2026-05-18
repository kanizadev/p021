# 🌿 P021 Attendance

A beautiful, modern attendance app built with Flutter featuring a stunning **sage green** color scheme, **glassmorphism** design, and **NFC + QR** check-in — powered by Firebase.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Android%20%7C%20iOS-3DDC84?style=for-the-badge&logo=android&logoColor=white)

## ✨ Features

### 🎨 Design
- **Sage Green Theme**: Calming, nature-inspired palette across every screen
- **Glassmorphism UI**: Frosted glass cards with backdrop blur and soft borders
- **Eco Gradient Background**: Animated particles and ambient sage glow orbs
- **Premium Shadows**: Depth and colored glow on buttons and action tiles
- **Smooth Animations**: Fade, slide, and shimmer transitions via `flutter_animate`
- **Responsive Layout**: Scrollable home grid, centered NFC scan, no overflow issues

### 📲 Attendance
- **NFC Check-in**: Tap NFC cards to record attendance instantly
- **QR Check-in**: Scan printed ID cards with the device camera
- **On-site Registration**: Register unknown cards and check in in one flow
- **Attendance Sessions**: Create and activate named sessions (e.g. *Morning Shift*)
- **Duplicate Scan Guard**: Blocks repeat scans within 30 seconds
- **Success Screen**: Instant confirmation with user details and scan type

### 👥 Management
- **User Profiles**: Full name, position, department, work field, phone, email
- **Printable ID Cards**: Generate QR codes — print, share, or upload to cloud
- **Analytics Dashboard**: Total users, today’s count, 7-day attendance chart
- **Attendance Records**: Filter by NFC/QR, date, and search by name
- **CSV Export**: Download attendance data for reporting
- **Admin Sign-in**: Secure access with Firebase Authentication

### 🎯 Technical Highlights
- Clean architecture with **Riverpod** state management
- **go_router** for declarative navigation
- **Cloud Firestore** + **Firebase Storage** for sync and ID card images
- Mathematical scan pipeline with NFC UID and QR payload parsing
- Platform-aware UI (hardware scanning on mobile, admin tools on web/desktop)
- Production-ready release APK builds

## 📱 Screenshots

<!-- Replace the URL below with your GitHub raw image link after uploading -->
<img src="https://raw.githubusercontent.com/kanizadev/p021/main/assets/readme/home.png" height="446" width="243" alt="P021 Attendance Home Screen" />

### Home Screen
- Branded sage header with session status
- NFC / QR mode selector
- Quick-action glass tiles for scan, users, and attendance

### NFC Scan Screen
- Centered pulsing NFC icon with glow
- Real-time “Waiting for card…” feedback

### Dashboard
- Stat cards and 7-day attendance bar chart
- Shortcuts to users, records, and CSV export

> **Tip:** Add more screenshots to `assets/readme/` (`home.png`, `nfc.png`, `dashboard.png`) and link them here.

## 🎨 Color Palette

| Element | Color | Hex Code |
|---------|-------|----------|
| Background Deep | Forest Black | `#0F1412` |
| Background Mid | Dark Sage | `#1A211E` |
| Background Light | Moss | `#28332E` |
| Primary Sage | Sage | `#9CAF88` |
| Sage Light | Soft Sage | `#B8C9A8` |
| Sage Dark | Deep Sage | `#6B7F5E` |
| Sage Deep | Forest | `#4A5D44` |
| Accent Cream | Cream | `#E8EDE4` |
| Glass Border | Frost Edge | `#45C5D4B8` |
| Text Primary | Off White | `#F2F5EF` |
| Success | Sage Green | `#9CAF88` |
| Error | Soft Red | `#E57373` |

Colors are defined in `lib/theme/colors.dart`.

## 💡 Usage Examples

### NFC check-in
```
1. Open app → Select "NFC Card" mode
2. Tap "Start NFC Scan"
3. Hold card near device → Attendance recorded ✓
```

### QR check-in
```
1. Select "QR ID Card" mode
2. Tap "Start QR Scan"
3. Point camera at printed ID card QR code
```

### New user (card not registered)
```
NFC tap → User not found → Register profile → Attendance recorded automatically
```

### Create a session
```
Settings → Enter session title → "Create & Activate" → Session shows as Live on home
```

### Export data
```
Dashboard → Export CSV → Choose date range → Share or save file
```

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) **3.11+** (Dart `^3.11.5`)
- [Firebase](https://firebase.google.com/) project with **Auth**, **Firestore**, and **Storage**
- **Android device** (recommended) for NFC and QR scanning

### Installation

```bash
git clone https://github.com/kanizadev/p021.git
cd p021
flutter pub get
```

### Firebase setup

```bash
dart pub global activate flutterfire_cli
flutterfire configure
firebase deploy --only firestore:rules,storage:rules
```

### Admin account

Follow [`scripts/ADMIN_SETUP.md`](scripts/ADMIN_SETUP.md) to enable Email/Password auth and create the first admin user.

### Run & build

```bash
# Run on connected Android device
flutter run

# Release APK
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## 📂 Project Structure

```
lib/
├── core/           # Constants, Firebase, scan utilities, services
├── features/       # auth, home, nfc, qr, users, dashboard, export, …
├── models/         # User, attendance, session, scan types
├── providers/      # Riverpod state
├── repositories/   # Firestore / Storage access
├── routes/         # go_router
├── shared/         # Glass widgets, backgrounds, ID card
└── theme/          # colors.dart, app_theme.dart, typography.dart
```

## 🖥️ Platform Support

| Platform | NFC | QR Scan | Admin UI |
|----------|:---:|:-------:|:--------:|
| Android  | ✅ | ✅ | ✅ |
| iOS      | ✅ | ✅ | ✅ |
| Web      | ❌ | ❌ | ✅ |
| Windows  | ❌ | ❌ | ✅ |

## 🛠️ Customization

### Changing colors
Edit `lib/theme/colors.dart`:

```dart
static const sage = Color(0xFF9CAF88);       // Primary accent
static const bgDark1 = Color(0xFF0F1412);   // Main background
static const buttonGradient = LinearGradient(
  colors: [sageDeep, sageDark, sageMuted, sage],
);
```

### App name & organization
Edit `lib/core/constants/app_constants.dart`:

```dart
static const appName = 'P021 Attendance';
static const tagline = 'Local NFC & QR attendance';
static const organization = 'P021';
```

### Duplicate scan cooldown
```dart
static const duplicateScanWindowSeconds = 30;
```

## 🐛 Troubleshooting

### Overflow / layout issues
- Home screen uses `CustomScrollView` with a flexible grid — content scrolls on small screens
- NFC scan content is wrapped in `Center` for horizontal alignment
- Long text uses `maxLines` and `TextOverflow.ellipsis`

### NFC not working
- Use a physical Android device with NFC enabled
- Ensure `android.permission.NFC` is granted (declared in `AndroidManifest.xml`)
- Web and desktop builds do not support hardware NFC

### Firebase / login errors
- Enable **Email/Password** in Firebase Console → Authentication
- Run the admin setup script (see `scripts/ADMIN_SETUP.md`)
- Confirm `google-services.json` and `firebase_options.dart` match your project

### Build failures
```bash
flutter clean
flutter pub get
flutter build apk --release
```

## 🔥 Firestore Collections

| Collection | Purpose |
|------------|---------|
| `users` | Attendee profiles, NFC UID, QR data |
| `attendance` | Check-in records with timestamp & scan type |
| `sessions` | Named attendance sessions |
| `admins` | Admin roles linked to Firebase Auth UIDs |

## ⭐ Show Your Support

Give a ⭐️ if you like this project!

## 📧 Contact

For questions or suggestions, please [open an issue](https://github.com/kanizadev/p021/issues) on GitHub.

---

Made with Flutter 💙 | Designed with Nature 🌿
