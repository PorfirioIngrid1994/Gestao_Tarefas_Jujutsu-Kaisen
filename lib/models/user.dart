class AppUser {
  final String id;
  final String name;
  final String role; // 'admin', 'bonus_user', 'child'
  final String pin;

  AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.pin,
  });

  factory AppUser.fromMap(Map<String, dynamic> data, String documentId) {
    return AppUser(
      id: documentId,
      name: data['name'] ?? '',
      role: data['role'] ?? 'child',
      pin: data['pin'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'pin': pin,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isBonusOnly => role == 'bonus_user';
  bool get isChild => role == 'child';
}
