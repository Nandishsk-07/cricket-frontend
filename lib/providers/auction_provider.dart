import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/room.dart';
import '../models/team.dart';
import '../models/player.dart';
import '../models/auction_state.dart';

class AuctionProvider with ChangeNotifier {
  // --- Configuration ---
  final String baseUrl = 'https://cricket-auction-server-1n0y.onrender.com';
  late IO.Socket socket;

  Room? _room;
  List<Team> _teams = [];
  List<Player> _players = [];
  AuctionState _state = AuctionState();
  List<String> _logs = [];
  bool _isAdmin = false;
  
  // --- Loading State ---
  bool _isLoading = false; // Tracks if a network request is in progress
  
  // Getters
  Room? get room => _room;
  List<Team> get teams => _teams;
  List<Player> get players => _players;
  AuctionState get state => _state;
  List<String> get logs => _logs;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading; // Getter for the UI to show a spinner

  // Helpers for Counts
  int get pendingCount => _players.where((p) => p.status == 'pending').length;
  int get unsoldCount => _players.where((p) => p.status == 'unsold').length;
  
  List<Player> getPlayersByTeam(String teamId) {
    return _players.where((p) => p.soldTo == teamId).toList();
  }

  AuctionProvider() {
    _initSocket();
  }

  void _initSocket() {
    socket = IO.io(baseUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect() 
      .build()
    );

    socket.onConnect((_) => print('✅ Connected to Socket Server'));
    
    socket.on('auction:sync', (data) {
      if (data != null) {
        _state = AuctionState.fromJson(data, _teams);
        notifyListeners();
      }
    });

    socket.on('player:new', (data) {
      if (data != null) {
        final player = Player.fromJson(data['player']);
        _state = AuctionState(
          currentPlayer: player,
          currentBid: data['currentBid'],
          timer: data['timer'],
          phase: 'bidding',
          highestBidder: null,
        );
        _addLog("⏩ Next Player: ${player.name}");
        notifyListeners();
      }
    });

    socket.on('bid:update', (data) {
      if (data != null) {
        Team? bidder;
        try {
           bidder = _teams.firstWhere((t) => t.id == data['bidder']['id']);
        } catch (_) {}
        
        _state = AuctionState(
          currentPlayer: _state.currentPlayer,
          currentBid: data['amount'],
          timer: data['timer'],
          phase: 'bidding',
          highestBidder: bidder ?? Team(
            id: data['bidder']['id'], 
            name: data['bidder']['name'], 
            totalPurse: 0, remainingPurse: 0, rosterCount: 0, maxPlayers: 0
          ),
        );
        _addLog("🔨 Bid: ₹${data['amount']} by ${data['bidder']['name']}");
        notifyListeners();
      }
    });

    socket.on('timer:tick', (data) {
      _state = AuctionState(
        currentPlayer: _state.currentPlayer,
        currentBid: _state.currentBid,
        highestBidder: _state.highestBidder,
        timer: data,
        phase: _state.phase,
      );
      notifyListeners();
    });

    socket.on('player:result', (data) {
      if (data != null) {
        String status = data['status'];
        Player p = Player.fromJson(data['player']);
        String logMsg = status == 'sold' 
            ? "✅ ${p.name} SOLD to ${data['teamName']} for ₹${data['price']}" 
            : "❌ ${p.name} UNSOLD";
            
        _addLog(logMsg);
        
        _state = AuctionState(
          currentPlayer: null,
          currentBid: 0,
          phase: 'idle',
          timer: 30
        );

        refreshData(); 
      }
    });

    socket.on('bid:error', (msg) => _addLog("⚠️ Error: $msg"));
    socket.on('data:refresh', (_) => refreshData());
    socket.on('auction:finished', (_) => notifyListeners());
  }

  void _addLog(String msg) {
    _logs.insert(0, "[${DateTime.now().toLocal().toString().split(' ')[1].substring(0,8)}] $msg");
    notifyListeners();
  }

  // --- API Methods ---
  Future<bool> createRoom(String roomName, String adminName) async {
    _isLoading = true; // Start loading indicator
    notifyListeners();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/rooms/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'roomName': roomName, 'adminName': adminName}),
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        _room = Room.fromJson(data['room']);
        _isAdmin = true;
        await _connectRoom(_room!.code);
        return true;
      }
    } catch (e) {
      print("Create Room Error: $e");
    } finally {
      _isLoading = false; // Ensure loading stops
      notifyListeners();
    }
    return false;
  }

  Future<bool> joinRoom(String code) async {
    _isLoading = true; // Start loading indicator
    notifyListeners();
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/rooms/join'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'code': code}),
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        _room = Room.fromJson(data['room']);
        _isAdmin = false;
        await _connectRoom(_room!.code);
        return true;
      }
    } catch (e) {
      print("Join Room Error: $e");
    } finally {
      _isLoading = false; // Ensure loading stops
      notifyListeners();
    }
    return false;
  }

  Future<void> _connectRoom(String code) async {
    if (!socket.connected) socket.connect();
    socket.emit('room:join', code);
    await refreshData();
  }

  // --- The Fixed Refresh Logic ---
  Future<void> refreshData() async {
    if (_room == null) return;
    
    try {
      final tRes = await http.get(Uri.parse('$baseUrl/api/admin/${_room!.code}/teams'));
      final pRes = await http.get(Uri.parse('$baseUrl/api/admin/${_room!.code}/players'));
      
      if (tRes.statusCode == 200 && pRes.statusCode == 200) {
        final tData = jsonDecode(tRes.body) as List;
        final pData = jsonDecode(pRes.body) as List;

        _teams = tData.map((e) => Team.fromJson(e)).toList();
        _players = pData.map((e) => Player.fromJson(e)).toList();
        notifyListeners();
        print("📊 Data Refreshed: ${_teams.length} teams, ${_players.length} players");
      }
    } catch (e) {
      print("Refresh Data Error: $e");
    }
  }

  // --- Actions ---
  Future<void> addTeam(String name, int purse) async {
    if (_room == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      await http.post(
        Uri.parse('$baseUrl/api/admin/${_room!.code}/teams'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'totalPurse': purse}),
      );
      await refreshData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPlayer(String name, String category, int price) async {
    if (_room == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      await http.post(
        Uri.parse('$baseUrl/api/admin/${_room!.code}/players'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'category': category, 'basePrice': price}),
      );
      await refreshData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startAuction() async {
    if (_room == null) return;
    await http.post(Uri.parse('$baseUrl/api/admin/${_room!.code}/start'));
    socket.emit('auction:start', _room!.code);
  }

  void nextPlayer() => socket.emit('player:next', _room!.code);
  void markSold() => socket.emit('player:sold', _room!.code);
  void markUnsold() => socket.emit('player:unsold', _room!.code);
  void resetUnsoldPlayers() => socket.emit('player:reset_unsold', _room!.code);
  void endAuction() => socket.emit('auction:end', _room!.code);

  void placeBid(String teamId) {
    if (_room == null) return;
    socket.emit('bid:place', {'roomCode': _room!.code, 'teamId': teamId});
  }
}
