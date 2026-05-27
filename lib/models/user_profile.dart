class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String dob;
  final String? imagePath;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.dob,
    this.imagePath,
  });

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? dob,
    String? imagePath,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dob: dob ?? this.dob,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
