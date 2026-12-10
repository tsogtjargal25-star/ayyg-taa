import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'member_one/member_one_ui.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp(useFirebase: true));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.useFirebase = false});
  final bool useFirebase;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Аяыг таа',
    debugShowCheckedModeBanner: false,
    theme: buildTuneTheme(),
    home: useFirebase ? StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.hasData ? AppShell(key: ValueKey(snap.data!.uid)) : const LoginScreen();
      },
    ) : const MemberOneHome(),
  );
}
