import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'screens/member_one_ui.dart' show bg, pink;

/// 2-р гишүүний бүрэн оролт (Auth + Six Clues + Чансаа + Профайл).
/// Ажиллуулах: flutter run -d chrome -t lib/member_two_main.dart
/// main.dart-ыг 1-р гишүүнтэй тохирсны дараа л өөрчилнө.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MemberTwoApp());
}

class MemberTwoApp extends StatelessWidget {
  const MemberTwoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Аяыг таа',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: pink, brightness: Brightness.dark),
        scaffoldBackgroundColor: bg,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return snap.hasData ? const AppShell() : const LoginScreen();
        },
      ),
    );
  }
}
