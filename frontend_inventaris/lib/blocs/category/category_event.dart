import 'package:equatable/equatable.dart';

abstract class CategoryEvent extends Equatable {
  @override
  List<Object> get props => [];
}

// Event untuk mengambil daftar kategori
class FetchCategories extends CategoryEvent {}

// Event untuk menambah kategori
class AddCategory extends CategoryEvent {
  final String name;

  AddCategory(this.name);

  @override
  List<Object> get props => [name];
}

// Event untuk mengedit kategori
class UpdateCategory extends CategoryEvent {
  final int id;
  final String name;

  UpdateCategory(this.id, this.name);

  @override
  List<Object> get props => [id, name];
}

// Event untuk menghapus kategori
class DeleteCategory extends CategoryEvent {
  final int id;

  DeleteCategory(this.id);

  @override
  List<Object> get props => [id];
}