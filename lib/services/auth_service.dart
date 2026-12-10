import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_constants.dart';

/// Hasil pemanggilan endpoint autentikasi (login/register).
class AuthResponse {
  final String token;
  final int? userId;
  final bool isSimulated;

  const AuthResponse({
    required this.token,
    this.userId,
    this.isSimulated = false,
  });
}

/// Service untuk komunikasi REST API autentikasi ke reqres.in dan request Bearer token.
class AuthService {
  final http.Client client;

  AuthService({http.Client? client}) : client = client ?? http.Client();

  Map<String, String> _buildHeaders({String? apiKey, String? bearerToken}) {
    return {
      'Content-Type': 'application/json',
      if (apiKey != null && apiKey.trim().isNotEmpty) 'x-api-key': apiKey.trim(),
      if (bearerToken != null && bearerToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${bearerToken.trim()}',
    };
  }

  /// POST https://reqres.in/api/login
  /// Body: {"email": "eve.holt@reqres.in", "password": "cityslicka"}
  Future<String> loginApi(
    String email,
    String password, {
    String? apiKey,
  }) async {
    final response = await client.post(
      Uri.parse('${AppConstants.baseApiUrl}/login'),
      headers: _buildHeaders(apiKey: apiKey),
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['token']?.toString();
      if (token == null || token.isEmpty) {
        throw Exception('Token tidak ditemukan pada respons server');
      }
      return token;
    }

    throw Exception(_extractErrorMessage(response));
  }

  /// POST https://reqres.in/api/register
  /// Membuat akun baru dan mengembalikan id + token dari server.
  Future<AuthResponse> registerApi(
    String email,
    String password, {
    String? apiKey,
  }) async {
    final response = await client.post(
      Uri.parse('${AppConstants.baseApiUrl}/register'),
      headers: _buildHeaders(apiKey: apiKey),
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final token = data['token']?.toString();
      if (token == null || token.isEmpty) {
        throw Exception('Token registrasi tidak ditemukan pada respons server');
      }
      return AuthResponse(
        token: token,
        userId: data['id'] is int
            ? data['id'] as int
            : int.tryParse(data['id']?.toString() ?? ''),
      );
    }

    throw Exception(_extractErrorMessage(response));
  }

  /// Contoh request terproteksi menyertakan header `Authorization: Bearer <token>`.
  Future<Map<String, dynamic>> fetchProtectedEndpoint(
    String token, {
    String? apiKey,
  }) async {
    final headers = _buildHeaders(apiKey: apiKey, bearerToken: token);
    final uri = Uri.parse('${AppConstants.baseApiUrl}/users?page=1');
    final response = await client.get(uri, headers: headers);

    return {
      'url': uri.toString(),
      'statusCode': response.statusCode,
      'sentHeaders': headers,
      'body': response.body,
    };
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        final error = decoded['error'].toString();
        if (response.statusCode == 401 ||
            error.toLowerCase().contains('api key')) {
          return '$error (reqres.in memerlukan header x-api-key atau aktifkan Mode Simulasi Offline)';
        }
        return error;
      }
    } catch (_) {
      // Abaikan error parsing JSON dan pakai pesan status HTTP.
    }
    return 'Permintaan gagal (HTTP ${response.statusCode})';
  }
}
