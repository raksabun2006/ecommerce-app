import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/auth_models.dart';

class AuthService {
  final Dio _dio;

  AuthService(ApiClient client) : _dio = client.dio;

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post<dynamic>(
      '/auth/login',
      data: {
        'username': username.trim(),
        'password': password,
      },
    );
    return AuthSession.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthSession> loginWithGoogle(String credential) async {
    final response = await _dio.post<dynamic>(
      '/auth/google',
      data: {'credential': credential},
    );
    return AuthSession.fromJson(response.data as Map<String, dynamic>);
  }

  Future<RegisterResult> register({
    required String username,
    required String displayName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanPhone = phone.trim();
    final response = await _dio.post<dynamic>(
      '/auth/register',
      data: {
        'username': username.trim(),
        'displayName': displayName.trim(),
        'fullName': displayName.trim(),
        'email': email.trim(),
        if (cleanPhone.isNotEmpty) 'phone': cleanPhone,
        if (cleanPhone.isNotEmpty) 'phoneNumber': cleanPhone,
        'password': password,
      },
    );
    return RegisterResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthSession> refreshToken(String refreshToken) async {
    final response = await _dio.post<dynamic>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return AuthSession.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> forgotPassword(String email) async {
    final response = await _dio.post<dynamic>(
      '/auth/forgot-password',
      data: {'email': email.trim()},
    );
    final map = response.data as Map<String, dynamic>;
    return (map['message'] ?? '').toString();
  }

  Future<void> logout() async {
    try {
      await _dio.post<dynamic>('/auth/logout');
    } catch (_) {
      // Ignore network errors during logout
    }
  }

  Future<UserProfile> getProfile() async {
    final response = await _dio.get<dynamic>('/customer/profile');
    final raw = response.data as Map<String, dynamic>;
    final data = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;
    return UserProfile.fromJson(data);
  }

  Future<UserProfile> updateProfile({
    String? displayName,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    final response = await _dio.put<dynamic>(
      '/customer/profile',
      data: {
        if (displayName != null) 'displayName': displayName.trim(),
        if (email != null) 'email': email.trim(),
        if (phoneNumber != null) 'phoneNumber': phoneNumber.trim(),
        if (avatarUrl != null && avatarUrl.trim().isNotEmpty)
          'avatarUrl': avatarUrl.trim(),
      },
    );
    final raw = response.data as Map<String, dynamic>;
    final data = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;
    return UserProfile.fromJson(data);
  }
}
