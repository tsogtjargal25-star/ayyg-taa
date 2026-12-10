import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService().register(_name.text.trim(), _email.text.trim(), _pass.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AuthService.message(e))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Бүртгүүлэх')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _form,
              child: Column(children: [
                const Icon(Icons.person_add_alt_1, size: 56, color: TuneColors.orange),
                const SizedBox(height: 12),
                const Text('Шинэ бүртгэл', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Хэрэглэгчийн нэр'),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    return (t.length < 2 || t.length > 30) ? '2–30 тэмдэгт оруулна уу' : null;
                  },
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pass2,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Нууц үг давтах'),
                  validator: (v) => v != _pass.text ? 'Нууц үг таарахгүй байна' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: TunePrimaryButton(
                      onPressed: _loading ? null : _register,
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Бүртгүүлэх'),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
