class Cabang {
  final int id;
  final String alamat;
  final String kota;
  final String? fotoUrl; // path relatif dari server, mis. /uploads/cabang/123.jpg

  Cabang({required this.id, required this.alamat, required this.kota, this.fotoUrl});

  factory Cabang.fromJson(Map<String, dynamic> json) => Cabang(
        id: json['id_toko'] as int,
        alamat: json['alamat_toko'] as String,
        kota: (json['kota'] ?? 'Lainnya') as String,
        fotoUrl: json['foto_url'] as String?,
      );
}
