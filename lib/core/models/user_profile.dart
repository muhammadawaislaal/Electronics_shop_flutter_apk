import 'package:groccery/core/models/user_role.dart';

class UserProfile {
  final String id;
  final UserRole role;
  final String? fullName;
  final String? phone;
  final String? email;

  const UserProfile({
    required this.id,
    required this.role,
    this.fullName,
    this.phone,
    this.email,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map, {String? email}) {
    return UserProfile(
      id: map['id'] as String,
      role: UserRole.fromString(map['role'] as String),
      fullName: map['full_name'] as String?,
      phone: map['phone'] as String?,
      email: email,
    );
  }
}
