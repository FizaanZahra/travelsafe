import 'journey.dart' show Journey;

/// One item in the evidence vault.
/// [type] is one of: audio, video, location_log, alert_log.
/// [status] is one of: stored, deleted.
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

  String get typeLabel {
    switch (type) {
      case 'audio':
        return 'Audio';
      case 'video':
        return 'Video';
      case 'location_log':
        return 'Location log';
      case 'alert_log':
        return 'Alert log';
      default:
        return type;
    }
  }

  String get statusLabel => status == 'stored' ? 'Stored securely' : 'Deleted';

  factory EvidenceItem.fromMap(String id, Map<String, dynamic> map) {
    return EvidenceItem(
      id: id,
      title: map['title'] as String? ?? 'Evidence',
      type: map['type'] as String? ?? 'audio',
      recordedAt: Journey.parseDate(map['recordedAt']) ?? DateTime.now(),
      duration: Duration(
        seconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      ),
      status: map['status'] as String? ?? 'stored',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'type': type,
      'recordedAt': recordedAt,
      'durationSeconds': duration.inSeconds,
      'status': status,
    };
  }
}
