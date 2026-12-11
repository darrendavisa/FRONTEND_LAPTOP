import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/brand_model.dart';
import '../../models/laptop_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/form_dialog.dart';
import '../admin/laptop_form_screen.dart';
import 'laptop_detail_screen.dart';

/// Daftar laptop dengan pencarian, filter brand, dan scroll tanpa batas.
/// admin == true: ada tombol tambah + menu ubah/hapus. admin == false: lihat saja.
class LaptopListView extends StatefulWidget {
  final bool admin;
  const LaptopListView({super.key, this.admin = false});

  @override
  State<LaptopListView> createState() => _LaptopListViewState();
}

class _LaptopListViewState extends State<LaptopListView> {
  final _api = ApiService();
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;

  List<Laptop> _items = [];
  List<Brand> _brands = [];
  int? _brandId;
  String _q = '';
  int _page = 1;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;
  int _req = 0; // penanda permintaan terbaru, supaya hasil lama diabaikan

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          _hasMore &&
          !_loading) {
        _load();
      }
    });
    _loadBrands();
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadBrands() async {
    try {
      final b = await _api.getBrands();
      if (mounted) setState(() => _brands = b);
    } on ApiException {
      // filter brand opsional, kalau gagal abaikan saja
    }
  }

  Future<void> _load({bool reset = false}) async {
    final id = ++_req;
    if (reset) {
      _page = 1;
      _hasMore = true;
    }
    setState(() {
      _loading = true;
      _error = null;
      if (reset) _items = [];
    });
    try {
      final r = await _api.getLaptops(q: _q, brandId: _brandId, page: _page);
      if (!mounted || id != _req) return;
      setState(() {
        _items = [..._items, ...r.items];
        _hasMore = r.hasMore;
        _page++;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _req) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted && id == _req) setState(() => _loading = false);
    }
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _q = v.trim();
      _load(reset: true);
    });
  }

  Future<void> _formLaptop([Laptop? laptop]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => LaptopFormScreen(laptop: laptop)),
    );
    if (changed == true) _load(reset: true);
  }

  Future<void> _hapus(Laptop l) async {
    final ya = await konfirmasiHapus(context, l.name);
    if (!ya || !mounted) return;
    try {
      await _api.deleteLaptop(l.id);
      if (!mounted) return;
      tampilPesan(context, 'Laptop dihapus');
      _load(reset: true);
    } on ApiException catch (e) {
      if (!mounted) return;
      tampilPesan(context, e.message);
    }
  }

  Widget _kartu(Laptop l) {
    final url = ApiService.fotoUrl(l.imageUrl);
    const placeholder = Center(child: Icon(Icons.laptop_mac, size: 48, color: C.primary));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LaptopDetailScreen(laptop: l)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: C.soft,
                    child: url == null
                        ? placeholder
                        : Image.network(url,
                            fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
                  ),
                  if (widget.admin)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: PopupMenuButton<String>(
                          tooltip: 'Aksi',
                          onSelected: (v) => v == 'ubah' ? _formLaptop(l) : _hapus(l),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.brandName,
                      style: const TextStyle(color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(l.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 8),
                  Text(rupiah(l.price),
                      style: const TextStyle(color: C.primary, fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 6),
                  stokPill(l.stok),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterBrand() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          pilihChip('Semua', _brandId == null, () {
            _brandId = null;
            _load(reset: true);
          }),
          for (final b in _brands)
            pilihChip(b.name, _brandId == b.id, () {
              _brandId = b.id;
              _load(reset: true);
            }),
        ],
      ),
    );
  }

  Widget _daftar() {
    if (_items.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_items.isEmpty && _error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                  onPressed: () => _load(reset: true), child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Icon(Icons.laptop_mac, size: 56, color: Colors.grey),
          SizedBox(height: 8),
          Center(child: Text('Laptop tidak ditemukan')),
        ],
      );
    }
    return GridView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 270,
        mainAxisExtent: 340,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i >= _items.length) {
          return Center(
            child: _loading
                ? const CircularProgressIndicator()
                : OutlinedButton(onPressed: _load, child: const Text('Muat lagi')),
          );
        }
        return _kartu(_items[i]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              decoration: const InputDecoration(
                hintText: 'Cari laptop...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          _filterBrand(),
          const SizedBox(height: 4),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _load(reset: true),
              child: _daftar(),
            ),
          ),
        ],
      ),
      floatingActionButton: widget.admin
          ? FloatingActionButton.extended(
              onPressed: () => _formLaptop(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah laptop'),
            )
          : null,
    );
  }
}
