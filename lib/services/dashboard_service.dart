import 'dart:convert';
import 'package:crm_app/models/dashboard_stats.dart';
import 'package:crm_app/services/api_service.dart';
import 'package:crm_app/services/api_constants.dart';

class DashboardService {
  final ApiService _apiService = ApiService();

  Future<DashboardStats> getDashboardStats() async {
    final response = await _apiService.get(ApiConstants.dashboardUrl);
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return DashboardStats.fromJson(data);
    } else {
      throw Exception('Failed to load dashboard stats');
    }
  }
}