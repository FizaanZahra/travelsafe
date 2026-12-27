import '../../models/evidence_item.dart';

/// Sample data only. Replace with real API data in Phase 6.
final List<EvidenceItem> mockEvidence = [
  EvidenceItem(
    id: 'e001',
    title: 'Emergency recording',
    type: 'Audio',
    recordedAt: DateTime(2026, 12, 21, 20, 16),
    duration: const Duration(minutes: 2, seconds: 14),
    status: 'Stored securely',
  ),
  EvidenceItem(
    id: 'e002',
    title: 'Location trail',
    type: 'Location log',
    recordedAt: DateTime(2026, 12, 21, 20, 15),
    duration: const Duration(minutes: 8),
    status: 'Stored securely',
  ),
  EvidenceItem(
    id: 'e003',
    title: 'SOS alert snapshot',
    type: 'Alert log',
    recordedAt: DateTime(2026, 12, 18, 19, 2),
    duration: const Duration(seconds: 45),
    status: 'Stored securely',
  ),
];
