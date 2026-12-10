import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  void _snack(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService().login(_email.text.trim(), _pass.text);
    } on FirebaseAuthException catch (e) {
      _snack(AuthService.message(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgot() async {
    final ctl = TextEditingController(text: _email.text.trim());
    final email = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Нууц үг сэргээх'),
        content: TextField(
          controller: ctl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Бүртгэлтэй имэйл'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.pop(context, ctl.text.trim()), child: const Text('Илгээх')),
        ],
      ),
    );
    ctl.dispose();
    if (email == null || !email.contains('@')) return;
    try {
      await AuthService().sendPasswordReset(email);
      _snack('Сэргээх холбоосыг имэйлд илгээлээ');
    } on FirebaseAuthException catch (e) {
      _snack(AuthService.message(e));
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                child: Column(children: [
                  const Icon(Icons.music_note, size: 72, color: TuneColors.orange),
                  const Text('АЯЫГ ТАА', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: TuneColors.orange)),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Имэйл'),
                    validator: (v) => (v == null || !v.contains('@')) ? 'Имэйл оруулна уу' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pass,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Нууц үг'),
                    validator: (v) => (v == null || v.length < 6) ? 'Хамгийн багадаа 6 тэмдэгт' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: TunePrimaryButton(
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Нэвтрэх'),
                    ),
                  ),
                  TextButton(onPressed: _forgot, child: const Text('Нууц үг мартсан?')),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: const Text('Бүртгүүлэх'),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
