import 'dart:convert';
import 'package:crm_app/models/task.dart';
import 'package:crm_app/services/api_service.dart';
import 'package:crm_app/services/api_constants.dart';

class TaskService {
  final ApiService _apiService = ApiService();

  Future<List<Task>> getTasks() async {
    final response = await _apiService.get(ApiConstants.tasksUrl);
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      List<dynamic> data;
      if (responseData is List) {
        data = responseData;
      } else if (responseData is Map && responseData.containsKey('results')) {
        data = responseData['results'];
      } else {
        throw Exception('Unexpected response format for tasks');
      }
      return data.map((json) => Task.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<Task> getTask(int id) async {
    final response = await _apiService.get('${ApiConstants.tasksUrl}$id/');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data);
    } else {
      throw Exception('Failed to load task');
    }
  }

  Future<Task> createTask(Task task) async {
    final response = await _apiService.post(
      ApiConstants.tasksUrl,
      task.toJson(),
    );
    
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data);
    } else {
      throw Exception('Failed to create task');
    }
  }

  Future<Task> updateTask(Task task) async {
    final response = await _apiService.put(
      '${ApiConstants.tasksUrl}${task.id}/',
      task.toJson(),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data);
    } else {
      throw Exception('Failed to update task');
    }
  }

  Future<Task> updateTaskStatus(int id, String status) async {
    final response = await _apiService.patch(
      '${ApiConstants.tasksUrl}$id/update_status/',
      {'status': status},
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data);
    } else {
      throw Exception('Failed to update task status');
    }
  }

  Future<void> deleteTask(int id) async {
    final response = await _apiService.delete('${ApiConstants.tasksUrl}$id/');
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete task');
    }
  }
}