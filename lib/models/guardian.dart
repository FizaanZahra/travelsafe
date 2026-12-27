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

  factory Guardian.fromMap(String id, Map<String, dynamic> map) {
    return Guardian(
      id: id,
      name: map['name'] as String? ?? '',
      relation: map['relation'] as String? ?? 'Guardian',
      phone: map['phone'] as String? ?? '',
      verified: map['verified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'relation': relation,
      'phone': phone,
      'verified': verified,
    };
  }
}
