import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
// Make sure this file exists from configuring flutterfire configure
import 'firebase_options.dart'; 
import 'views/splash_view.dart';

void main() async {
  // Required for async operations before runApp, like Firebase init
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for Indonesian
  await initializeDateFormatting('id_ID', null);
  
  // Initialize Firebase using the generated DefaultFirebaseOptions
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const GreenliApp());
}

class GreenliApp extends StatelessWidget {
  const GreenliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenLI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D805F)),
        useMaterial3: true,
        // Apply Poppins globally as requested
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const SplashView(),
    );
  }
}

