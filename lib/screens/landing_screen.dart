import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auction_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/custom_button.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({Key? key}) : super(key: key);

  @override
  _LandingScreenState createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final _roomNameController = TextEditingController();
  final _adminNameController = TextEditingController();
  final _joinCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AuctionProvider>(context, listen: false);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [Color(0xFF2A2A2A), Color(0xFF0F0F0F)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('League Auctioneer', style: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 10),
                Text('Start your league auction in seconds.', style: GoogleFonts.inter(color: Colors.grey)),
                const SizedBox(height: 50),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    // Create Room
                    SizedBox(
                      width: 350,
                      height: 400,
                      child: GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Create Room', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFFFD700))),
                              const SizedBox(height: 20),
                              _buildInput('Room Name', _roomNameController),
                              const SizedBox(height: 15),
                              _buildInput('Admin Name', _adminNameController),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                child: CustomButton(
                                  text: 'Create Room →',
                                  onPressed: () async {
                                    bool success = await provider.createRoom(_roomNameController.text, _adminNameController.text);
                                    if (success) {
                                      Navigator.pushNamed(context, '/admin');
                                    }
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Join Room
                    SizedBox(
                      width: 350,
                      height: 400,
                      child: GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Join Room', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFFFFD700))),
                              const SizedBox(height: 20),
                              _buildInput('Room Code', _joinCodeController),
                              const Spacer(),
                              SizedBox(
                                width: double.infinity,
                                child: CustomButton(
                                  text: 'Join Auction ≫',
                                  isOutline: true,
                                  onPressed: () async {
                                    bool success = await provider.joinRoom(_joinCodeController.text);
                                    if (success) {
                                      Navigator.pushNamed(context, '/auction');
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room not found')));
                                    }
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
        )
      ],
    );
  }
}

