class CategoryModel {
  final int id;
  final String name;

  CategoryModel({required this.id, required this.name});

  // Fungsi untuk mengubah JSON dari Laravel menjadi Object Flutter
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      name: json['name'],
    );
  }
}