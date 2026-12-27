class Guardian {
  final String id;
  final String name;
  final String relation;
  final String phone;
  final bool verified;

  const Guardian({
    required this.id,
    required this.name,
    required this.relation,
    required this.phone,
    this.verified = false,
  });
}
