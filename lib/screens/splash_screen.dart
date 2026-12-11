import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/session.dart';
import '../services/token_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  // Kalau token tersimpan & masih valid -> langsung ke beranda sesuai role.
  Future<void> _mulai() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    String tujuan = '/login';
    try {
      final token = await TokenStorage.ambil();
      if (token != null) {
        final user = await ApiService().getProfile();
        Session.user = user;
        tujuan = user.isAdmin ? '/admin' : '/user';
      }
    } catch (_) {
      tujuan = '/login'; // token kadaluarsa / server mati -> login ulang
    }
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, tujuan);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [C.primary, Color(0xFF16276E)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LaptopMark(size: 96),
              SizedBox(height: 20),
              Text('Laptop Ku',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
              SizedBox(height: 28),
              SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}
