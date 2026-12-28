# Firebase Setup (one time)

TravelSafe uses **Firebase Authentication** (email + password) and
**Cloud Firestore** (database). You need a Google account. The free plan
(Spark) is enough to start.

The app reads its Firebase keys from `firebase.env.json` (not in git).
Until that file has real values, the app runs in **demo mode** with sample
data and does not save anything.

## Step 1 – Create the Firebase project

1. Open https://console.firebase.google.com/
2. Click **Add project**. Name it `travelsafe` (or your own name).
3. Google Analytics is optional. You can turn it off.

## Step 2 – Add the Android app

1. In the project, click the Android icon (**Add app**).
2. Android package name: `com.travelsafe.app` (must match exactly).
3. Nickname: `TravelSafe Android`.
4. Click **Register app**.
5. On the **Add Firebase SDK** page, download `google-services.json` and put
   it in `android/app/google-services.json` (next to `build.gradle.kts`).
   The file is ignored by git.
6. You do **not** need to edit any Gradle file. The Google services plugin
   is already added to `android/settings.gradle.kts` and
   `android/app/build.gradle.kts`. You also do **not** need the Firebase BoM
   or the `firebase-analytics` dependency: the Flutter packages
   (`firebase_core`, `firebase_auth`, `cloud_firestore`) already include the
   Android Firebase SDKs.
7. Click **Continue** to finish.

> If `android/app/google-services.json` is missing, the Android build stops
> with the error "File google-services.json is missing". Download it and
> place it at that path.

## Step 3 – Add the Web app (for Chrome testing)

1. Click the Web icon (`</>`).
2. Nickname: `TravelSafe Web`. Click **Register app**.
3. Keep the page open. You will copy these values in Step 6.

## Step 4 – Turn on Email/Password login

1. Left menu: **Build → Authentication → Get started**.
2. **Sign-in method** tab → **Email/Password** → toggle **Enable** → **Save**.

## Step 5 – Create the Firestore database

1. Left menu: **Build → Firestore Database → Create database**.
2. Choose **Production mode** (rules must be closed by default).
3. Choose a location near you and click **Enable**.

### Publish the security rules

1. In Firestore, open the **Rules** tab.
2. Delete the default rules and paste the full contents of
   [`firestore.rules`](../firestore.rules) from the project root.
3. Click **Publish**.

These rules allow a logged-in user to read and write only their own data.
Volunteers list (name only) is readable by logged-in users.

## Step 6 – Fill `firebase.env.json`

In the project root (next to `pubspec.yaml`):

```bash
cp firebase.env.example.json firebase.env.json
```

Open **Project settings** (gear icon) → **General** → scroll to **Your apps**
→ **SDK setup and configuration** → **Config**.

Fill the file like this:

```json
{
  "FIREBASE_PROJECT_ID": "travelsafe-12345",
  "FIREBASE_MESSAGING_SENDER_ID": "123456789012",
  "FIREBASE_AUTH_DOMAIN": "travelsafe-12345.firebaseapp.com",
  "FIREBASE_STORAGE_BUCKET": "travelsafe-12345.firebasestorage.app",
  "FIREBASE_MEASUREMENT_ID": "G-XXXXXXXXXX",
  "FIREBASE_ANDROID_API_KEY": "AIza...android...",
  "FIREBASE_ANDROID_APP_ID": "1:123456789012:android:abc123",
  "FIREBASE_WEB_API_KEY": "AIza...web...",
  "FIREBASE_WEB_APP_ID": "1:123456789012:web:def456"
}
```

- Android values come from the Android app config (Step 2).
- Web values come from the Web app config (Step 3).
- `FIREBASE_MEASUREMENT_ID` is optional (Google Analytics).

`firebase.env.json` is ignored by git. Never commit it.

## Step 7 – Run with Firebase

```bash
# In Chrome
flutter run -d chrome --dart-define-from-file=firebase.env.json

# On an Android phone or emulator
flutter run --dart-define-from-file=firebase.env.json
```

If the keys are missing or wrong, the app prints "Firebase did not start"
and runs in demo mode. It does not crash.

## Step 8 – Check it works

1. Create an account in the app.
2. Firebase Console → **Authentication → Users**: you see the new user.
3. Firestore → **Data**: you see `users/{uid}`.
4. Add a guardian and start an SOS in the app.
5. Firestore: `guardians`, `emergencies`, `trackingSessions`,
   `notifications` get new documents.
6. Characters on the FORBIDDEN_INLINE_PLACEHOLDER_0 level will not be processed by the response generator.

## Firestore collections used by the app

`users`, `guardians`, `journeys`, `emergencies`, `notifications`,
`evidence`, `trackingSessions`, `volunteers`.

## Common problems

| Problem | Fix |
|---------|-----|
| "Email login is not enabled in Firebase yet" | Do Step 4 again. |
| "You do not have access to this data. Check the Firestore rules." | Publish `firestore.rules` again (Step 5). |
| App runs in demo mode | `firebase.env.json` is missing, or wrong keys for this platform, or you did not pass `--dart-define-from-file`. |
| "No internet connection" | Check the phone's internet. |

## What Firebase does NOT do here yet

- No SMS or push notifications are sent to guardians. Alerts are saved as
  documents in Firestore.
- No police or control room connection.
- Location is not read from the phone GPS yet (the map screen shows a demo
  location).
- Real audio/video recording is not uploaded. The recording screen saves
  the length and title only.
