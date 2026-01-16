import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auction_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_button.dart';

class AuctionScreen extends StatefulWidget {
  const AuctionScreen({Key? key}) : super(key: key);

  @override
  _AuctionScreenState createState() => _AuctionScreenState();
}

class _AuctionScreenState extends State<AuctionScreen> {
  String? _selectedMyTeamId;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AuctionProvider>(context);
    final state = provider.state;
    final currentPlayer = state.currentPlayer;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black54,
        title: Text('Auction Live: ${provider.room?.name ?? ""}', style: GoogleFonts.inter()),
        actions: [
          // Show Team Selector ONLY if NOT Admin
          if (!provider.isAdmin)
             DropdownButton<String>(
              hint: const Text('Select Your Team', style: TextStyle(color: Colors.white)),
              value: _selectedMyTeamId,
              dropdownColor: Colors.grey[900],
              style: const TextStyle(color: Colors.white),
              items: provider.teams.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))).toList(),
              onChanged: (v) => setState(() => _selectedMyTeamId = v),
            ),
          const SizedBox(width: 20),
        ],
      ),
      body: Row(
        children: [
          // 1. Logs (Left)
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: GlassCard(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('Bid Log', style: GoogleFonts.inter(color: Colors.grey)),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: provider.logs.length,
                        itemBuilder: (ctx, i) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Text(provider.logs[i], style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Stage (Center)
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GlassCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- CASE A: NO PLAYER ON SCREEN ---
                    if (currentPlayer == null) ...[
                      const Icon(Icons.hourglass_empty, size: 60, color: Colors.white24),
                      const SizedBox(height: 20),
                      
                      // Dynamic Status Text
                      Text(
                        provider.pendingCount > 0 
                            ? (provider.isAdmin ? "Ready for next player?" : "Waiting for Admin...") 
                            : "Round Complete",
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 24)
                      ),
                      
                      const SizedBox(height: 10),
                      if(provider.pendingCount == 0)
                        Text(
                          "${provider.unsoldCount} Unsold Players remaining",
                          style: const TextStyle(color: Colors.grey),
                        ),

                      const SizedBox(height: 30),
                      
                      // ADMIN CONTROLS
                      if (provider.isAdmin) ...[
                        
                        // 1. Normal "Next Player" (Only if pending players exist)
                        if (provider.pendingCount > 0)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD700),
                              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)
                            ),
                            onPressed: provider.nextPlayer,
                            icon: const Icon(Icons.play_arrow, color: Colors.black),
                            label: const Text('Pick Next Player', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          ),

                        // 2. "Unsold Round" (If no pending, but unsold exist)
                        if (provider.pendingCount == 0 && provider.unsoldCount > 0)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)
                            ),
                            onPressed: () {
                              provider.resetUnsoldPlayers();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unsold players added back to pool!')));
                            },
                            icon: const Icon(Icons.refresh, color: Colors.white),
                            label: const Text('Start Unsold Round', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),

                        // 3. "End Auction" (If no pending AND no unsold)
                        if (provider.pendingCount == 0 && provider.unsoldCount == 0)
                           ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)
                            ),
                            onPressed: () {
                              provider.endAuction();
                              Navigator.pushNamed(context, '/summary');
                            },
                            icon: const Icon(Icons.check_circle, color: Colors.white),
                            label: const Text('Finish Auction & View Summary', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                      ]
                      // VIEWERS see this when auction ends
                      else if (provider.pendingCount == 0 && provider.unsoldCount == 0)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white10,
                            ),
                            onPressed: () => Navigator.pushNamed(context, '/summary'),
                            icon: const Icon(Icons.list, color: Colors.white),
                            label: const Text('View Final Summary', style: TextStyle(color: Colors.white)),
                          ),
                    ] 
                    
                    // --- CASE B: PLAYER IS ON SCREEN ---
                    else ...[
                      const CircleAvatar(radius: 60, backgroundColor: Colors.white10, child: Icon(Icons.person, size: 60, color: Colors.white)),
                      const SizedBox(height: 20),
                      Text(currentPlayer!.name, style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(currentPlayer.category, style: GoogleFonts.inter(fontSize: 18, color: Colors.grey)),
                      const SizedBox(height: 30),
                      
                      // Bid Info
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: [
                            Text('CURRENT BID', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                            Text('₹ ${state.currentBid}', style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.w900, color: const Color(0xFFFFD700))),
                            if (state.highestBidder != null)
                              Text('Held by: ${state.highestBidder!.name}', style: const TextStyle(color: Colors.greenAccent)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Timer
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: state.timer / 30, 
                            strokeWidth: 8,
                            color: state.timer < 10 ? Colors.red : Colors.green,
                          ),
                          Text('${state.timer}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Controls
                      if (provider.isAdmin)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: provider.markUnsold, child: const Text('UNSOLD', style: TextStyle(color: Colors.white))),
                            const SizedBox(width: 10),
                            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: provider.markSold, child: const Text('SOLD', style: TextStyle(color: Colors.white))),
                            const SizedBox(width: 10),
                            // Only show Next Player if current round is over (sold/unsold) or just to skip
                            OutlinedButton(onPressed: provider.nextPlayer, child: const Text('Next Player →', style: TextStyle(color: Colors.white))),
                          ],
                        )
                      else
                        SizedBox(
                          width: 200,
                          child: CustomButton(
                            text: 'BID + ₹50k',
                            onPressed: () {
                              if (_selectedMyTeamId == null) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select your team first!')));
                                return;
                              }
                              provider.placeBid(_selectedMyTeamId!);
                            },
                          ),
                        )
                    ],
                  ],
                ),
              ),
            ),
          ),

          // 3. Leaderboard (Right)
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: GlassCard(
                child: Column(
                  children: [
                     Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text('Leaderboard', style: GoogleFonts.inter(color: Colors.grey)),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: provider.teams.length,
                        itemBuilder: (ctx, i) {
                          final t = provider.teams[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 5),
                            padding: const EdgeInsets.all(8),
                            color: Colors.white.withOpacity(0.05),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Squad: ${t.rosterCount}/${t.maxPlayers}', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                    Text('₹${t.remainingPurse}', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 12)),
                                  ],
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
