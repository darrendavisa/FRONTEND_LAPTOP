import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/cabang_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/form_dialog.dart';

/// Form tambah (cabang == null) / ubah cabang. Pop(true) kalau berhasil disimpan.
class CabangFormScreen extends StatefulWidget {
  final Cabang? cabang;
  final List<String> kotaTersedia;
  const CabangFormScreen({super.key, this.cabang, this.kotaTersedia = const []});

  @override
  State<CabangFormScreen> createState() => _CabangFormScreenState();
}

class _CabangFormScreenState extends State<CabangFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _alamat = TextEditingController(text: widget.cabang?.alamat ?? '');
  late final TextEditingController _kota = TextEditingController(text: widget.cabang?.kota ?? '');
  XFile? _foto;
  Uint8List? _preview;
  bool _saving = false;

  @override
  void dispose() {
    _alamat.dispose();
    _kota.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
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
    setState(() => _saving = true);
    try {
      await _api.saveCabang(
        id: widget.cabang?.id,
        alamat: _alamat.text.trim(),
        kota: _kota.text.trim(),
        foto: _foto,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) tampilPesan(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = ApiService.fotoUrl(widget.cabang?.fotoUrl);
    Widget isi;
    if (_preview != null) {
      isi = Image.memory(_preview!, fit: BoxFit.cover);
    } else if (url != null) {
      isi = Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, size: 48)));
    } else {
      isi = const Center(child: Icon(Icons.add_photo_alternate_outlined, size: 56, color: C.primary));
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.cabang == null ? 'Tambah cabang' : 'Ubah cabang')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                GestureDetector(
                  onTap: _pilihFoto,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(height: 200, color: C.soft, child: isi),
                  ),
                ),
                TextButton.icon(
                  onPressed: _pilihFoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_foto != null || url != null ? 'Ganti foto (jpg/png)' : 'Pilih foto (jpg/png)'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _kota,
                  decoration: const InputDecoration(labelText: 'Kota'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Kota wajib diisi' : null,
                ),
                if (widget.kotaTersedia.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(spacing: 8, runSpacing: 4, children: [
                      for (final k in widget.kotaTersedia)
                        ActionChip(
                          label: Text(k, style: const TextStyle(color: C.ink, fontWeight: FontWeight.w600)),
                          onPressed: () => setState(() => _kota.text = k),
                        ),
                    ]),
                  ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _alamat,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Alamat toko'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _simpan,
                  child: _saving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Simpan'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
