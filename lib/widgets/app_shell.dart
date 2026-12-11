import 'package:flutter/material.dart';

import '../screens/home/profile_screen.dart';
import '../services/api_service.dart';
import '../services/session.dart';
import '../theme/app_theme.dart';

class NavItem {
  final IconData icon;
  final String label;
  final String title;
  const NavItem(this.icon, this.label, this.title);
}

/// Logo laptop sederhana dari bentuk dasar.
class LaptopMark extends StatelessWidget {
  final double size;
  final Color color;
  const LaptopMark({super.key, this.size = 64, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.72,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: color, width: size * 0.06),
                borderRadius: BorderRadius.circular(size * 0.08),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                    margin: EdgeInsets.all(size * 0.08),
                    width: size * 0.3,
                    height: size * 0.06,
                    color: color),
              ),
            ),
          ),
          SizedBox(height: size * 0.04),
          Container(
              height: size * 0.06,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(size))),
        ],
      ),
    );
  }
}

/// Kerangka halaman utama: sidebar di layar lebar, bottom bar di layar sempit.
/// Tab "Profil" otomatis ditambahkan di akhir.
class AppShell extends StatefulWidget {
  final List<NavItem> items;
  final List<Widget> pages;
  const AppShell({super.key, required this.items, required this.pages});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  late final List<NavItem> _items = [
    ...widget.items,
    const NavItem(Icons.person_outline, 'Profil', 'Profil'),
  ];
  late final List<Widget> _pages = [...widget.pages, const ProfileBody()];

  Future<void> _logout() async {
    await ApiService().logout();
    Session.user = null;
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Widget _navTile(int i) {
    final sel = i == _tab;
    final warna = sel ? C.primary : C.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: sel ? C.soft : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _tab = i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              Icon(_items[i].icon, size: 20, color: warna),
              const SizedBox(width: 12),
              Text(_items[i].label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: sel ? C.primary : C.ink)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _sidebar() {
    final u = Session.user;
    final foto = ApiService.fotoUrl(u?.fotoUrl);
    return Container(
      width: 248,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: C.line)),
      ),
      child: Column(
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: C.primary, borderRadius: BorderRadius.circular(10)),
              child: const LaptopMark(size: 22),
            ),
            const SizedBox(width: 10),
            const Text('Laptop Ku',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 28),
          for (var i = 0; i < _items.length; i++) _navTile(i),
          const Spacer(),
          const Divider(color: C.line),
          const SizedBox(height: 8),
          Row(children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: C.soft,
              backgroundImage: foto != null ? NetworkImage(foto) : null,
              onBackgroundImageError: foto != null ? (_, __) {} : null,
              child: foto == null
                  ? const Icon(Icons.person, size: 18, color: C.primary)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u?.name ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(u?.isAdmin == true ? 'Admin' : 'Pelanggan',
                      style: const TextStyle(fontSize: 12, color: C.muted)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Keluar',
              onPressed: _logout,
              icon: const Icon(Icons.logout, size: 20),
            ),
          ]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(index: _tab, children: _pages);

    if (!isWide(context)) {
      return Scaffold(
        appBar: AppBar(title: Text(_items[_tab].title)),
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            for (final i in _items)
              NavigationDestination(icon: Icon(i.icon), label: i.label),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _sidebar(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 28, 32, 12),
                      child: Text(_items[_tab].title,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w800)),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: body,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
