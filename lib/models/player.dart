class Player {
  final String id;
  final String name;
  final String category;
  final int basePrice;
  final String status;
  final String? soldTo;
  final int? soldPrice;

  Player({
    required this.id,
    required this.name,
    required this.category,
    required this.basePrice,
    required this.status,
    this.soldTo,
    this.soldPrice,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      basePrice: json['basePrice'] ?? 0,
      status: json['status'] ?? 'pending',
      soldTo: json['soldTo'],
      soldPrice: json['soldPrice'],
    );
  }
}
