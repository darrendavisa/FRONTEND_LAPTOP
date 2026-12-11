class Brand {
  final int id;
  final String name;

  Brand({required this.id, required this.name});

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
        id: json['id_brand'] as int,
        name: json['name_brand'] as String,
      );
}
