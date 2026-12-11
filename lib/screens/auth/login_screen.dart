import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../services/session.dart';
import '../../widgets/auth_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _gmail = TextEditingController();
  final _password = TextEditingController();
  bool _sembunyi = true;
  bool _loading = false;

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await _api.login(_gmail.text.trim(), _password.text);
      Session.user = user;
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, user.isAdmin ? '/admin' : '/user');
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _gmail.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Masuk',
      subtitle: 'Gunakan akun Gmail yang sudah terdaftar.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _gmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Gmail'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Gmail wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _sembunyi,
              onFieldSubmitted: (_) => _masuk(),
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(_sembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _sembunyi = !_sembunyi),
                ),
              ),
              validator: (v) =>
                  (v == null || v.length < 6) ? 'Password minimal 6 karakter' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _masuk,
              child: _loading ? const BtnSpinner() : const Text('Masuk'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Belum punya akun? Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
