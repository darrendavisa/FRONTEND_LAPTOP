class User {
  final int id;
  final String name;
  final String gmail;
  final String role;
  final String? noTelp;
  final String? fotoUrl; // path relatif dari server, mis. "/uploads/profile/xxx.jpg"

  User({
    required this.id,
    required this.name,
    required this.gmail,
    required this.role,
    this.noTelp,
    this.fotoUrl,
  });

  bool get isAdmin => role == 'admin';

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id_user'] as int,
        name: (json['name_user'] ?? '') as String,
        gmail: (json['gmail'] ?? '') as String,
        role: (json['role'] ?? 'user') as String,
        noTelp: json['no_telp'] as String?,
        fotoUrl: json['foto_url'] as String?,
      );
}
