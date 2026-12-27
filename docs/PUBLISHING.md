# Publishing TravelSafe on Google Play (Android)

Follow these steps when the app is ready for real users.

## 1. Before you build a release

- Set the version in `pubspec.yaml` (for example `1.0.0+1`). Increase the
  number after `+` for every new upload.
- App id is already `com.travelsafe.app`. Do not use `com.example...`.
- Change the app name and icon if you want a brand icon
  (`android/app/src/main/res/mipmap-*/ic_launcher.png`).
- Complete Firebase setup (`docs/FIREBASE_SETUP.md`) and publish
  `firestore.rules`.
- Write a privacy policy. You can host it on GitHub Pages or a free site.
  The app stores account details, guardians, journeys and emergency data.
- The Play Store **Data safety** form must match what the app really does.
  Do not write that police or SMS alerts are sent, because they are not.

## 2. Fix the Android build tools (once)

Run `flutter doctor` and fix Android issues:

1. Install **Android SDK Command-line Tools** from Android Studio:
   Settings → Languages & Frameworks → Android SDK → SDK Tools →
   check "Android SDK Command-line Tools (latest)" → Apply.
2. Accept the licenses:

```bash
flutter doctor --android-licenses
```

3. `flutter doctor` should show Android toolchain with no errors.

## 3. Create your upload key (once)

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Keep `upload-keystore.jks` and its passwords safe. Never commit them.

Create `android/key.properties` (already ignored by git):

```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=C:/path/to/upload-keystore.jks
```

In `android/app/build.gradle.kts`, load the file before `android {`:

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

Then inside `android {` add `signingConfigs` and use it in `buildTypes`:

```kotlin
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
```

## 4. Build the release bundle

```bash
flutter build appbundle --release --dart-define-from-file=firebase.env.json
```

Output: `build/app/outputs/bundle/release/app-release.aab`.

Test the release first on a phone:

```bash
flutter build apk --release --dart-define-from-file=firebase.env.json
```

## 5. Publish on Google Play

1. Create a Google Play Console account (one-time fee).
2. **Create app**: name TravelSafe, app, free.
3. Fill **App content**: privacy policy, data safety, content rating.
4. Fill **Store listing**: short and full description, screenshots
   (at least 2 phone screenshots), feature image.
5. **Testing → Internal testing**: upload the `.aab`, add your testers,
   install from the link and test every screen.
6. After testing, promote to **Production** and submit for review.

## 6. After publishing

- Every change: test on a real phone, increase the version number, build a
  new `.aab`, upload it.
- Keep Firebase rules closed. Test with two accounts to confirm users
  cannot see each other's data.
- Do not add features to the store description until they are real
  (for example SMS alerts, police alerts, live map).
