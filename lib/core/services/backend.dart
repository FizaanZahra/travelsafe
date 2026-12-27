import '../../models/emergency_alert.dart';
import '../../models/evidence_item.dart';
import '../../models/guardian.dart';
import '../../models/journey.dart';
import '../../models/user.dart';
import '../../models/volunteer.dart';

/// Error with a short message that the UI can show to the user.
class BackendException implements Exception {
  final String message;

  const BackendException(this.message);

  @override
  String toString() => message;
}

/// All data operations the app needs.
/// [FirebaseBackend] is used in the real app.
/// [MockBackend] is used only when Firebase is not configured (demo mode).
abstract class TravelSafeBackend {
  /// True when data is stored in memory and not saved anywhere.
  bool get isDemoMode;

  // Authentication
  Future<AppUser> login({required String email, required String password});

  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> logout();

  Future<AppUser?> getCurrentUser();

  // Guardians
  Future<List<Guardian>> getGuardians();

  Future<void> addGuardian({
    required String name,
    required String relation,
    required String phone,
  });

  Future<void> removeGuardian(String id);

  // Journeys and safety timer
  Future<Journey> startJourney({
    required String from,
    required String to,
    required int timerMinutes,
  });

  Future<List<Journey>> getJourneys();

  Future<Journey?> getActiveJourney();

  Future<void> reachSafe(String journeyId);

  Future<void> markJourneyAlert(String journeyId);

  // Emergencies (SOS and Silent Protection)
  Future<EmergencyAlert> startEmergency({required String type});

  Future<EmergencyAlert?> getLatestEmergency();

  Future<void> closeEmergency(String emergencyId, {required bool cancelled});

  // Evidence vault
  Future<List<EvidenceItem>> getEvidence();

  Future<void> saveEvidence({
    required String title,
    required String type,
    required int durationSeconds,
    String? emergencyId,
  });

  Future<void> deleteEvidence(String id);

  // Volunteers and location sharing
  Future<List<NearbyVolunteer>> getNearbyVolunteers();

  Future<bool> getVolunteerAvailability();

  Future<void> setVolunteerAvailability(bool available);

  Future<bool> getLocationSharing();

  Future<void> setLocationSharing(bool sharing);
}
