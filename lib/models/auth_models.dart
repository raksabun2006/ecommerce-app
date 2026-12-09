import '../core/user_role.dart';

class UserProfile {
  final String id;
  final String username;
  final String email;
  final String displayName;
  final String phoneNumber;
  final String avatarUrl;
  final String role;
  final List<String> roles;
  final bool phoneVerified;
  final bool emailVerified;
  final String status;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.displayName,
    required this.phoneNumber,
    required this.avatarUrl,
    required this.role,
    this.roles = const [],
    required this.phoneVerified,
    required this.emailVerified,
    required this.status,
  });

  UserRole get userRole => UserRoleX.fromRaw(role, roles);

  String get bestName {
    if (displayName.trim().isNotEmpty) return displayName.trim();
    if (username.trim().isNotEmpty) return username.trim();
    return email;
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawRoles = (json['roles'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    String resolvedRole = (json['role'] ?? '').toString();
    if (resolvedRole.isEmpty && rawRoles.isNotEmpty) {
      resolvedRole = rawRoles.first;
    }
    return UserProfile(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      displayName: (json['displayName'] ?? json['fullName'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? json['phone'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      role: resolvedRole.isEmpty ? 'CUSTOMER' : resolvedRole,
      roles: rawRoles,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      emailVerified: json['emailVerified'] as bool? ?? false,
      status: (json['status'] ?? 'ACTIVE').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'avatarUrl': avatarUrl,
        'role': role,
        'roles': roles,
        'phoneVerified': phoneVerified,
        'emailVerified': emailVerified,
        'status': status,
      };
}

class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final UserProfile user;

  const AuthSession({
    required this.accessToken,
    this.refreshToken,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = (json['accessToken'] ?? json['token'] ?? '').toString();
    final topLevelRole = json['role']?.toString();
    final userMap = json['user'] is Map<String, dynamic>
        ? Map<String, dynamic>.from(json['user'] as Map<String, dynamic>)
        : <String, dynamic>{
            'id': json['id'],
            'username': json['username'],
            'role': topLevelRole,
          };
    if ((userMap['role'] == null || userMap['role'].toString().isEmpty) &&
        topLevelRole != null &&
        topLevelRole.isNotEmpty) {
      userMap['role'] = topLevelRole;
    }
    return AuthSession(
      accessToken: token,
      refreshToken: json['refreshToken']?.toString(),
      user: UserProfile.fromJson(userMap),
    );
  }
}

class RegisterResult {
  final bool success;
  final String message;
  final String? id;
  final String? username;
  final String? email;

  const RegisterResult({
    required this.success,
    required this.message,
    this.id,
    this.username,
    this.email,
  });

  factory RegisterResult.fromJson(Map<String, dynamic> json) {
    return RegisterResult(
      success: json['success'] as bool? ?? true,
      message: (json['message'] ?? '').toString(),
      id: json['id']?.toString(),
      username: json['username']?.toString(),
      email: json['email']?.toString(),
    );
  }
}
