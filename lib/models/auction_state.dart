import 'player.dart';
import 'team.dart';

class AuctionState {
  final Player? currentPlayer;
  final int currentBid;
  final Team? highestBidder;
  final int timer;
  final String phase; // 'idle', 'bidding', 'sold', 'unsold'

  AuctionState({
    this.currentPlayer,
    this.currentBid = 0,
    this.highestBidder,
    this.timer = 30,
    this.phase = 'idle',
  });

  factory AuctionState.fromJson(Map<String, dynamic> json, List<Team> teams) {
    // Helper to find team object by ID/Name if needed
    Team? bidder;
    if (json['highestBidder'] != null) {
      final bidderId = json['highestBidder']['id'];
      try {
        bidder = teams.firstWhere((t) => t.id == bidderId);
      } catch (e) {
        // Fallback if team not found in local list
        bidder = Team(
          id: bidderId,
          name: json['highestBidder']['name'] ?? 'Unknown',
          totalPurse: 0,
          remainingPurse: 0,
          rosterCount: 0,
          maxPlayers: 0
        );
      }
    }

    return AuctionState(
      currentPlayer: json['currentPlayer'] != null ? Player.fromJson(json['currentPlayer']) : null,
      currentBid: json['currentBid'] ?? 0,
      highestBidder: bidder,
      timer: json['timer'] ?? 30,
      phase: json['phase'] ?? 'idle',
    );
  }
}
