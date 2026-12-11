class Akun {
  final String username;
  final String email;
  final String password;

  const Akun({
    required this.username,
    required this.email,
    required this.password,
  });
}

/// Akun palsu yang disimpan di memori (hilang saat aplikasi ditutup).
class AuthDummy {
  static final List<Akun> _daftarAkun = [
    const Akun(username: 'Darren', email: 'darren@mail.com', password: '123456'),
  ];

  static Akun? akunAktif;

  static bool login(String email, String password) {
    final mail = email.trim().toLowerCase();
    for (final a in _daftarAkun) {
      if (a.email == mail && a.password == password) {
        akunAktif = a;
        return true;
      }
    }
    return false;
  }

  /// Mengembalikan false kalau email sudah terdaftar.
  static bool daftar(String username, String email, String password) {
    final mail = email.trim().toLowerCase();
    if (_daftarAkun.any((a) => a.email == mail)) return false;
    _daftarAkun.add(Akun(username: username.trim(), email: mail, password: password));
    return true;
  }

  static void logout() => akunAktif = null;
}