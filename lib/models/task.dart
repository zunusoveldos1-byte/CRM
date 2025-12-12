import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Task {
  final int id;
  final String title;
  final String description;
  final int? deal;
  final int? client;
  final int? assignedTo;
  final DateTime? dueDate;
  final String priority;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int owner;
  final String? clientName;
  final String? dealTitle;
  final String? assignedToName;
  final String? ownerName;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.deal,
    this.client,
    this.assignedTo,
    this.dueDate,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.owner,
    this.clientName,
    this.dealTitle,
    this.assignedToName,
    this.ownerName,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      deal: json['deal'],
      client: json['client'],
      assignedTo: json['assigned_to'],
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      priority: json['priority'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      owner: json['owner'],
      clientName: json['client_name'],
      dealTitle: json['deal_title'],
      assignedToName: json['assigned_to_name'],
      ownerName: json['owner_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'deal': deal,
      'client': client,
      'assigned_to': assignedTo,
      'due_date': dueDate?.toIso8601String(),
      'priority': priority,
      'status': status,
    };
  }

  String get priorityText {
    const priorityMap = {
      'low': 'Низкий',
      'medium': 'Средний',
      'high': 'Высокий',
      'urgent': 'Срочный',
    };
    return priorityMap[priority] ?? priority;
  }

  String get statusText {
    const statusMap = {
      'todo': 'К выполнению',
      'in_progress': 'В работе',
      'done': 'Выполнено',
      'cancelled': 'Отменено',
    };
    return statusMap[status] ?? status;
  }

  Color get statusColor {
    const colorMap = {
      'todo': Colors.grey,
      'in_progress': Colors.blue,
      'done': Colors.green,
      'cancelled': Colors.red,
    };
    return colorMap[status] ?? Colors.grey;
  }

  Color get priorityColor {
    const colorMap = {
      'low': Colors.green,
      'medium': Colors.orange,
      'high': Colors.red,
      'urgent': Colors.purple,
    };
    return colorMap[priority] ?? Colors.grey;
  }

  String get formattedDueDate {
    if (dueDate == null) return 'Без срока';
    return DateFormat('dd.MM.yyyy HH:mm').format(dueDate!);
  }

  bool get isOverdue {
    if (dueDate == null) return false;
    if (status == 'done' || status == 'cancelled') return false;
    return dueDate!.isBefore(DateTime.now());
  }
}