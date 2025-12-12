import 'package:intl/intl.dart';

class Note {
  final int id;
  final String content;
  final int? client;
  final int? deal;
  final int createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdByName;
  final String? clientName;
  final String? dealTitle;

  Note({
    required this.id,
    required this.content,
    this.client,
    this.deal,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.createdByName,
    this.clientName,
    this.dealTitle,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      content: json['content'],
      client: json['client'],
      deal: json['deal'],
      createdBy: json['created_by'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      createdByName: json['created_by_name'],
      clientName: json['client_name'],
      dealTitle: json['deal_title'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'client': client,
      'deal': deal,
    };
  }

  String get formattedCreatedAt {
    return DateFormat('dd.MM.yyyy HH:mm').format(createdAt);
  }

  String get preview {
    if (content.length <= 100) return content;
    return '${content.substring(0, 100)}...';
  }
}