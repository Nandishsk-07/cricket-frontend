import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auction_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_button.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // Controllers
  final _teamNameCtrl = TextEditingController();
  final _teamPurseCtrl = TextEditingController(text: '10000000');
  
  final _playerNameCtrl = TextEditingController();
  final _playerPriceCtrl = TextEditingController(text: '200000');
  String _selectedCategory = 'Batsman';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AuctionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Admin Panel (Code: ${provider.room?.code})', style: GoogleFonts.inter()),
        actions: [
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.logout))
        ],
      ),
      body: Row(
        children: [
          // 1. Teams Panel
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Teams', style: GoogleFonts.inter(fontSize: 20, color: const Color(0xFFFFD700))),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _miniInput(_teamNameCtrl, 'Name')),
                          const SizedBox(width: 5),
                          Expanded(child: _miniInput(_teamPurseCtrl, 'Purse')),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Color(0xFFFFD700)),
                            onPressed: () {
                              provider.addTeam(_teamNameCtrl.text, int.parse(_teamPurseCtrl.text));
                              _teamNameCtrl.clear();
                            },
                          )
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Expanded(
                        child: ListView.builder(
                          itemCount: provider.teams.length,
                          itemBuilder: (ctx, i) {
                            final t = provider.teams[i];
                            return ListTile(
                              title: Text(t.name, style: const TextStyle(color: Colors.white)),
                              trailing: Text('₹${t.totalPurse}', style: const TextStyle(color: Colors.grey)),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // 2. Players Panel
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Players', style: GoogleFonts.inter(fontSize: 20, color: const Color(0xFFFFD700))),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _miniInput(_playerNameCtrl, 'Name')),
                          const SizedBox(width: 5),
                          DropdownButton<String>(
                            value: _selectedCategory,
                            dropdownColor: Colors.grey[900],
                            style: const TextStyle(color: Colors.white),
                            items: ['Batsman', 'Bowler', 'All-Rounder', 'Keeper'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (v) => setState(() => _selectedCategory = v!),
                          ),
                          const SizedBox(width: 5),
                          Expanded(child: _miniInput(_playerPriceCtrl, 'Base')),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Color(0xFFFFD700)),
                            onPressed: () {
                              provider.addPlayer(_playerNameCtrl.text, _selectedCategory, int.parse(_playerPriceCtrl.text));
                              _playerNameCtrl.clear();
                            },
                          )
                        ],
                      ),
                      const Divider(color: Colors.white24),
                      Expanded(
                        child: ListView.builder(
                          itemCount: provider.players.length,
                          itemBuilder: (ctx, i) {
                            final p = provider.players[i];
                            return ListTile(
                              title: Text(p.name, style: const TextStyle(color: Colors.white)),
                              subtitle: Text(p.category, style: const TextStyle(color: Colors.grey)),
                              trailing: Text('₹${p.basePrice}', style: const TextStyle(color: Color(0xFFFFD700))),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFFD700),
        onPressed: () async {
          await provider.startAuction();
          Navigator.pushNamed(context, '/auction');
        },
        label: const Text('START AUCTION', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.play_arrow, color: Colors.black),
      ),
    );
  }

  Widget _miniInput(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        isDense: true,
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
      ),
    );
  }
}
