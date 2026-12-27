import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/config/firebase_config.dart';
import 'core/services/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var useFirebase = false;
  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.currentPlatform);
      useFirebase = true;
    } catch (error) {
      debugPrint('Firebase did not start. Running in demo mode. $error');
    }
  }

  initializeBackend(useFirebase: useFirebase);
  runApp(const TravelSafeApp());
}
