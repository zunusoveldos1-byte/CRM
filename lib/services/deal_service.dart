import 'dart:convert';
import 'package:crm_app/models/deal.dart';
import 'package:crm_app/services/api_service.dart';
import 'package:crm_app/services/api_constants.dart';

class DealService {
  final ApiService _apiService = ApiService();

  Future<List<Deal>> getDeals() async {
    final response = await _apiService.get(ApiConstants.dealsUrl);
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      List<dynamic> data;
      if (responseData is List) {
        data = responseData;
      } else if (responseData is Map && responseData.containsKey('results')) {
        data = responseData['results'];
      } else {
        throw Exception('Unexpected response format for deals');
      }
      return data.map((json) => Deal.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load deals');
    }
  }

  Future<Deal> getDeal(int id) async {
    final response = await _apiService.get('${ApiConstants.dealsUrl}$id/');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Deal.fromJson(data);
    } else {
      throw Exception('Failed to load deal');
    }
  }

  Future<Deal> createDeal(Deal deal) async {
    final response = await _apiService.post(
      ApiConstants.dealsUrl,
      deal.toJson(),
    );
    
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Deal.fromJson(data);
    } else {
      throw Exception('Failed to create deal');
    }
  }

  Future<Deal> updateDeal(Deal deal) async {
    final response = await _apiService.put(
      '${ApiConstants.dealsUrl}${deal.id}/',
      deal.toJson(),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Deal.fromJson(data);
    } else {
      throw Exception('Failed to update deal');
    }
  }

  Future<Deal> updateDealStage(int id, String stage) async {
    final response = await _apiService.patch(
      '${ApiConstants.dealsUrl}$id/update_stage/',
      {'stage': stage},
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Deal.fromJson(data);
    } else {
      throw Exception('Failed to update deal stage');
    }
  }

  Future<void> deleteDeal(int id) async {
    final response = await _apiService.delete('${ApiConstants.dealsUrl}$id/');
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete deal');
    }
  }

  Future<Map<String, dynamic>> getPipeline() async {
    final response = await _apiService.get('${ApiConstants.dealsUrl}pipeline/');
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load pipeline');
    }
  }
}