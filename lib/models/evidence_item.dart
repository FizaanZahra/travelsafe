class EvidenceItem {
  final String id;
  final String title;
  final String type;
  final DateTime recordedAt;
  final Duration duration;
  final String status;

  const EvidenceItem({
    required this.id,
    required this.title,
    required this.type,
    required this.recordedAt,
    required this.duration,
    required this.status,
  });
}
