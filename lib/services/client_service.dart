import 'dart:convert';
import 'package:crm_app/models/client.dart';
import 'package:crm_app/services/api_service.dart';
import 'package:crm_app/services/api_constants.dart';

class ClientService {
  final ApiService _apiService = ApiService();

  Future<List<Client>> getClients() async {
    final response = await _apiService.get(ApiConstants.clientsUrl);
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      List<dynamic> data;
      if (responseData is List) {
        data = responseData;
      } else if (responseData is Map && responseData.containsKey('results')) {
        data = responseData['results'];
      } else {
        throw Exception('Unexpected response format for clients');
      }
      return data.map((json) => Client.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load clients');
    }
  }

  Future<Client> getClient(int id) async {
    final response = await _apiService.get('${ApiConstants.clientsUrl}$id/');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Failed to load client');
    }
  }

  Future<Client> createClient(Client client) async {
    final response = await _apiService.post(
      ApiConstants.clientsUrl,
      client.toJson(),
    );
    
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Failed to create client');
    }
  }

  Future<Client> updateClient(Client client) async {
    final response = await _apiService.put(
      '${ApiConstants.clientsUrl}${client.id}/',
      client.toJson(),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Failed to update client');
    }
  }

  Future<void> deleteClient(int id) async {
    final response = await _apiService.delete('${ApiConstants.clientsUrl}$id/');
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete client');
    }
  }

  Future<Map<String, dynamic>> getStats() async {
    final response = await _apiService.get('${ApiConstants.clientsUrl}stats/');
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load stats');
    }
  }
}