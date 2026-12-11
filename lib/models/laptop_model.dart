class Laptop {
  final int id;
  final int brandId;
  final String brandName;
  final String name;
  final int price;
  final int stok;
  final String spek;
  final String? imageUrl; // path relatif dari server, mis. /uploads/laptop/123.jpg

  Laptop({
    required this.id,
    required this.brandId,
    required this.brandName,
    required this.name,
    required this.price,
    required this.stok,
    required this.spek,
    this.imageUrl,
  });

  factory Laptop.fromJson(Map<String, dynamic> json) {
    final brand = json['brand'] as Map<String, dynamic>?;
    return Laptop(
      id: json['id_laptop'] as int,
      brandId: json['brand_id'] as int,
      brandName: (brand?['name_brand'] ?? '') as String,
      name: json['name_laptop'] as String,
      price: (json['price_laptop'] as num).toInt(),
      stok: (json['stok'] as num).toInt(),
      spek: (json['spek'] ?? '') as String,
      imageUrl: json['image_url'] as String?,
    );
  }
}

String rupiah(num v) =>
    'Rp ${v.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';
