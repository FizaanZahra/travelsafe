import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Firebase settings. Values are NOT written in code.
/// They come from a file passed at run/build time:
///
///   flutter run --dart-define-from-file=firebase.env.json
///
/// Copy firebase.env.example.json to firebase.env.json and fill it with the
/// values from Firebase Console -> Project settings -> Your apps.
class FirebaseConfig {
  FirebaseConfig._();

  static const String projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String measurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  static const String androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const String androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const String webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const String webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');

  static String get _apiKey => kIsWeb ? webApiKey : androidApiKey;
  static String get _appId => kIsWeb ? webAppId : androidAppId;

  /// True when the keys for the current platform are present.
  static bool get isConfigured =>
      projectId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty;

  static FirebaseOptions get currentPlatform {
    if (!isConfigured) {
      throw StateError(
        'Firebase is not configured. Copy firebase.env.example.json to '
        'firebase.env.json and fill it. See docs/FIREBASE_SETUP.md.',
      );
    }

    return FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      authDomain: authDomain.isEmpty ? null : authDomain,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      measurementId: measurementId.isEmpty ? null : measurementId,
    );
  }
}
