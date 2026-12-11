import 'package:flutter/material.dart';

import '../../widgets/app_shell.dart';
import '../shared/cabang_list_view.dart';
import '../shared/laptop_list_view.dart';

/// Antarmuka PELANGGAN: hanya bisa melihat (laptop, toko, profil).
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShell(
      items: [
        NavItem(Icons.laptop_mac, 'Laptop', 'Katalog laptop'),
        NavItem(Icons.store_outlined, 'Toko', 'Toko kami'),
      ],
      pages: [LaptopListView(), CabangListView()],
    );
  }
}
