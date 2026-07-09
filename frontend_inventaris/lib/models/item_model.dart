class ItemModel {
  final int id;
  final int categoryId;
  final String name;
  final int stock;
  final String? categoryName; // Menangkap nama kategori dari relasi Laravel

  ItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.stock,
    this.categoryName,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      categoryId: int.parse(json['category_id'].toString()),
      name: json['name'],
      stock: int.parse(json['stock'].toString()),
      // Jika relasi category ikut dikirim, ambil namanya
      categoryName: json['category'] != null ? json['category']['name'] : null,
    );
  }
}