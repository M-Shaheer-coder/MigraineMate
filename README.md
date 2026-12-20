# MigraineMate — Aurora Wellness

A Flutter Android + Web starter implementation for a migraine wellness tracker.

## Included
- Aurora animated UI, floating particles, glass-style cards and page transitions
- Firebase email/password authentication and user profiles
- Firestore migraine episode, trigger, medication and reminder records
- Dashboard, diary, history, analytics, medication, AI assistant, comfort mode, settings and reports
- PDF report export/share
- Gemini integration through a Firebase Cloud Function (API key stays server-side)

## Important setup
This repository intentionally does **not** contain Firebase credentials or a Gemini API key.

### 1. Install prerequisites
Install Flutter stable, Android Studio (Android SDK), Chrome and Node.js LTS.
Check:
```powershell
flutter doctor
```

### 2. Create Firebase project
Create a Firebase project in the Firebase Console. Enable:
- Authentication → Sign-in method → Email/Password
- Firestore Database

For the existing project, use your existing Firebase project ID `migrane-mate`; do not create a duplicate unless you want a separate environment.

### 3. Configure FlutterFire
From this project folder:
```powershell
dart pub global activate flutterfire_cli
flutterfire configure --project=migrane-mate
```
Select Android and Web (and any other platforms you need). This generates `lib/firebase_options.dart`.
If your Firebase project ID differs, replace the project ID in the command.

### 4. Firestore security rules
In Firebase Console → Firestore Database → Rules, publish:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```
These rules isolate each user's data. Do not use open test rules for health records.

### 5. Install and run
```powershell
flutter pub get
flutter run -d chrome
```
For Android, start an emulator or connect a phone with USB debugging, then:
```powershell
flutter devices
flutter run -d <device-id>
```

### 6. Gemini AI (secure deployment)
The app calls a Firebase callable function named `askGemini`. Deploy the function in `functions/`:
```powershell
cd functions
npm install
firebase login
firebase use migrane-mate
firebase functions:secrets:set GEMINI_API_KEY
```
Paste your Gemini API key when prompted, then:
```powershell
firebase deploy --only functions
```
The function is deployed to a supported Firebase region configured in `functions/index.js`. The Firebase project may require the Blaze plan for Cloud Functions. If billing is not enabled, the rest of the app works and the AI screen explains that setup is required.
Never put a Gemini API key in Flutter source code.

### 7. Android notification permission
This starter stores reminder schedules in Firestore. Actual scheduled local notifications require platform-specific permission and scheduling setup; this is listed as a next implementation step in `docs/ROADMAP.md`. Do not treat stored reminders as notifications already scheduled.

## Data model
All private data is stored under:
`users/{uid}/episodes`, `users/{uid}/medications`, `users/{uid}/reminders`.
Each document includes a created timestamp.

## Health and safety
MigraineMate is a tracking and educational wellness tool, not a diagnostic device. AI responses are educational only and should not replace a clinician. Emergency action opens the phone dialer with a user-saved number; it does not dispatch emergency services.

## First run
After FlutterFire configuration, open the app, create an account, then add a migraine episode from the Diary tab. The dashboard and analytics populate from that user's Firestore records.
