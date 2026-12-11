import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service.dart';
import '../../services/session.dart';
import 'edit_profile_screen.dart';

/// Isi profil (tanpa Scaffold) supaya bisa dipakai sebagai tab maupun halaman.
class ProfileBody extends StatefulWidget {
  const ProfileBody({super.key});

  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  Future<void> _logout() async {
    await ApiService().logout();
    Session.user = null;
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  bool _uploadingFoto = false;

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihFoto(ImageSource source) async {
    final x = await ImagePicker().pickImage(
      source: source,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (x == null) return;
    final ext = x.name.toLowerCase();
    if (!(ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png'))) {
      _pesan('Foto harus berformat JPG atau PNG');
      return;
    }
    setState(() => _uploadingFoto = true);
    try {
      Session.user = await ApiService().uploadFotoProfil(x);
      _pesan('Foto profil diperbarui');
    } on ApiException catch (e) {
      _pesan(e.message);
    } finally {
      if (mounted) setState(() => _uploadingFoto = false);
    }
  }

  Future<void> _hapusFoto() async {
    setState(() => _uploadingFoto = true);
    try {
      Session.user = await ApiService().hapusFotoProfil();
      _pesan('Foto profil dihapus');
    } on ApiException catch (e) {
      _pesan(e.message);
    } finally {
      if (mounted) setState(() => _uploadingFoto = false);
    }
  }

  void _menuFoto() {
    final adaFoto = (Session.user?.fotoUrl ?? '').isNotEmpty;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pilihFoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil foto'),
              onTap: () {
                Navigator.pop(ctx);
                _pilihFoto(ImageSource.camera);
              },
            ),
            if (adaFoto)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Hapus foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  _hapusFoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String? fotoUrl) {
    final url = ApiService.fotoUrl(fotoUrl);
    return GestureDetector(
      onTap: _uploadingFoto ? null : _menuFoto,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: 52,
            backgroundImage: url != null ? NetworkImage(url) : null,
            onBackgroundImageError: url != null ? (_, __) {} : null,
            child: url == null ? const Icon(Icons.person, size: 52) : null,
          ),
          if (_uploadingFoto)
            const CircleAvatar(
              radius: 52,
              backgroundColor: Colors.black38,
              child: CircularProgressIndicator(color: Colors.white),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfil() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (berhasil == true && mounted) setState(() {}); // tampilkan data terbaru
  }

  Future<void> _ubahPassword() async {
    final lama = TextEditingController();
    final baru = TextEditingController();
    final konfirmasi = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        bool loading = false;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('Ubah Password'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: lama,
                      obscureText: true,
                      decoration:
                          const InputDecoration(labelText: 'Password lama'),
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Wajib diisi' : null,
                    ),
                    TextFormField(
                      controller: baru,
                      obscureText: true,
                      decoration:
                          const InputDecoration(labelText: 'Password baru'),
                      validator: (v) =>
                          (v ?? '').length < 6 ? 'Minimal 6 karakter' : null,
                    ),
                    TextFormField(
                      controller: konfirmasi,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Ulangi password baru'),
                      validator: (v) =>
                          v != baru.text ? 'Password tidak sama' : null,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: loading ? null : () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: loading
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setLocal(() => loading = true);
                        try {
                          await ApiService().updatePassword(
                            passwordLama: lama.text,
                            passwordBaru: baru.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } on ApiException catch (e) {
                          setLocal(() => loading = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(e.message)));
                          }
                        }
                      },
                child: const Text('Simpan'),
              ),
            ],
          ),
        );
      },
    );

    lama.dispose();
    baru.dispose();
    konfirmasi.dispose();

    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diubah')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = Session.user;
    final telp = (u?.noTelp ?? '').isNotEmpty ? u!.noTelp! : '-';

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(child: _avatar(u?.fotoUrl)),
        const SizedBox(height: 12),
        Center(
          child: Chip(label: Text(u?.isAdmin == true ? 'Admin' : 'Pelanggan')),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Nama'),
                subtitle: Text(u?.name ?? '-'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(u?.gmail ?? '-'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('No. Telepon'),
                subtitle: Text(telp),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _editProfil,
          icon: const Icon(Icons.edit),
          label: const Text('Edit Profil'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _ubahPassword,
          icon: const Icon(Icons.lock),
          label: const Text('Ubah Password'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
        ),
      ],
    )));
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: const ProfileBody(),
    );
  }
}
