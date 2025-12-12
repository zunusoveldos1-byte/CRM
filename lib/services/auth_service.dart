import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:crm_app/services/api_constants.dart';

class AuthService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse(ApiConstants.loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _saveTokens(data['access'], data['refresh']);
      return {'success': true, 'tokens': data};
    } else {
      return {'success': false, 'error': 'Неверный логин или пароль'};
    }
  }

  Future<Map<String, dynamic>> refreshToken() async {
    final refreshToken = await _getRefreshToken();
    
    if (refreshToken == null) {
      return {'success': false, 'error': 'No refresh token'};
    }

    final response = await http.post(
      Uri.parse(ApiConstants.refreshTokenUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refreshToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _saveAccessToken(data['access']);
      return {'success': true, 'access': data['access']};
    } else {
      await logout();
      return {'success': false, 'error': 'Token refresh failed'};
    }
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: 'access_token');
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: 'refresh_token');
  }

  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await _secureStorage.write(key: 'access_token', value: accessToken);
    await _secureStorage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<void> _saveAccessToken(String accessToken) async {
    await _secureStorage.write(key: 'access_token', value: accessToken);
  }

  Future<void> logout() async {
    await _secureStorage.deleteAll();
  }

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }
  
  Future<String?> _getRefreshToken() async {
    return await _secureStorage.read(key: 'refresh_token');
  }
}