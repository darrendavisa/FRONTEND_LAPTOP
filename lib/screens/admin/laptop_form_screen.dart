import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/brand_model.dart';
import '../../models/laptop_model.dart';
import '../../services/api_service.dart';
import '../../widgets/form_dialog.dart';

/// Form tambah (laptop == null) / ubah laptop. Pop(true) kalau berhasil disimpan.
class LaptopFormScreen extends StatefulWidget {
  final Laptop? laptop;
  const LaptopFormScreen({super.key, this.laptop});

  @override
  State<LaptopFormScreen> createState() => _LaptopFormScreenState();
}

class _LaptopFormScreenState extends State<LaptopFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _harga;
  late final TextEditingController _stok;
  late final TextEditingController _spek;

  List<Brand> _brands = [];
  int? _brandId;
  XFile? _foto;
  Uint8List? _preview;
  bool _loadingBrand = true;
  bool _saving = false;

  bool get _edit => widget.laptop != null;

  @override
  void initState() {
    super.initState();
    final l = widget.laptop;
    _nama = TextEditingController(text: l?.name ?? '');
    _harga = TextEditingController(text: l != null ? '${l.price}' : '');
    _stok = TextEditingController(text: l != null ? '${l.stok}' : '');
    _spek = TextEditingController(text: l?.spek ?? '');
    _brandId = l?.brandId;
    _muatBrand();
  }

  @override
  void dispose() {
    _nama.dispose();
    _harga.dispose();
    _stok.dispose();
    _spek.dispose();
    super.dispose();
  }

  Future<void> _muatBrand() async {
    try {
      final b = await _api.getBrands();
      if (!mounted) return;
      setState(() {
        _brands = b;
        if (_brandId != null && !b.any((x) => x.id == _brandId)) _brandId = null;
      });
    } on ApiException catch (e) {
      if (mounted) tampilPesan(context, e.message);
    } finally {
      if (mounted) setState(() => _loadingBrand = false);
    }
  }

  Future<void> _pilihFoto() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    setState(() {
      _foto = x;
      _preview = bytes;
    });
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_brandId == null) {
      tampilPesan(context, 'Pilih brand dulu');
      return;
    }
    setState(() => _saving = true);
    try {
      await _api.saveLaptop(
        id: widget.laptop?.id,
        brandId: _brandId!,
        name: _nama.text.trim(),
        price: int.parse(_harga.text.trim()),
        stok: int.parse(_stok.text.trim()),
        spek: _spek.text.trim(),
        image: _foto,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      tampilPesan(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _angka(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    final n = int.tryParse(v.trim());
    if (n == null || n < 0) return '$label harus angka bulat >= 0';
    return null;
  }

  Widget _gambar() {
    final url = ApiService.fotoUrl(widget.laptop?.imageUrl);
    Widget isi;
    if (_preview != null) {
      isi = Image.memory(_preview!, fit: BoxFit.cover);
    } else if (url != null) {
      isi = Image.network(url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 48)));
    } else {
      isi = const Center(child: Icon(Icons.add_photo_alternate, size: 56, color: Colors.grey));
    }
    return GestureDetector(
      onTap: _pilihFoto,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 180,
          width: double.infinity,
          color: const Color(0xFFEEEEEE),
          child: isi,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Ubah Laptop' : 'Tambah Laptop')),
      body: Center(
        child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _gambar(),
              TextButton.icon(
                onPressed: _pilihFoto,
                icon: const Icon(Icons.photo_library),
                label: Text(_foto != null || widget.laptop?.imageUrl != null
                    ? 'Ganti foto (jpg/png)'
                    : 'Pilih foto (jpg/png)'),
              ),
              const SizedBox(height: 8),
              _loadingBrand
                  ? const LinearProgressIndicator()
                  : DropdownButtonFormField<int>(
                      value: _brandId,
                      decoration: const InputDecoration(
                          labelText: 'Brand', border: OutlineInputBorder()),
                      items: [
                        for (final b in _brands)
                          DropdownMenuItem(value: b.id, child: Text(b.name)),
                      ],
                      onChanged: (v) => setState(() => _brandId = v),
                      validator: (v) => v == null ? 'Brand wajib dipilih' : null,
                    ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                    labelText: 'Nama laptop', border: OutlineInputBorder()),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama laptop wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Harga (Rp)', border: OutlineInputBorder()),
                validator: (v) => _angka(v, 'Harga'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stok,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Stok', border: OutlineInputBorder()),
                validator: (v) => _angka(v, 'Stok'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _spek,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Spesifikasi',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _simpan,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ))),
    );
  }
}
