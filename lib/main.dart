import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/auction_provider.dart';
import 'screens/landing_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/auction_screen.dart';
import 'screens/summary_screen.dart'; // Import the new summary screen

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuctionProvider()),
      ],
      child: MaterialApp(
        title: 'Cricket Auction Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFF0F0F0F),
          primaryColor: const Color(0xFFFFD700),
          textTheme: GoogleFonts.interTextTheme(),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFFD700),
            secondary: Color(0xFF2ECC71),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LandingScreen(),
          '/admin': (context) => const AdminScreen(),
          '/auction': (context) => const AuctionScreen(),
          '/summary': (context) => const SummaryScreen(), // New Route added here
        },
      ),
    );
  }
}
