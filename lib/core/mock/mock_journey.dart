import '../../models/journey.dart';

/// Sample data only. Used in demo mode when Firebase is not configured.
final List<Journey> mockJourneys = [
  Journey(
    id: 'j001',
    from: 'Home',
    to: 'Office',
    startedAt: DateTime(2026, 12, 26, 9, 10),
    endedAt: DateTime(2026, 12, 26, 9, 42),
    timerMinutes: 45,
    status: 'ended_safely',
  ),
  Journey(
    id: 'j002',
    from: 'College',
    to: 'Metro Station',
    startedAt: DateTime(2026, 12, 24, 17, 30),
    endedAt: DateTime(2026, 12, 24, 18, 5),
    timerMinutes: 40,
    status: 'ended_safely',
  ),
  Journey(
    id: 'j003',
    from: 'Metro Station',
    to: 'Home',
    startedAt: DateTime(2026, 12, 21, 20, 15),
    endedAt: DateTime(2026, 12, 21, 20, 50),
    timerMinutes: 30,
    status: 'alert_raised',
  ),
];

final Journey mockActiveJourney = Journey(
  id: 'j004',
  from: 'Home',
  to: 'Office',
  startedAt: DateTime.now().subtract(const Duration(minutes: 12)),
  timerMinutes: 30,
  status: 'active',
);
