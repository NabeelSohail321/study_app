class AppUser {
  final String uid;
  final String name;
  final String email;
  final int role; // 0 = Admin, 1 = User
  final bool isActive;
  final String creationTimestamps;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.creationTimestamps,
  });

  /// Convert from Firebase snapshot
  factory AppUser.fromJson(String uid, Map<String, dynamic> json) {
    return AppUser(
      uid: uid,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 1,
      isActive: json['isActive'] ?? true,
      creationTimestamps: json['creationTimestamps'] ?? '',
    );
  }

  /// Convert to Firebase-compatible map
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'isActive': isActive,
      'creationTimestamps': creationTimestamps,
    };
  }
}
