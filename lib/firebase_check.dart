import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const FirebaseCheck(),
    ),
  );
}

class FirebaseCheck extends StatefulWidget {
  const FirebaseCheck({super.key});

  @override
  State<FirebaseCheck> createState() =>
      _FirebaseCheckState();
}

class _FirebaseCheckState extends State<FirebaseCheck> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String result = '';
  bool loading = false;

  Future<void> checkConnection() async {
    setState(() {
      loading = true;
      result = 'Connecting...';
    });

    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      passwordController.clear();

      if (!mounted) return;

      setState(() {
        result = 'AUTHENTICATION SUCCESS\n'
            'Reading Firestore...';
      });

      final snapshot = await FirebaseFirestore.instance
          .collection('songs')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 20));

      String output = 'AUTHENTICATION SUCCESS\n'
          'DATABASE CONNECTED\n\n'
          'Project: ${Firebase.app().options.projectId}\n'
          'Songs retrieved: ${snapshot.docs.length}\n\n';

      for (final doc in snapshot.docs) {
        final data = doc.data();

        output += '${data['title']} - '
            '${data['artistName']}\n';
      }

      if (!mounted) return;

      setState(() {
        result = output;
      });
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          result = 'AUTH ERROR\n${e.code}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          result = 'DATABASE ERROR\n$e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Connection Test'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : checkConnection,
              child: const Text('CONNECT DATABASE'),
            ),
            const SizedBox(height: 24),
            if (loading)
              const CircularProgressIndicator(),
            const SizedBox(height: 20),
            SelectableText(
              result,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}