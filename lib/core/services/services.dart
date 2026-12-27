import 'backend.dart';
import 'firebase_backend.dart';
import 'mock_backend.dart';

/// The one backend used by all screens.
/// main.dart decides which one: Firebase when configured, demo otherwise.
late TravelSafeBackend backend;

void initializeBackend({required bool useFirebase}) {
  backend = useFirebase ? FirebaseBackend() : MockBackend();
}
