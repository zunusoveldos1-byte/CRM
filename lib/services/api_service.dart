import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crm_app/services/auth_service.dart';
import 'package:crm_app/services/api_constants.dart';

class ApiService {
  final AuthService _authService = AuthService();
  
  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _makeRequest(
    Future<http.Response> Function() request,
  ) async {
    var response = await request();
    
    // Если токен истек, пытаемся обновить
    if (response.statusCode == 401) {
      final refreshResult = await _authService.refreshToken();
      if (refreshResult['success'] == true) {
        response = await request(); // Повторяем запрос с новым токеном
      }
    }
    
    return response;
  }

  Future<http.Response> get(String url) async {
    return await _makeRequest(() async {
      final headers = await _getHeaders();
      return await http.get(Uri.parse(url), headers: headers);
    });
  }

  Future<http.Response> post(String url, Map<String, dynamic> data) async {
    return await _makeRequest(() async {
      final headers = await _getHeaders();
      return await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
    });
  }

  Future<http.Response> put(String url, Map<String, dynamic> data) async {
    return await _makeRequest(() async {
      final headers = await _getHeaders();
      return await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
    });
  }

  Future<http.Response> patch(String url, Map<String, dynamic> data) async {
    return await _makeRequest(() async {
      final headers = await _getHeaders();
      return await http.patch(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(data),
      );
    });
  }

  Future<http.Response> delete(String url) async {
    return await _makeRequest(() async {
      final headers = await _getHeaders();
      return await http.delete(Uri.parse(url), headers: headers);
    });
  }
}