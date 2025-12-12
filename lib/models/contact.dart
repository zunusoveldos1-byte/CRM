class Contact {
  final int id;
  final int client;
  final String name;
  final String position;
  final String email;
  final String phone;
  final bool isPrimary;

  Contact({
    required this.id,
    required this.client,
    required this.name,
    required this.position,
    required this.email,
    required this.phone,
    required this.isPrimary,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      client: json['client'],
      name: json['name'],
      position: json['position'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      isPrimary: json['is_primary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client': client,
      'name': name,
      'position': position,
      'email': email,
      'phone': phone,
      'is_primary': isPrimary,
    };
  }
}