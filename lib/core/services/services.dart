import 'auth_service.dart';

/// Single place to swap mock services with real API services.
/// Backend lead owns this file.
final AuthService authService = MockAuthService();
