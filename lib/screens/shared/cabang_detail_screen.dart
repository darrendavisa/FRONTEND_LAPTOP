import 'package:flutter/material.dart';

import '../../models/cabang_model.dart';
import '../../models/laptop_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/form_dialog.dart';
import 'laptop_detail_screen.dart';

/// Detail satu cabang: foto, kota, alamat, dan stok laptop di cabang itu.
/// admin == true: bisa tambah / ubah / hapus stok cabang.
class CabangDetailScreen extends StatefulWidget {
  final Cabang cabang;
  final bool admin;
  const CabangDetailScreen({super.key, required this.cabang, this.admin = false});

  @override
  State<CabangDetailScreen> createState() => _CabangDetailScreenState();
}

class _CabangDetailScreenState extends State<CabangDetailScreen> {
  final _api = ApiService();
  List<Laptop> _stok = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getStokCabang(widget.cabang.id);
      if (mounted) setState(() => _stok = data);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// l == null: tambah laptop baru ke cabang; l != null: ubah jumlah stoknya.
  Future<void> _aturStok([Laptop? l]) async {
    List<Laptop> semua = [];
    if (l == null) {
      try {
        semua = await _api.getAllLaptops();
      } on ApiException catch (e) {
        if (mounted) tampilPesan(context, e.message);
        return;
      }
    }
    if (!mounted) return;
    int? pilih = l?.id;
    final stokC = TextEditingController(text: l != null ? '${l.stok}' : '');
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l == null ? 'Tambah stok cabang' : 'Ubah stok'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: key,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (l == null)
                StatefulBuilder(
                  builder: (c, set) => DropdownButtonFormField<int>(
                    value: pilih,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Laptop'),
                    items: [
                      for (final x in semua)
                        DropdownMenuItem(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => set(() => pilih = v),
                    validator: (v) => v == null ? 'Pilih laptop dulu' : null,
                  ),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: stokC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah stok'),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return (n == null || n < 0) ? 'Isi angka bulat >= 0' : null;
                },
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    final n = int.tryParse(stokC.text.trim());
    stokC.dispose();
    if (ok != true || pilih == null || n == null) return;
    try {
      await _api.setStokCabang(widget.cabang.id, pilih!, n);
      if (!mounted) return;
      tampilPesan(context, 'Stok disimpan');
      _load();
    } on ApiException catch (e) {
      if (mounted) tampilPesan(context, e.message);
    }
  }

  Future<void> _hapusStok(Laptop l) async {
    final ya = await konfirmasiHapus(context, '${l.name} dari cabang ini');
    if (!ya || !mounted) return;
    try {
      await _api.removeStokCabang(widget.cabang.id, l.id);
      if (!mounted) return;
      _load();
    } on ApiException catch (e) {
      if (mounted) tampilPesan(context, e.message);
    }
  }

  Widget _header() {
    final c = widget.cabang;
    final url = ApiService.fotoUrl(c.fotoUrl);
    const placeholder = Center(child: Icon(Icons.store_outlined, size: 64, color: C.primary));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 16 / 7,
          child: ColoredBox(
            color: C.soft,
            child: url == null
                ? placeholder
                : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.kota, style: const TextStyle(color: C.primary, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(c.alamat, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }

  Widget _baris(Laptop l) {
    final url = ApiService.fotoUrl(l.imageUrl);
    const ph = Icon(Icons.laptop_mac, color: C.primary);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LaptopDetailScreen(laptop: l))),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: ColoredBox(
              color: C.soft,
              child: url == null
                  ? ph
                  : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => ph),
            ),
          ),
        ),
        title: Text(l.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${l.brandName} • ${rupiah(l.price)}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          stokPill(l.stok),
          if (widget.admin) ...[
            IconButton(tooltip: 'Ubah stok', icon: const Icon(Icons.edit_outlined), onPressed: () => _aturStok(l)),
            IconButton(tooltip: 'Hapus', icon: const Icon(Icons.delete_outline, color: C.bad), onPressed: () => _hapusStok(l)),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Cabang ${widget.cabang.kota}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                _header(),
                const SizedBox(height: 20),
                Row(children: [
                  const Expanded(
                    child: Text('Stok laptop di cabang ini',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                  if (widget.admin)
                    FilledButton.icon(
                      onPressed: () => _aturStok(),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                ]),
                const SizedBox(height: 12),
                if (_loading && _stok.isEmpty)
                  const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
                else if (_error != null && _stok.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
                    ]),
                  )
                else if (_stok.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Belum ada stok laptop di cabang ini')),
                  )
                else
                  for (final l in _stok) Padding(padding: const EdgeInsets.only(bottom: 10), child: _baris(l)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
