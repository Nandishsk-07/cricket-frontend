class Team {
  final String id;
  final String name;
  final int totalPurse;
  final int remainingPurse;
  final int rosterCount;
  final int maxPlayers;

  Team({
    required this.id,
    required this.name,
    required this.totalPurse,
    required this.remainingPurse,
    required this.rosterCount,
    required this.maxPlayers,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      totalPurse: json['totalPurse'] ?? 0,
      remainingPurse: json['remainingPurse'] ?? 0,
      rosterCount: json['rosterCount'] ?? 0,
      maxPlayers: json['maxPlayers'] ?? 15,
    );
  }
}
