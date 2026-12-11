import 'package:flutter/material.dart';

import '../../models/brand_model.dart';
import '../../models/laptop_model.dart';
import '../../models/pelayan_model.dart';
import '../../models/transaction_model.dart';
import '../../services/api_service.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/crud_list.dart';
import '../../widgets/form_dialog.dart';
import '../shared/cabang_list_view.dart';
import '../shared/laptop_list_view.dart';

/// Antarmuka ADMIN: kelola laptop, brand, cabang, pelayan + lihat riwayat transaksi.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _api = ApiService();


  /// Jalankan simpan ke server; tampilkan pesan error kalau gagal.
  Future<bool> _coba(BuildContext context, Future<void> Function() aksi) async {
    try {
      await aksi();
      return true;
    } on ApiException catch (e) {
      if (context.mounted) tampilPesan(context, e.message);
      return false;
    }
  }

  Future<bool> _formBrand(BuildContext context, Brand? b) async {
    final v = await showFormDialog(
      context,
      title: b == null ? 'Tambah Brand' : 'Ubah Brand',
      fields: const [FieldDef('Nama brand', required: true)],
      initial: [b?.name ?? ''],
    );
    if (v == null || !context.mounted) return false;
    return _coba(context, () => b == null ? _api.createBrand(v[0]) : _api.updateBrand(b.id, v[0]));
  }

  Future<bool> _formPelayan(BuildContext context, Pelayan? p) async {
    final v = await showFormDialog(
      context,
      title: p == null ? 'Tambah Pelayan' : 'Ubah Pelayan',
      fields: const [
        FieldDef('Nama pelayan', required: true),
        FieldDef('Alamat'),
        FieldDef('No. telepon', keyboard: TextInputType.phone),
      ],
      initial: [p?.nama ?? '', p?.alamat ?? '', p?.noTelp ?? ''],
    );
    if (v == null || !context.mounted) return false;
    return _coba(
      context,
      () => p == null
          ? _api.createPelayan(v[0], v[1], v[2])
          : _api.updatePelayan(p.id, v[0], v[1], v[2]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      items: const [
        NavItem(Icons.laptop_mac, 'Laptop', 'Kelola laptop'),
        NavItem(Icons.sell_outlined, 'Brand', 'Kelola brand'),
        NavItem(Icons.store_outlined, 'Cabang', 'Kelola cabang'),
        NavItem(Icons.badge_outlined, 'Pelayan', 'Kelola pelayan'),
        NavItem(Icons.receipt_long_outlined, 'Transaksi', 'Riwayat transaksi'),
      ],
      pages: [
          const LaptopListView(admin: true),
          CrudList<Brand>(
            loader: _api.getBrands,
            emptyText: 'Belum ada brand',
            icon: Icons.sell_outlined,
            title: (b) => b.name,
            subtitle: (b) => '',
            canEdit: true,
            onSave: _formBrand,
            onDelete: (b) => _api.deleteBrand(b.id),
          ),
          const CabangListView(admin: true),
          CrudList<Pelayan>(
            loader: _api.getPelayan,
            emptyText: 'Belum ada pelayan',
            icon: Icons.badge_outlined,
            title: (p) => p.nama,
            subtitle: (p) => [p.alamat, p.noTelp].where((e) => e.isNotEmpty).join('\n'),
            canEdit: true,
            onSave: _formPelayan,
            onDelete: (p) => _api.deletePelayan(p.id),
          ),
          CrudList<Transaction>(
            loader: _api.getTransaksi,
            emptyText: 'Belum ada transaksi',
            trailing: (t) => rupiah(t.totalPrice),
            icon: Icons.receipt_long_outlined,
            title: (t) => '${t.laptopName} x${t.quantity}',
            subtitle: (t) =>
                '${t.userName} • ${t.paymentMethod}\n${formatTanggal(t.createdAt)}',
          ),
      ],
    );
  }
}
