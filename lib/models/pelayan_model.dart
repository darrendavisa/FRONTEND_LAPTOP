class Pelayan {
  final int id;
  final String nama;
  final String alamat;
  final String noTelp;

  Pelayan({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.noTelp,
  });

  factory Pelayan.fromJson(Map<String, dynamic> json) => Pelayan(
        id: json['id_pelayan'] as int,
        nama: json['nama_pelayan'] as String,
        alamat: (json['alamat_pelayan'] ?? '') as String,
        noTelp: (json['no_telp_pelayan'] ?? '') as String,
      );
}
