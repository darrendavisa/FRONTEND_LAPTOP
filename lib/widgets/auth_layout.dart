import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_shell.dart';

class BtnSpinner extends StatelessWidget {
  const BtnSpinner({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white));
}

/// Layout login/daftar: dua kolom di laptop (panel merek + form), satu kolom di HP.
class AuthLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const AuthLayout(
      {super.key, required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!wide)
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: C.primary, borderRadius: BorderRadius.circular(12)),
                      child: const LaptopMark(size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Text('Laptop Ku',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                ),
              Text(title,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: C.muted)),
              const SizedBox(height: 28),
              child,
            ],
          ),
        ),
      ),
    );

    if (!wide) return Scaffold(backgroundColor: Colors.white, body: SafeArea(child: form));

    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(children: [
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(56),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.primary, Color(0xFF16276E)],
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LaptopMark(size: 180),
                SizedBox(height: 48),
                Text('Cari laptop yang pas,\ncek stoknya langsung.',
                    style: TextStyle(
                        fontSize: 40,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                SizedBox(height: 16),
                Text('Harga, spesifikasi, dan cabang toko ada di satu tempat.',
                    style: TextStyle(fontSize: 16, color: Colors.white70)),
              ],
            ),
          ),
        ),
        Expanded(flex: 4, child: form),
      ]),
    );
  }
}
