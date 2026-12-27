/// A journey saved in the database.
/// [status] is one of: active, ended_safely, alert_raised, cancelled.
class Journey {
  final String id;
  final String from;
  final String to;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? timerMinutes;
  final String status;

  const Journey({
    required this.id,
    required this.from,
    required this.to,
    required this.startedAt,
    this.endedAt,
    this.timerMinutes,
    required this.status,
  });

  bool get isActive => status == 'active';

  String get statusLabel {
    switch (status) {
      case 'ended_safely':
        return 'Ended safely';
      case 'alert_raised':
        return 'Alert raised';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'In progress';
    }
  }

  Duration get duration => (endedAt ?? DateTime.now()).difference(startedAt);

  factory Journey.fromMap(String id, Map<String, dynamic> map) {
    return Journey(
      id: id,
      from: map['from'] as String? ?? '',
      to: map['to'] as String? ?? '',
      startedAt: parseDate(map['startedAt']) ?? DateTime.now(),
      endedAt: parseDate(map['endedAt']),
      timerMinutes: (map['timerMinutes'] as num?)?.toInt(),
      status: map['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'from': from,
      'to': to,
      'startedAt': startedAt,
      'endedAt': endedAt,
      'timerMinutes': timerMinutes,
      'status': status,
    };
  }

  /// Reads a date from Firestore Timestamp, DateTime or ISO text.
  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      final dynamic converted = value.toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      // Not a Timestamp.
    }
    return null;
  }
}
