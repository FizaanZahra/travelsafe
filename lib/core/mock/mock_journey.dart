import '../../models/journey.dart';

/// Sample data only. Replace with real API data in Phase 6.
final List<Journey> mockJourneys = [
  Journey(
    id: 'j001',
    from: 'Home',
    to: 'Office',
    startedAt: DateTime(2026, 12, 26, 9, 10),
    endedAt: DateTime(2026, 12, 26, 9, 42),
    status: 'Ended safely',
  ),
  Journey(
    id: 'j002',
    from: 'College',
    to: 'Metro Station',
    startedAt: DateTime(2026, 12, 24, 17, 30),
    endedAt: DateTime(2026, 12, 24, 18, 5),
    status: 'Ended safely',
  ),
  Journey(
    id: 'j003',
    from: 'Metro Station',
    to: 'Home',
    startedAt: DateTime(2026, 12, 21, 20, 15),
    endedAt: DateTime(2026, 12, 21, 20, 50),
    status: 'Alert raised',
  ),
];

final Journey mockActiveJourney = Journey(
  id: 'j004',
  from: 'Home',
  to: 'Office',
  startedAt: DateTime.now().subtract(const Duration(minutes: 12)),
  endedAt: DateTime.now(),
  status: 'In progress',
);
