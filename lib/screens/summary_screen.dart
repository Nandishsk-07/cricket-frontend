import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auction_provider.dart';
import '../widgets/glass_card.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({Key? key}) : super(key: key);

  @override
  _SummaryScreenState createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  
  @override
  void initState() {
    super.initState();
    // Force a data refresh when this screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuctionProvider>(context, listen: false).refreshData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AuctionProvider>(context);
    final teams = provider.teams;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Auction Summary', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false),
        ),
      ),
      body: teams.isEmpty 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)))
        : Container(
          padding: const EdgeInsets.all(20),
          child: ListView.builder(
            itemCount: teams.length,
            itemBuilder: (ctx, i) {
              final team = teams[i];
              final soldPlayers = provider.getPlayersByTeam(team.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: GlassCard(
                  borderRadius: 12,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Team Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(team.name, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFFFFD700))),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Spent: ₹${team.totalPurse - team.remainingPurse}', style: const TextStyle(color: Colors.white70)),
                                Text('Balance: ₹${team.remainingPurse}', style: const TextStyle(color: Colors.greenAccent)),
                              ],
                            )
                          ],
                        ),
                        const Divider(color: Colors.white24),
                        
                        // Players List
                        if (soldPlayers.isEmpty)
                          const Padding(padding: EdgeInsets.all(8.0), child: Text("No players purchased.", style: TextStyle(color: Colors.grey)))
                        else
                          ...soldPlayers.map((p) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                const Icon(Icons.person, color: Colors.white54, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text(p.name, style: const TextStyle(color: Colors.white, fontSize: 16))),
                                Text(p.category, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(width: 10),
                                Text("₹${p.soldPrice}", style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )).toList()
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
    );
  }
}