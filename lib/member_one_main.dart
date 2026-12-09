import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/member_one_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MemberOneApp());
}

/// Separate test entry point. The team's main.dart/auth flow is untouched.
class MemberOneApp extends StatelessWidget {
  const MemberOneApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Аяыг таа',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: pink, brightness: Brightness.dark),
      scaffoldBackgroundColor: bg,
      useMaterial3: true,
    ),
    home: const MemberOneHome(),
  );
}
