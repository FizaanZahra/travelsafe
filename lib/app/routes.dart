import 'package:flutter/material.dart';

import '../features/authentication/login_page.dart';
import '../features/authentication/register_page.dart';
import '../features/authentication/splash_page.dart';
import '../features/dashboard/home_page.dart';
import '../features/dashboard/profile_page.dart';
import '../features/emergency/caller_selection.dart';
import '../features/emergency/emergency_actions_page.dart';
import '../features/emergency/fake_call_page.dart';
import '../features/emergency/incoming_call.dart';
import '../features/emergency/silent_protection.dart';
import '../features/emergency/sos_status.dart';
import '../features/evidence/emergency_recording_page.dart';
import '../features/evidence/evidence_vault_page.dart';
import '../features/guardians/guardian_setup_page.dart';
import '../features/journey/journey_history_page.dart';
import '../features/journey/reach_safe_page.dart';
import '../features/tracking/live_tracking_page.dart';
import '../features/travel_mode/safety_timer_page.dart';
import '../features/travel_mode/travel_mode_page.dart';
import '../features/volunteers/volunteer_network_page.dart';

/// All route names in one place.
/// Only the team lead changes this file.
class Routes {
  Routes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String guardianSetup = '/guardian-setup';
  static const String home = '/home';
  static const String profile = '/profile';

  // Travel mode and emergency (Frontend Member 2)
  static const String travelMode = '/travel-mode';
  static const String safetyTimer = '/safety-timer';
  static const String emergencyActions = '/emergency-actions';
  static const String sosStatus = '/sos-status';
  static const String silentProtection = '/silent-protection';
  static const String fakeCall = '/fake-call';
  static const String callerSelection = '/fake-call/caller';
  static const String incomingCall = '/fake-call/incoming';

  // Tracking, evidence, journey, volunteers (Frontend Member 3)
  static const String liveTracking = '/live-tracking';
  static const String evidenceVault = '/evidence-vault';
  static const String emergencyRecording = '/evidence-vault/recording';
  static const String journeyHistory = '/journey-history';
  static const String reachSafe = '/reach-safe';
  static const String volunteers = '/volunteers';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _page(const SplashPage(), settings);
      case login:
        return _page(const LoginPage(), settings);
      case register:
        return _page(const RegisterPage(), settings);
      case guardianSetup:
        return _page(const GuardianSetupPage(), settings);
      case home:
        return _page(const HomePage(), settings);
      case profile:
        return _page(const ProfilePage(), settings);
      case travelMode:
        return _page(const TravelModePage(), settings);
      case safetyTimer:
        final minutes = settings.arguments is int
            ? settings.arguments as int
            : 30;
        return _page(SafetyTimerPage(initialMinutes: minutes), settings);
      case emergencyActions:
        return _page(const EmergencyActionsPage(), settings);
      case sosStatus:
        return _page(const SOSStatusPage(), settings);
      case silentProtection:
        return _page(const SilentProtectionPage(), settings);
      case fakeCall:
        return _page(const FakeCallPage(), settings);
      case callerSelection:
        return _page(const CallerSelectionPage(), settings);
      case incomingCall:
        final callerName = settings.arguments is String
            ? settings.arguments as String
            : 'Unknown caller';
        return _page(IncomingCallPage(callerName: callerName), settings);
      case liveTracking:
        return _page(const LiveTrackingPage(), settings);
      case evidenceVault:
        return _page(const EvidenceVaultPage(), settings);
      case emergencyRecording:
        return _page(const EmergencyRecordingPage(), settings);
      case journeyHistory:
        return _page(const JourneyHistoryPage(), settings);
      case reachSafe:
        return _page(const ReachSafePage(), settings);
      case volunteers:
        return _page(const VolunteerNetworkPage(), settings);
      default:
        return _page(const SplashPage(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(
    Widget page,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => page,
      settings: settings,
    );
  }
}
