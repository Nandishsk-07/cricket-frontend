class Room {
  final String code;
  final String name;
  final String createdBy;
  final String status;

  Room({
    required this.code,
    required this.name,
    required this.createdBy,
    required this.status,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      createdBy: json['createdBy'] ?? '',
      status: json['status'] ?? 'setup',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'createdBy': createdBy,
      'status': status,
    };
  }
}
