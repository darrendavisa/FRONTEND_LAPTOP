import 'package:flutter/material.dart';

import '../../models/cabang_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/form_dialog.dart';
import '../admin/cabang_form_screen.dart';
import 'cabang_detail_screen.dart';

/// Daftar cabang dengan foto, dikelompokkan lewat filter kota.
/// admin == true: ada tombol tambah + menu ubah/hapus.
class CabangListView extends StatefulWidget {
  final bool admin;
  const CabangListView({super.key, this.admin = false});

  @override
  State<CabangListView> createState() => _CabangListViewState();
}

class _CabangListViewState extends State<CabangListView> {
  final _api = ApiService();
  List<Cabang> _items = [];
  bool _loading = true;
  String? _error;
  String? _kota;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<String> get _daftarKota => (_items.map((c) => c.kota).toSet().toList()..sort());
  List<Cabang> get _tampil => _kota == null ? _items : _items.where((c) => c.kota == _kota).toList();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getCabang();
      if (!mounted) return;
      setState(() {
        _items = data;
        if (_kota != null && !data.any((c) => c.kota == _kota)) _kota = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _form([Cabang? c]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CabangFormScreen(cabang: c, kotaTersedia: _daftarKota)),
    );
    if (ok == true) _load();
  }

  Future<void> _hapus(Cabang c) async {
    final ya = await konfirmasiHapus(context, 'Cabang ${c.kota} - ${c.alamat}');
    if (!ya || !mounted) return;
    try {
      await _api.deleteCabang(c.id);
      if (!mounted) return;
      tampilPesan(context, 'Cabang dihapus');
      _load();
    } on ApiException catch (e) {
      if (mounted) tampilPesan(context, e.message);
    }
  }

  Widget _kartu(Cabang c) {
    final url = ApiService.fotoUrl(c.fotoUrl);
    const placeholder = Center(child: Icon(Icons.store_outlined, size: 48, color: C.primary));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CabangDetailScreen(cabang: c, admin: widget.admin)),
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
                        : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text(c.kota,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: C.primary)),
                    ),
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
                          onSelected: (v) => v == 'ubah' ? _form(c) : _hapus(c),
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
              child: Row(children: [
                Expanded(
                  child: Text(c.alamat,
                      maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                const Icon(Icons.chevron_right, color: C.muted),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    if (_loading && _items.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null && _items.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off, size: 48, color: C.muted),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
        ]),
      );
    }
    final data = _tampil;
    if (data.isEmpty) {
      return ListView(children: const [
        SizedBox(height: 120),
        Icon(Icons.store_outlined, size: 56, color: C.muted),
        SizedBox(height: 8),
        Center(child: Text('Belum ada cabang')),
      ]);
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 340,
        mainAxisExtent: 270,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: data.length,
      itemBuilder: (_, i) => _kartu(data[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                pilihChip('Semua kota', _kota == null, () => setState(() => _kota = null)),
                for (final k in _daftarKota) pilihChip(k, _kota == k, () => setState(() => _kota = k)),
              ],
            ),
          ),
          Expanded(child: RefreshIndicator(onRefresh: _load, child: _isi())),
        ],
      ),
      floatingActionButton: widget.admin
          ? FloatingActionButton.extended(
              onPressed: () => _form(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah cabang'),
            )
          : null,
    );
  }
}
