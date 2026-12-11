import 'package:flutter/material.dart';

import '../../models/laptop_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class LaptopDetailScreen extends StatelessWidget {
  final Laptop laptop;
  const LaptopDetailScreen({super.key, required this.laptop});

  @override
  Widget build(BuildContext context) {
    final url = ApiService.fotoUrl(laptop.imageUrl);
    const placeholder = Center(child: Icon(Icons.laptop_mac, size: 96, color: C.primary));

    final foto = AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: ColoredBox(
          color: C.soft,
          child: url == null
              ? placeholder
              : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
        ),
      ),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(laptop.brandName.isEmpty ? '-' : laptop.brandName,
            style: const TextStyle(color: C.muted, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(laptop.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Text(rupiah(laptop.price),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: C.primary)),
        const SizedBox(height: 12),
        stokPill(laptop.stok),
        const SizedBox(height: 28),
        const Text('Spesifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(laptop.spek.isEmpty ? 'Belum ada spesifikasi.' : laptop.spek,
            style: const TextStyle(height: 1.6)),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Detail laptop')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: isWide(context)
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 5, child: foto),
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: info),
                  ])
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [foto, const SizedBox(height: 20), info]),
          ),
        ),
      ),
    );
  }
}
