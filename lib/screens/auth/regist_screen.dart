import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../widgets/auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _gmail = TextEditingController();
  final _telp = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _loading = false;

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _api.register(
        name: _nama.text.trim(),
        gmail: _gmail.text.trim(),
        password: _password.text,
        noTelp: _telp.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendaftaran berhasil, silakan login')),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _gmail.dispose();
    _telp.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label,
      {String? Function(String?)? validator, bool obscure = false, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Buat akun',
      subtitle: 'Isi data di bawah untuk mulai memakai Laptop Ku.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_nama, 'Nama',
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null),
            _field(_gmail, 'Gmail',
                type: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Gmail tidak valid' : null),
            _field(_telp, 'No. telepon (opsional)', type: TextInputType.phone),
            _field(_password, 'Password',
                obscure: true,
                validator: (v) => (v == null || v.length < 6) ? 'Minimal 6 karakter' : null),
            _field(_konfirmasi, 'Konfirmasi password',
                obscure: true,
                validator: (v) => v != _password.text ? 'Password tidak sama' : null),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _loading ? null : _daftar,
              child: _loading ? const BtnSpinner() : const Text('Daftar'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Sudah punya akun? Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
