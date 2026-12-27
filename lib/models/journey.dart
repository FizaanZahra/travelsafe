class Journey {
  final String id;
  final String from;
  final String to;
  final DateTime startedAt;
  final DateTime endedAt;
  final String status;

  const Journey({
    required this.id,
    required this.from,
    required this.to,
    required this.startedAt,
    required this.endedAt,
    required this.status,
  });

  Duration get duration => endedAt.difference(startedAt);
}
