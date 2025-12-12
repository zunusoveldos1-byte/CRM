import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Deal {
  final int id;
  final String title;
  final String description;
  final int client;
  final double value;
  final String stage;
  final int probability;
  final DateTime? expectedCloseDate;
  final DateTime? closedDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int owner;
  final String? clientName;
  final String? ownerName;
  final int? tasksCount;
  final int? notesCount;

  Deal({
    required this.id,
    required this.title,
    required this.description,
    required this.client,
    required this.value,
    required this.stage,
    required this.probability,
    this.expectedCloseDate,
    this.closedDate,
    required this.createdAt,
    required this.updatedAt,
    required this.owner,
    this.clientName,
    this.ownerName,
    this.tasksCount,
    this.notesCount,
  });

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      client: json['client'],
      value: double.parse(json['value'].toString()),
      stage: json['stage'],
      probability: json['probability'],
      expectedCloseDate: json['expected_close_date'] != null
          ? DateTime.parse(json['expected_close_date'])
          : null,
      closedDate: json['closed_date'] != null
          ? DateTime.parse(json['closed_date'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      owner: json['owner'],
      clientName: json['client_name'],
      ownerName: json['owner_name'],
      tasksCount: json['tasks_count'],
      notesCount: json['notes_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'client': client,
      'value': value,
      'stage': stage,
      'probability': probability,
      'expected_close_date': expectedCloseDate?.toIso8601String(),
    };
  }

  String get formattedValue {
    return '${value.toStringAsFixed(2)} ₽';
  }

  String get stageText {
    const stageMap = {
      'lead': 'Лид',
      'contacted': 'Связались',
      'negotiation': 'Переговоры',
      'contract': 'Договор',
      'closed_won': 'Закрыта успешно',
      'closed_lost': 'Закрыта неуспешно',
    };
    return stageMap[stage] ?? stage;
  }

  Color get stageColor {
    const colorMap = {
      'lead': Colors.blue,
      'contacted': Colors.lightBlue,
      'negotiation': Colors.orange,
      'contract': Colors.green,
      'closed_won': Colors.green,
      'closed_lost': Colors.red,
    };
    return colorMap[stage] ?? Colors.grey;
  }
}