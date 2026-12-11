import '../models/user_model.dart';

/// Menyimpan user yang sedang login selama aplikasi berjalan.
class Session {
  static User? user;
  static bool get isAdmin => user?.isAdmin ?? false;
}
