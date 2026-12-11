class Transaction {
  final int id;
  final String laptopName;
  final String userName;
  final String pelayanName;
  final String cabangAlamat;
  final int quantity;
  final int totalPrice;
  final String paymentMethod;
  final String createdAt;

  Transaction({
    required this.id,
    required this.laptopName,
    required this.userName,
    required this.pelayanName,
    required this.cabangAlamat,
    required this.quantity,
    required this.totalPrice,
    required this.paymentMethod,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final laptop = json['laptop'] as Map<String, dynamic>?;
    final user = json['user'] as Map<String, dynamic>?;
    final pelayan = json['pelayan'] as Map<String, dynamic>?;
    final cabang = json['cabang'] as Map<String, dynamic>?;
    return Transaction(
      id: json['id_log_transaction'] as int,
      laptopName: (laptop?['name_laptop'] ?? '-') as String,
      userName: (user?['name_user'] ?? '-') as String,
      pelayanName: (pelayan?['nama_pelayan'] ?? '-') as String,
      cabangAlamat: (cabang?['alamat_toko'] ?? '-') as String,
      quantity: (json['quantity'] as num).toInt(),
      totalPrice: (json['total_price'] as num).toInt(),
      paymentMethod: (json['payment_method'] ?? '') as String,
      createdAt: (json['create_at'] ?? '') as String,
    );
  }
}

String formatTanggal(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return iso;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}
