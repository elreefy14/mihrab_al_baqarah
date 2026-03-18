import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MihrabAlBaqarahApp());
}

class MihrabAlBaqarahApp extends StatelessWidget {
  const MihrabAlBaqarahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'محراب البقرة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1628),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          secondary: Color(0xFF2563EB),
          surface: Color(0xFF1E3A5F),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF0D1F3C),
          titleTextStyle: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        textTheme: GoogleFonts.cairoTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
