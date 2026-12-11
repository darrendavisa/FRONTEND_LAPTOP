import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'form_dialog.dart';

/// Daftar generik. Kalau [canEdit] true (admin) muncul tombol tambah +
/// menu ubah/hapus; kalau false (user) hanya tampilan baca saja.
class CrudList<T> extends StatefulWidget {
  final Future<List<T>> Function() loader;
  final String emptyText;
  final IconData icon;
  final String Function(T item) title;
  final String Function(T item) subtitle;
  final bool canEdit;
  final String Function(T item)? trailing;

  /// Tampilkan form tambah (item == null) / ubah, lalu simpan ke server.
  /// Kembalikan true kalau ada perubahan supaya daftar dimuat ulang.
  final Future<bool> Function(BuildContext context, T? item)? onSave;
  final Future<void> Function(T item)? onDelete;

  const CrudList({
    super.key,
    required this.loader,
    required this.emptyText,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.canEdit = false,
    this.trailing,
    this.onSave,
    this.onDelete,
  });

  @override
  State<CrudList<T>> createState() => _CrudListState<T>();
}

class _CrudListState<T> extends State<CrudList<T>> {
  List<T> _items = [];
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
      final data = await widget.loader();
      if (!mounted) return;
      setState(() => _items = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _tambahAtauUbah(T? item) async {
    final changed = await widget.onSave!(context, item);
    if (changed) _load();
  }

  Future<void> _hapus(T item) async {
    final ya = await konfirmasiHapus(context, widget.title(item));
    if (!ya || !mounted) return;
    try {
      await widget.onDelete!(item);
      if (!mounted) return;
      tampilPesan(context, 'Berhasil dihapus');
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      tampilPesan(context, e.message);
    }
  }

  Widget _body() {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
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
              OutlinedButton(onPressed: _load, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 120),
          Icon(widget.icon, size: 56, color: Colors.grey),
          const SizedBox(height: 8),
          Center(child: Text(widget.emptyText)),
        ],
      );
    }
    final wide = isWide(context);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = _items[i];
        final sub = widget.subtitle(item);
        Widget? trailing;
        if (widget.trailing != null) {
          trailing = Text(widget.trailing!(item),
              style: const TextStyle(color: C.primary, fontWeight: FontWeight.w800));
        } else if (widget.canEdit) {
          trailing = wide
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      tooltip: 'Ubah',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _tambahAtauUbah(item)),
                  IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.delete_outline, color: C.bad),
                      onPressed: () => _hapus(item)),
                ])
              : PopupMenuButton<String>(
                  onSelected: (v) => v == 'ubah' ? _tambahAtauUbah(item) : _hapus(item),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'ubah', child: Text('Ubah')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                );
        }
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: C.soft, borderRadius: BorderRadius.circular(12)),
              child: Icon(widget.icon, color: C.primary),
            ),
            title: Text(widget.title(item), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: sub.isEmpty ? null : Text(sub),
            isThreeLine: sub.contains('\n'),
            trailing: trailing,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(onRefresh: _load, child: _body()),
      floatingActionButton: widget.canEdit && widget.onSave != null
          ? FloatingActionButton.extended(
              onPressed: () => _tambahAtauUbah(null),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
    );
  }
}
