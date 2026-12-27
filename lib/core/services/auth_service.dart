import '../../models/user.dart';
import '../mock/mock_user.dart';

/// Contract for authentication.
/// The real API implementation replaces MockAuthService in Phase 6.
/// The UI does not change when the implementation changes.
abstract class AuthService {
  Future<AppUser> login({
    required String email,
    required String password,
  });

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> logout();
}

/// Temporary implementation that accepts any valid input.
class MockAuthService implements AuthService {
  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return mockUser;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return AppUser(
      id: 'u-new',
      fullName: fullName,
      email: email,
      phone: phone,
    );
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
