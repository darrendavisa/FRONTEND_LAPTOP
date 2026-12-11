import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../models/brand_model.dart';
import '../models/cabang_model.dart';
import '../models/laptop_model.dart';
import '../models/paginated_result.dart';
import '../models/pelayan_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // Emulator Android: 10.0.2.2 | Chrome/Windows: localhost | HP asli: IP laptop (mis. 192.168.1.5)
  // Web (dibuka di laptop): otomatis pakai host yang sama dengan halaman web, port 8182.
  // Android/iOS: ganti IP di bawah dengan IP laptop yang menjalankan backend.
  static final String origin =
      kIsWeb ? 'http://${Uri.base.host}:8182' : 'http://10.30.153.171:8182';
  static final String baseUrl = '$origin/api';
  static const Duration _timeout = Duration(seconds: 15);

  /// URL lengkap foto dari path relatif ("/uploads/laptop/xxx.jpg"), atau null.
  static String? fotoUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    return path.startsWith('/') ? '$origin$path' : '$origin/$path';
  }

  Future<Map<String, String>> _headers({bool json = false, bool auth = false}) async {
    final h = <String, String>{};
    if (json) h['Content-Type'] = 'application/json';
    if (auth) {
      final token = await TokenStorage.ambil();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  Map<String, dynamic> _parse(http.Response res, List<int> ok, String fallback) {
    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(fallback);
    }
    if (!ok.contains(res.statusCode)) {
      final err = body['error'];
      final msg = err is Map ? err['message'] : null;
      throw ApiException(msg is String ? msg : fallback);
    }
    return body;
  }

  /// Membungkus panggilan jaringan supaya error koneksi jadi pesan yang jelas.
  Future<T> _guard<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Cek koneksi & alamat server.');
    } on http.ClientException {
      throw ApiException('Tidak bisa terhubung ke server. Pastikan backend jalan & alamat benar.');
    }
  }

  Future<http.Response> _get(String path, {Map<String, String>? query, bool auth = false}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    return http.get(uri, headers: await _headers(auth: auth)).timeout(_timeout);
  }

  Future<http.Response> _send(String method, String path,
      {Map<String, dynamic>? body}) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'));
    req.headers.addAll(await _headers(json: body != null, auth: true));
    if (body != null) req.body = jsonEncode(body);
    final streamed = await req.send().timeout(_timeout);
    return http.Response.fromStream(streamed);
  }

  Future<PaginatedResult<T>> _paginated<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, String>? query,
    bool auth = false,
    String fallback = 'Gagal memuat data',
  }) =>
      _guard(() async {
        final res = await _get(path, query: query, auth: auth);
        return PaginatedResult.fromJson(_parse(res, [200], fallback), fromJson);
      });

  // ---------- AUTH ----------
  Future<User> register({
    required String name,
    required String gmail,
    required String password,
    String noTelp = '',
  }) =>
      _guard(() async {
        final res = await http
            .post(
              Uri.parse('$baseUrl/auth/register'),
              headers: await _headers(json: true),
              body: jsonEncode({
                'name_user': name,
                'gmail': gmail,
                'password': password,
                if (noTelp.isNotEmpty) 'no_telp': noTelp,
              }),
            )
            .timeout(_timeout);
        final body = _parse(res, [201], 'Gagal mendaftar');
        return User.fromJson(body['data'] as Map<String, dynamic>);
      });

  /// Login, simpan token, kembalikan user (berisi role: admin / user).
  Future<User> login(String gmail, String password) => _guard(() async {
        final res = await http
            .post(
              Uri.parse('$baseUrl/auth/login'),
              headers: await _headers(json: true),
              body: jsonEncode({'gmail': gmail, 'password': password}),
            )
            .timeout(_timeout);
        final body = _parse(res, [200], 'Gmail atau password salah');
        final data = body['data'] as Map<String, dynamic>;
        await TokenStorage.simpan(data['token'] as String);
        return User.fromJson(data['user'] as Map<String, dynamic>);
      });

  Future<void> logout() => TokenStorage.hapus();

  Future<User> getProfile() => _guard(() async {
        final res = await _get('/profile', auth: true);
        final body = _parse(res, [200], 'Gagal memuat profil');
        return User.fromJson(body['data'] as Map<String, dynamic>);
      });

  /// Ubah nama, gmail, dan no. telp. Mengembalikan data user terbaru dari server.
  Future<User> updateProfile({
    required String name,
    required String gmail,
    String noTelp = '',
  }) =>
      _guard(() async {
        final res = await _send('PUT', '/profile', body: {
          'name_user': name,
          'gmail': gmail,
          'no_telp': noTelp,
        });
        _parse(res, [200], 'Gagal memperbarui profil');
        final fresh = await _get('/profile', auth: true);
        final body = _parse(fresh, [200], 'Gagal memuat profil');
        return User.fromJson(body['data'] as Map<String, dynamic>);
      });

  /// Upload / ganti foto profil. Mengembalikan data user terbaru.
  Future<User> uploadFotoProfil(XFile foto) => _guard(() async {
        final req = http.MultipartRequest('PUT', Uri.parse('$baseUrl/profile/photo'));
        req.headers.addAll(await _headers(auth: true));
        final bytes = await foto.readAsBytes();
        req.files.add(http.MultipartFile.fromBytes('foto', bytes, filename: foto.name));
        final streamed = await req.send().timeout(const Duration(seconds: 60));
        final res = await http.Response.fromStream(streamed);
        final body = _parse(res, [200], 'Gagal mengunggah foto');
        return User.fromJson(body['data'] as Map<String, dynamic>);
      });

  Future<User> hapusFotoProfil() => _guard(() async {
        final res = await _send('DELETE', '/profile/photo');
        final body = _parse(res, [200], 'Gagal menghapus foto');
        return User.fromJson(body['data'] as Map<String, dynamic>);
      });

  Future<void> updatePassword({
    required String passwordLama,
    required String passwordBaru,
  }) =>
      _guard(() async {
        final res = await _send('PUT', '/profile/password', body: {
          'password_lama': passwordLama,
          'password_baru': passwordBaru,
        });
        _parse(res, [200], 'Gagal mengubah password');
      });

  // ---------- BRAND ----------
  Future<List<Brand>> getBrands() async {
    final r = await _paginated('/brands', Brand.fromJson,
        query: {'limit': '100'}, fallback: 'Gagal memuat brand');
    return r.items;
  }

  Future<void> createBrand(String name) => _guard(() async {
        final res = await _send('POST', '/brands', body: {'name_brand': name});
        _parse(res, [201], 'Gagal menambah brand');
      });

  Future<void> updateBrand(int id, String name) => _guard(() async {
        final res = await _send('PUT', '/brands/$id', body: {'name_brand': name});
        _parse(res, [200], 'Gagal mengubah brand');
      });

  Future<void> deleteBrand(int id) => _guard(() async {
        final res = await _send('DELETE', '/brands/$id');
        _parse(res, [200], 'Gagal menghapus brand');
      });

  // ---------- LAPTOP ----------
  Future<PaginatedResult<Laptop>> getLaptops({String q = '', int? brandId, int page = 1}) =>
      _paginated(
        '/laptops',
        Laptop.fromJson,
        query: {
          if (q.isNotEmpty) 'q': q,
          if (brandId != null) 'brand_id': '$brandId',
          'page': '$page',
          'limit': '20',
        },
        fallback: 'Gagal memuat laptop',
      );

  /// Tambah (id == null) atau ubah (id != null) laptop. Foto opsional.
  Future<void> saveLaptop({
    int? id,
    required int brandId,
    required String name,
    required int price,
    required int stok,
    String spek = '',
    XFile? image,
  }) =>
      _guard(() async {
        final edit = id != null;
        final req = http.MultipartRequest(
          edit ? 'PUT' : 'POST',
          Uri.parse('$baseUrl/laptops${edit ? '/$id' : ''}'),
        );
        req.headers.addAll(await _headers(auth: true));
        req.fields.addAll({
          'brand_id': '$brandId',
          'name_laptop': name,
          'price_laptop': '$price',
          'stok': '$stok',
          'spek': spek,
        });
        if (image != null) {
          final bytes = await image.readAsBytes();
          req.files.add(http.MultipartFile.fromBytes('image', bytes, filename: image.name));
        }
        final streamed = await req.send().timeout(const Duration(seconds: 60));
        final res = await http.Response.fromStream(streamed);
        _parse(res, edit ? [200] : [201], 'Gagal menyimpan laptop');
      });

  Future<void> deleteLaptop(int id) => _guard(() async {
        final res = await _send('DELETE', '/laptops/$id');
        _parse(res, [200], 'Gagal menghapus laptop');
      });

  // ---------- CABANG ----------
  Future<List<Cabang>> getCabang() async {
    final r = await _paginated('/cabang', Cabang.fromJson,
        query: {'limit': '100'}, fallback: 'Gagal memuat cabang');
    return r.items;
  }

  /// Tambah (id == null) atau ubah (id != null) cabang. Foto opsional.
  Future<void> saveCabang({int? id, required String alamat, required String kota, XFile? foto}) =>
      _guard(() async {
        final edit = id != null;
        final req = http.MultipartRequest(
          edit ? 'PUT' : 'POST',
          Uri.parse('$baseUrl/cabang${edit ? '/$id' : ''}'),
        );
        req.headers.addAll(await _headers(auth: true));
        req.fields.addAll({'alamat_toko': alamat, 'kota': kota});
        if (foto != null) {
          final bytes = await foto.readAsBytes();
          req.files.add(http.MultipartFile.fromBytes('foto', bytes, filename: foto.name));
        }
        final streamed = await req.send().timeout(const Duration(seconds: 60));
        final res = await http.Response.fromStream(streamed);
        _parse(res, edit ? [200] : [201], 'Gagal menyimpan cabang');
      });

  /// Stok laptop di satu cabang (objek Laptop dengan stok = stok cabang).
  Future<List<Laptop>> getStokCabang(int id) => _guard(() async {
        final res = await _get('/cabang/$id/stok');
        final body = _parse(res, [200], 'Gagal memuat stok cabang');
        return (body['data'] as List).map((e) => Laptop.fromJson(e as Map<String, dynamic>)).toList();
      });

  Future<void> setStokCabang(int id, int laptopId, int stok) => _guard(() async {
        final res = await _send('PUT', '/cabang/$id/stok', body: {'id_laptop': laptopId, 'stok': stok});
        _parse(res, [200], 'Gagal menyimpan stok');
      });

  Future<void> removeStokCabang(int id, int laptopId) => _guard(() async {
        final res = await _send('DELETE', '/cabang/$id/stok/$laptopId');
        _parse(res, [200], 'Gagal menghapus stok');
      });

  Future<List<Laptop>> getAllLaptops() async {
    final r = await _paginated('/laptops', Laptop.fromJson,
        query: {'limit': '100'}, fallback: 'Gagal memuat laptop');
    return r.items;
  }

  Future<void> deleteCabang(int id) => _guard(() async {
        final res = await _send('DELETE', '/cabang/$id');
        _parse(res, [200], 'Gagal menghapus cabang');
      });

  // ---------- PELAYAN (admin) ----------
  Future<List<Pelayan>> getPelayan() async {
    final r = await _paginated('/pelayan', Pelayan.fromJson,
        query: {'limit': '100'}, auth: true, fallback: 'Gagal memuat pelayan');
    return r.items;
  }

  Map<String, dynamic> _pelayanBody(String nama, String alamat, String telp) => {
        'nama_pelayan': nama,
        'alamat_pelayan': alamat,
        'no_telp_pelayan': telp,
      };

  Future<void> createPelayan(String nama, String alamat, String telp) => _guard(() async {
        final res = await _send('POST', '/pelayan', body: _pelayanBody(nama, alamat, telp));
        _parse(res, [201], 'Gagal menambah pelayan');
      });

  Future<void> updatePelayan(int id, String nama, String alamat, String telp) =>
      _guard(() async {
        final res = await _send('PUT', '/pelayan/$id', body: _pelayanBody(nama, alamat, telp));
        _parse(res, [200], 'Gagal mengubah pelayan');
      });

  Future<void> deletePelayan(int id) => _guard(() async {
        final res = await _send('DELETE', '/pelayan/$id');
        _parse(res, [200], 'Gagal menghapus pelayan');
      });

  // ---------- TRANSAKSI (admin: semua riwayat) ----------
  Future<List<Transaction>> getTransaksi() async {
    final r = await _paginated('/transactions', Transaction.fromJson,
        query: {'limit': '100'}, auth: true, fallback: 'Gagal memuat transaksi');
    return r.items;
  }
}
