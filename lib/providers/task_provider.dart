import 'package:flutter/material.dart';
import 'package:crm_app/models/task.dart';
import 'package:crm_app/services/task_service.dart';

class TaskProvider with ChangeNotifier {
  final TaskService _taskService = TaskService();
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  bool _isLoading = false;
  String? _error;
  String _filterStatus = 'all';

  List<Task> get tasks => _filteredTasks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterStatus => _filterStatus;

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _taskService.getTasks();
      _applyFilter();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Task> createTask(Task task) async {
    try {
      final newTask = await _taskService.createTask(task);
      _tasks.insert(0, newTask);
      _applyFilter();
      notifyListeners();
      return newTask;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      final updatedTask = await _taskService.updateTask(task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        _applyFilter();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> updateTaskStatus(int id, String status) async {
    try {
      await _taskService.updateTaskStatus(id, status);
      await loadTasks(); // Reload to get updated data
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _taskService.deleteTask(id);
      _tasks.removeWhere((task) => task.id == id);
      _applyFilter();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }

  void setFilterStatus(String status) {
    _filterStatus = status;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    if (_filterStatus == 'all') {
      _filteredTasks = List.from(_tasks);
    } else {
      _filteredTasks = _tasks.where((task) => task.status == _filterStatus).toList();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}