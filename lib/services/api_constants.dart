class ApiConstants {
  static const String baseUrl = 'https://siztone.pythonanywhere.com/api';
  
  // Auth
  static const String loginUrl = '$baseUrl/api/token/';
  static const String refreshTokenUrl = '$baseUrl/api/token/refresh/';
  
  // Endpoints
  static const String clientsUrl = '$baseUrl/clients/';
  static const String dealsUrl = '$baseUrl/deals/';
  static const String tasksUrl = '$baseUrl/tasks/';
  static const String notesUrl = '$baseUrl/notes/';
  static const String contactsUrl = '$baseUrl/contacts/';
  static const String dashboardUrl = '$baseUrl/dashboard/';
}