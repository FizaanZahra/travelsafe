import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;

import '../../models/emergency_alert.dart';
import '../../models/evidence_item.dart';
import '../../models/guardian.dart';
import '../../models/journey.dart';
import '../../models/user.dart';
import '../../models/volunteer.dart';
import 'backend.dart';

/// Real backend: Firebase Authentication + Cloud Firestore.
///
/// Firestore collections (see firestore.rules and docs/DATABASE_DESIGN.md):
/// users, guardians, journeys, emergencies, notifications, evidence,
/// trackingSessions, volunteers.
class FirebaseBackend implements TravelSafeBackend {
  FirebaseBackend._();

  static final FirebaseBackend _instance = FirebaseBackend._();
  factory FirebaseBackend() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  bool get isDemoMode => false;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw const BackendException('Please log in.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _guardians =>
      _db.collection('guardians');
  CollectionReference<Map<String, dynamic>> get _journeys =>
      _db.collection('journeys');
  CollectionReference<Map<String, dynamic>> get _emergencies =>
      _db.collection('emergencies');
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection('notifications');
  CollectionReference<Map<String, dynamic>> get _evidence =>
      _db.collection('evidence');
  CollectionReference<Map<String, dynamic>> get _tracking =>
      _db.collection('trackingSessions');
  CollectionReference<Map<String, dynamic>> get _volunteers =>
      _db.collection('volunteers');

  // Runs a Firebase call and turns Firebase errors into simple messages.
  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on BackendException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw BackendException(_authMessage(error.code));
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw const BackendException(
          'You do not have access to this data. Check the Firestore rules.',
        );
      }
      if (error.code == 'unavailable') {
        throw const BackendException('No internet connection. Try again.');
      }
      throw const BackendException('Something went wrong. Try again.');
    }
  }

  String _authMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-disabled':
        return 'This account is disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Try again.';
      case 'operation-not-allowed':
        return 'Email login is not enabled in Firebase yet. '
            'Enable Email/Password in Firebase Console.';
      case 'too-many-requests':
        return 'Too many tries. Wait a minute and try again.';
      default:
        return 'Something went wrong. Try again.';
    }
  }

  Future<void> _addNotification({
    required String title,
    required String body,
    String? emergencyId,
  }) async {
    await _notifications.add({
      'userId': _uid,
      'emergencyId': emergencyId,
      'title': title,
      'body': body,
      'read': false,
      'createdAt': DateTime.now(),
    });
  }

  // ---------------------------------------------------------------- Auth

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final uid = credential.user!.uid;
      return await _loadUser(uid) ??
          AppUser(
            id: uid,
            fullName: email.split('@').first,
            email: email.trim().toLowerCase(),
            phone: '',
          );
    });
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _run(() async {
      final cleanEmail = email.trim().toLowerCase();
      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final uid = credential.user!.uid;
      final user = AppUser(
        id: uid,
        fullName: fullName.trim(),
        email: cleanEmail,
        phone: phone.trim(),
      );
      await _users.doc(uid).set({
        ...user.toMap(),
        'locationSharing': true,
        'createdAt': DateTime.now(),
      });
      return user;
    });
  }

  @override
  Future<void> logout() {
    return _run(() => _auth.signOut());
  }

  Future<AppUser?> _loadUser(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return AppUser.fromMap(uid, data);
  }

  @override
  Future<AppUser?> getCurrentUser() {
    return _run(() async {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return null;
      return await _loadUser(firebaseUser.uid) ??
          AppUser(
            id: firebaseUser.uid,
            fullName: firebaseUser.email?.split('@').first ?? 'User',
            email: firebaseUser.email ?? '',
            phone: firebaseUser.phoneNumber ?? '',
          );
    });
  }

  // ------------------------------------------------------------ Guardians

  @override
  Future<List<Guardian>> getGuardians() {
    return _run(() async {
      final snapshot = await _guardians
          .where('userId', isEqualTo: _uid)
          .get();
      final list = snapshot.docs
          .map((doc) => Guardian.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  @override
  Future<void> addGuardian({
    required String name,
    required String relation,
    required String phone,
  }) {
    return _run(() async {
      await _guardians.add({
        'userId': _uid,
        'name': name,
        'relation': relation,
        'phone': phone,
        'verified': false,
        'createdAt': DateTime.now(),
      });
    });
  }

  @override
  Future<void> removeGuardian(String id) {
    return _run(() => _guardians.doc(id).delete());
  }

  // ----------------------------------------------- Journeys + safety timer

  @override
  Future<Journey> startJourney({
    required String from,
    required String to,
    required int timerMinutes,
  }) {
    return _run(() async {
      final data = <String, dynamic>{
        'userId': _uid,
        'from': from,
        'to': to,
        'startedAt': DateTime.now(),
        'endedAt': null,
        'timerMinutes': timerMinutes,
        'status': 'active',
      };
      final ref = await _journeys.add(data);
      return Journey.fromMap(ref.id, data);
    });
  }

  @override
  Future<List<Journey>> getJourneys() {
    return _run(() async {
      final snapshot = await _journeys
          .where('userId', isEqualTo: _uid)
          .get();
      final list = snapshot.docs
          .map((doc) => Journey.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
      return list;
    });
  }

  @override
  Future<Journey?> getActiveJourney() async {
    final journeys = await getJourneys();
    for (final journey in journeys) {
      if (journey.isActive) return journey;
    }
    return null;
  }

  Future<void> _stopTrackingForJourney(String journeyId) async {
    final snapshot = await _tracking
        .where('userId', isEqualTo: _uid)
        .where('journeyId', isEqualTo: journeyId)
        .get();
    for (final doc in snapshot.docs) {
      await doc.reference.update({'sharing': false});
    }
  }

  @override
  Future<void> reachSafe(String journeyId) {
    return _run(() async {
      await _journeys.doc(journeyId).update({
        'status': 'ended_safely',
        'endedAt': DateTime.now(),
      });
      await _stopTrackingForJourney(journeyId);
      await _addNotification(
        title: 'Reached safely',
        body: 'Your guardians were told that you reached safely.',
      );
    });
  }

  @override
  Future<void> markJourneyAlert(String journeyId) {
    return _run(() async {
      await _journeys.doc(journeyId).update({
        'status': 'alert_raised',
        'endedAt': DateTime.now(),
      });
      await _addNotification(
        title: 'Safety timer finished',
        body: 'Your safety timer ended. Your guardians were alerted.',
      );
    });
  }

  // --------------------------------------------------------- Emergencies

  @override
  Future<EmergencyAlert> startEmergency({required String type}) {
    return _run(() async {
      final guardians = await _guardians
          .where('userId', isEqualTo: _uid)
          .get();
      final now = DateTime.now();

      final sessionRef = await _tracking.add({
        'userId': _uid,
        'journeyId': null,
        'emergencyId': null,
        'sharing': true,
        'startedAt': now,
      });

      final data = <String, dynamic>{
        'userId': _uid,
        'type': type,
        'status': 'active',
        'startedAt': now,
        'endedAt': null,
        'guardiansNotified': guardians.docs.length,
        'policeNotified': false,
        'volunteersFound': 0,
        'trackingSessionId': sessionRef.id,
      };
      final emergencyRef = await _emergencies.add(data);

      await sessionRef.update({'emergencyId': emergencyRef.id});
      await _addNotification(
        emergencyId: emergencyRef.id,
        title: type == 'sos'
            ? 'SOS alert sent'
            : 'Silent Protection alert sent',
        body: 'Your guardians were notified (${guardians.docs.length}).',
      );

      return EmergencyAlert.fromMap(emergencyRef.id, data);
    });
  }

  @override
  Future<EmergencyAlert?> getLatestEmergency() {
    return _run(() async {
      final snapshot = await _emergencies
          .where('userId', isEqualTo: _uid)
          .get();
      if (snapshot.docs.isEmpty) return null;
      final alerts = snapshot.docs
          .map((doc) => EmergencyAlert.fromMap(doc.id, doc.data()))
          .toList();
      alerts.sort((a, b) => b.startedAt.compareTo(a.startedAt));
      return alerts.first;
    });
  }

  @override
  Future<void> closeEmergency(String emergencyId, {required bool cancelled}) {
    return _run(() async {
      await _emergencies.doc(emergencyId).update({
        'status': cancelled ? 'cancelled' : 'resolved',
        'endedAt': DateTime.now(),
      });

      final sessions = await _tracking
          .where('userId', isEqualTo: _uid)
          .where('emergencyId', isEqualTo: emergencyId)
          .get();
      for (final doc in sessions.docs) {
        await doc.reference.update({'sharing': false});
      }

      await _addNotification(
        emergencyId: emergencyId,
        title: cancelled ? 'Emergency cancelled' : 'Emergency resolved',
        body: 'Location sharing for this emergency stopped.',
      );
    });
  }

  // -------------------------------------------------------------- Evidence

  @override
  Future<List<EvidenceItem>> getEvidence() {
    return _run(() async {
      final snapshot = await _evidence
          .where('userId', isEqualTo: _uid)
          .where('status', isEqualTo: 'stored')
          .get();
      final list = snapshot.docs
          .map((doc) => EvidenceItem.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      return list;
    });
  }

  @override
  Future<void> saveEvidence({
    required String title,
    required String type,
    required int durationSeconds,
    String? emergencyId,
  }) {
    return _run(() async {
      final now = DateTime.now();
      await _evidence.add({
        'userId': _uid,
        'emergencyId': emergencyId,
        'title': title,
        'type': type,
        'recordedAt': now,
        'durationSeconds': durationSeconds,
        'status': 'stored',
        'expiresAt': now.add(const Duration(days: 30)),
      });
    });
  }

  @override
  Future<void> deleteEvidence(String id) {
    return _run(
      () => _evidence.doc(id).update({
        'status': 'deleted',
        'deletedAt': DateTime.now(),
      }),
    );
  }

  // ------------------------------------------- Volunteers + sharing flags

  @override
  Future<List<NearbyVolunteer>> getNearbyVolunteers() {
    return _run(() async {
      final snapshot = await _volunteers
          .where('verified', isEqualTo: true)
          .where('available', isEqualTo: true)
          .limit(20)
          .get();
      return snapshot.docs
          .where((doc) => doc.id != _uid)
          .map(
            (doc) => NearbyVolunteer(
              id: doc.id,
              name: doc.data()['name'] as String? ?? 'Volunteer',
              verified: true,
            ),
          )
          .toList();
    });
  }

  @override
  Future<bool> getVolunteerAvailability() {
    return _run(() async {
      final doc = await _volunteers.doc(_uid).get();
      return doc.data()?['available'] as bool? ?? false;
    });
  }

  @override
  Future<void> setVolunteerAvailability(bool available) {
    return _run(() async {
      final ref = _volunteers.doc(_uid);
      final existing = await ref.get();
      final user = await getCurrentUser();
      await ref.set({
        'name': user?.fullName ?? 'Volunteer',
        'verified': existing.data()?['verified'] as bool? ?? false,
        'available': available,
        'updatedAt': DateTime.now(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<bool> getLocationSharing() {
    return _run(() async {
      final doc = await _users.doc(_uid).get();
      return doc.data()?['locationSharing'] as bool? ?? true;
    });
  }

  @override
  Future<void> setLocationSharing(bool sharing) {
    return _run(
      () => _users.doc(_uid).set(
        {'locationSharing': sharing},
        SetOptions(merge: true),
      ),
    );
  }
}
