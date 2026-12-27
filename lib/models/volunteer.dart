class NearbyVolunteer {
  final String id;
  final String name;

  /// Null when the backend cannot give a distance (Firebase version).
  final double? distanceKm;
  final bool verified;

  const NearbyVolunteer({
    required this.id,
    required this.name,
    this.distanceKm,
    this.verified = true,
  });
}
