import 'package:flutter/material.dart';
import 'package:crm_app/models/client.dart';
import 'package:crm_app/services/client_service.dart';

class ClientProvider with ChangeNotifier {
  final ClientService _clientService = ClientService();
  List<Client> _clients = [];
  bool _isLoading = false;
  String? _error;

  List<Client> get clients => _clients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadClients() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _clients = await _clientService.getClients();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Client> createClient(Client client) async {
    try {
        final newClient = await _clientService.createClient(client);
        _clients.insert(0, newClient);
        notifyListeners();
        return newClient; // теперь корректно
    } catch (e) {
        _error = e.toString();
        notifyListeners();
        throw e;
    }
}


  Future<void> updateClient(Client client) async {
    try {
      final updatedClient = await _clientService.updateClient(client);
      final index = _clients.indexWhere((c) => c.id == client.id);
      if (index != -1) {
        _clients[index] = updatedClient;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> deleteClient(int id) async {
    try {
      await _clientService.deleteClient(id);
      _clients.removeWhere((client) => client.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}