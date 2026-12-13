import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'services/authentication_service.dart';

const blush = Color(0xFFF6E5E8);
const rose = Color(0xFFB85C72);
const ink = Color(0xFF33252A);
const mutedInk = Color(0xFF89777D);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GlowBeautyApp());
}

class GlowBeautyApp extends StatelessWidget {
  const GlowBeautyApp({super.key, this.authenticationRepository});

  final AuthenticationRepository? authenticationRepository;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: rose,
      primary: rose,
      surface: const Color(0xFFFFFCFB),
    );
    return MaterialApp(
      title: 'GlowBeauty',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFFFFCFB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFCFB),
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: ink,
          displayColor: ink,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: blush.withValues(alpha: 0.45),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: SplashScreen(authenticationRepository: authenticationRepository),
    );
  }
}
