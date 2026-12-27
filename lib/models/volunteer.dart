class NearbyVolunteer {
  final String id;
  final String name;
  final double distanceKm;
  final bool verified;

  const NearbyVolunteer({
    required this.id,
    required this.name,
    required this.distanceKm,
    this.verified = true,
  });
}
