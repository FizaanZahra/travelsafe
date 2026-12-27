class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'fullName': fullName, 'email': email, 'phone': phone};
  }
}
