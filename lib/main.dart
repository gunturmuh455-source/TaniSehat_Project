import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tanisehat/screens/home_screen.dart';
import 'package:tanisehat/screens/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sinkronkan katalog dari backend saat aplikasi dibuka; data demo tetap tersedia
  // bila backend belum aktif.
  AppState.I.loadProducts();
  runApp(const TaniSehatApp());
}

class TaniSehatApp extends StatelessWidget {
  const TaniSehatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaniSehat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}