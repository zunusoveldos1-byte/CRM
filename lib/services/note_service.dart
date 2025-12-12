import 'dart:convert';
import 'package:crm_app/models/note.dart';
import 'package:crm_app/services/api_service.dart';
import 'package:crm_app/services/api_constants.dart';

class NoteService {
  final ApiService _apiService = ApiService();

  Future<List<Note>> getNotes({int? clientId, int? dealId}) async {
    String url = ApiConstants.notesUrl;
    if (clientId != null) {
      url = '${ApiConstants.notesUrl}?client_id=$clientId';
    } else if (dealId != null) {
      url = '${ApiConstants.notesUrl}?deal_id=$dealId';
    }

    final response = await _apiService.get(url);
    
    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      List<dynamic> data;
      if (responseData is List) {
        data = responseData;
      } else if (responseData is Map && responseData.containsKey('results')) {
        data = responseData['results'];
      } else {
        throw Exception('Unexpected response format for notes');
      }
      return data.map((json) => Note.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load notes');
    }
  }

  Future<Note> createNote(Note note) async {
    final response = await _apiService.post(
      ApiConstants.notesUrl,
      note.toJson(),
    );
    
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Note.fromJson(data);
    } else {
      throw Exception('Failed to create note');
    }
  }

  Future<void> deleteNote(int id) async {
    final response = await _apiService.delete('${ApiConstants.notesUrl}$id/');
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete note');
    }
  }
}