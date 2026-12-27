import 'journey.dart' show Journey;

/// An SOS or Silent Protection alert.
/// [type] is "sos" or "silent".
/// [status] is "active", "cancelled" or "resolved".
class EmergencyAlert {
  final String id;
  final String type;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int guardiansNotified;
  final int volunteersFound;
  final String? trackingSessionId;

  const EmergencyAlert({
    required this.id,
    required this.type,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.guardiansNotified = 0,
    this.volunteersFound = 0,
    this.trackingSessionId,
  });

  bool get isActive => status == 'active';
  bool get isSos => type == 'sos';

  factory EmergencyAlert.fromMap(String id, Map<String, dynamic> map) {
    return EmergencyAlert(
      id: id,
      type: map['type'] as String? ?? 'sos',
      status: map['status'] as String? ?? 'active',
      startedAt: Journey.parseDate(map['startedAt']) ?? DateTime.now(),
      endedAt: Journey.parseDate(map['endedAt']),
      guardiansNotified: (map['guardiansNotified'] as num?)?.toInt() ?? 0,
      volunteersFound: (map['volunteersFound'] as num?)?.toInt() ?? 0,
      trackingSessionId: map['trackingSessionId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'status': status,
      'startedAt': startedAt,
      'endedAt': endedAt,
      'guardiansNotified': guardiansNotified,
      'policeNotified': false,
      'volunteersFound': volunteersFound,
      'trackingSessionId': trackingSessionId,
    };
  }

  EmergencyAlert copyWith({String? status, DateTime? endedAt}) {
    return EmergencyAlert(
      id: id,
      type: type,
      status: status ?? this.status,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      guardiansNotified: guardiansNotified,
      volunteersFound: volunteersFound,
      trackingSessionId: trackingSessionId,
    );
  }
}
