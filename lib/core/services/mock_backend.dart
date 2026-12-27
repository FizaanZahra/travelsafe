import '../../models/emergency_alert.dart';
import '../../models/evidence_item.dart';
import '../../models/guardian.dart';
import '../../models/journey.dart';
import '../../models/user.dart';
import '../../models/volunteer.dart';
import '../mock/mock_evidence.dart';
import '../mock/mock_guardians.dart';
import '../mock/mock_journey.dart';
import '../mock/mock_user.dart';
import '../mock/mock_volunteers.dart';
import 'backend.dart';

/// Demo backend. Data lives in memory only and is lost on app restart.
/// Use this only when Firebase is not configured.
class MockBackend implements TravelSafeBackend {
  MockBackend() {
    _guardians = List.of(mockGuardians);
    _journeys = [mockActiveJourney, ...mockJourneys];
    _evidence = List.of(mockEvidence);
  }

  AppUser? _currentUser;
  late List<Guardian> _guardians;
  late List<Journey> _journeys;
  late List<EvidenceItem> _evidence;
  final List<EmergencyAlert> _emergencies = [];
  bool _volunteerAvailable = false;
  bool _locationSharing = true;
  int _idCounter = 100;

  String _nextId(String prefix) => '$prefix${_idCounter++}';

  @override
  bool get isDemoMode => true;

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _currentUser = mockUser;
    _guardians = List.of(mockGuardians);
    return mockUser;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final user = AppUser(
      id: _nextId('u'),
      fullName: fullName,
      email: email.toLowerCase(),
      phone: phone,
    );
    _currentUser = user;
    _guardians = [];
    return user;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    return _currentUser ?? mockUser;
  }

  @override
  Future<List<Guardian>> getGuardians() async {
    return List.of(_guardians);
  }

  @override
  Future<void> addGuardian({
    required String name,
    required String relation,
    required String phone,
  }) async {
    _guardians.add(
      Guardian(
        id: _nextId('g'),
        name: name,
        relation: relation,
        phone: phone,
      ),
    );
  }

  @override
  Future<void> removeGuardian(String id) async {
    _guardians.removeWhere((guardian) => guardian.id == id);
  }

  @override
  Future<Journey> startJourney({
    required String from,
    required String to,
    required int timerMinutes,
  }) async {
    final journey = Journey(
      id: _nextId('j'),
      from: from,
      to: to,
      startedAt: DateTime.now(),
      timerMinutes: timerMinutes,
      status: 'active',
    );
    _journeys.insert(0, journey);
    return journey;
  }

  @override
  Future<List<Journey>> getJourneys() async {
    final list = List.of(_journeys);
    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return list;
  }

  @override
  Future<Journey?> getActiveJourney() async {
    for (final journey in _journeys) {
      if (journey.isActive) return journey;
    }
    return null;
  }

  @override
  Future<void> reachSafe(String journeyId) async {
    _replaceJourney(journeyId, 'ended_safely');
  }

  @override
  Future<void> markJourneyAlert(String journeyId) async {
    _replaceJourney(journeyId, 'alert_raised');
  }

  void _replaceJourney(String journeyId, String status) {
    final index = _journeys.indexWhere((journey) => journey.id == journeyId);
    if (index == -1) return;
    final old = _journeys[index];
    _journeys[index] = Journey(
      id: old.id,
      from: old.from,
      to: old.to,
      startedAt: old.startedAt,
      endedAt: DateTime.now(),
      timerMinutes: old.timerMinutes,
      status: status,
    );
  }

  @override
  Future<EmergencyAlert> startEmergency({required String type}) async {
    final alert = EmergencyAlert(
      id: _nextId('em'),
      type: type,
      status: 'active',
      startedAt: DateTime.now(),
      guardiansNotified: _guardians.length,
      volunteersFound: mockVolunteers.length,
      trackingSessionId: _nextId('tr'),
    );
    _emergencies.add(alert);
    return alert;
  }

  @override
  Future<EmergencyAlert?> getLatestEmergency() async {
    if (_emergencies.isEmpty) return null;
    return _emergencies.last;
  }

  @override
  Future<void> closeEmergency(
    String emergencyId, {
    required bool cancelled,
  }) async {
    final index = _emergencies
        .indexWhere((emergency) => emergency.id == emergencyId);
    if (index == -1) return;
    _emergencies[index] = _emergencies[index].copyWith(
      status: cancelled ? 'cancelled' : 'resolved',
      endedAt: DateTime.now(),
    );
  }

  @override
  Future<List<EvidenceItem>> getEvidence() async {
    return List.of(_evidence);
  }

  @override
  Future<void> saveEvidence({
    required String title,
    required String type,
    required int durationSeconds,
    String? emergencyId,
  }) async {
    _evidence.insert(
      0,
      EvidenceItem(
        id: _nextId('e'),
        title: title,
        type: type,
        recordedAt: DateTime.now(),
        duration: Duration(seconds: durationSeconds),
        status: 'stored',
      ),
    );
  }

  @override
  Future<void> deleteEvidence(String id) async {
    _evidence.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<NearbyVolunteer>> getNearbyVolunteers() async {
    return mockVolunteers;
  }

  @override
  Future<bool> getVolunteerAvailability() async {
    return _volunteerAvailable;
  }

  @override
  Future<void> setVolunteerAvailability(bool available) async {
    _volunteerAvailable = available;
  }

  @override
  Future<bool> getLocationSharing() async {
    return _locationSharing;
  }

  @override
  Future<void> setLocationSharing(bool sharing) async {
    _locationSharing = sharing;
  }
}
