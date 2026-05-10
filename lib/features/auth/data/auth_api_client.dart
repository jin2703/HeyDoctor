import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/auth_session.dart';

class AuthApiClient {
  AuthApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  Future<AuthSession> signup({
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/signup'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'preferred_language': preferredLanguage,
      }),
    );
    if (response.statusCode != 200) {
      throw AuthApiException(_errorMessage(response, 'Signup failed.'));
    }
    return AuthSession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    if (response.statusCode != 200) {
      throw AuthApiException(_errorMessage(response, 'Login failed.'));
    }
    return AuthSession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AuthUser> updateLanguage({
    required String accessToken,
    required String preferredLanguage,
  }) async {
    final response = await _client.patch(
      Uri.parse('$baseUrl/auth/me/language'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'preferred_language': preferredLanguage,
      }),
    );
    if (response.statusCode != 200) {
      throw AuthApiException(_errorMessage(response, 'Language update failed.'));
    }
    return AuthUser.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  String _errorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        return detail;
      }
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map<String, dynamic>) {
          final field = _validationField(first['loc']);
          final message = first['msg'];
          if (field == 'password' && message is String) {
            return 'Password must be at least 8 characters.';
          }
          if (field == 'email' && message is String) {
            return 'Enter a valid email address.';
          }
          if (message is String && message.isNotEmpty) {
            return field == null ? message : '$field: $message';
          }
        }
      }
    } catch (_) {
    }
    return '$fallback (${response.statusCode})';
  }

  String? _validationField(dynamic location) {
    if (location is List && location.isNotEmpty) {
      return location.last.toString();
    }
    return null;
  }
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
