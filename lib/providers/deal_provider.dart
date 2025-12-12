import 'package:flutter/material.dart';
import 'package:crm_app/models/deal.dart';
import 'package:crm_app/services/deal_service.dart';

class DealProvider with ChangeNotifier {
  final DealService _dealService = DealService();
  List<Deal> _deals = [];
  List<Deal> _filteredDeals = [];
  bool _isLoading = false;
  String? _error;
  String _filterStage = 'all';

  List<Deal> get deals => _filteredDeals;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterStage => _filterStage;

  Future<void> loadDeals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _deals = await _dealService.getDeals();
      _applyFilter();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Deal> createDeal(Deal deal) async {
    try {
      final newDeal = await _dealService.createDeal(deal);
      _deals.insert(0, newDeal);
      _applyFilter();
      notifyListeners();
      return newDeal;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> updateDeal(Deal deal) async {
    try {
      final updatedDeal = await _dealService.updateDeal(deal);
      final index = _deals.indexWhere((d) => d.id == deal.id);
      if (index != -1) {
        _deals[index] = updatedDeal;
        _applyFilter();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> updateDealStage(int id, String stage) async {
    try {
      await _dealService.updateDealStage(id, stage);
      await loadDeals(); // Reload to get updated data
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> deleteDeal(int id) async {
    try {
      await _dealService.deleteDeal(id);
      _deals.removeWhere((deal) => deal.id == id);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  void setFilterStage(String stage) {
    _filterStage = stage;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    if (_filterStage == 'all') {
      _filteredDeals = List.from(_deals);
    } else {
      _filteredDeals = _deals.where((deal) => deal.stage == _filterStage).toList();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}