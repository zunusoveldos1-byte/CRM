import 'package:intl/intl.dart';

class Client {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int owner;
  final int? dealsCount;
  final int? notesCount;
  final String? ownerName;

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.owner,
    this.dealsCount,
    this.notesCount,
    this.ownerName,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'] ?? '',
      company: json['company'] ?? '',
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      owner: json['owner'],
      dealsCount: json['deals_count'],
      notesCount: json['notes_count'],
      ownerName: json['owner_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'status': status,
    };
  }

  String get formattedCreatedAt {
    return DateFormat('dd.MM.yyyy HH:mm').format(createdAt);
  }

  String get statusText {
    const statusMap = {
      'lead': 'Лид',
      'active': 'Активный',
      'inactive': 'Неактивный',
      'former': 'Бывший клиент',
    };
    return statusMap[status] ?? status;
  }
}