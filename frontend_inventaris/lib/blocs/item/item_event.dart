import 'package:equatable/equatable.dart';

abstract class ItemEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchItems extends ItemEvent {}

class AddItem extends ItemEvent {
  final int categoryId;
  final String name;
  final int stock;

  AddItem(this.categoryId, this.name, this.stock);

  @override
  List<Object> get props => [categoryId, name, stock];
}

class UpdateItem extends ItemEvent {
  final int id;
  final int categoryId;
  final String name;
  final int stock;

  UpdateItem(this.id, this.categoryId, this.name, this.stock);

  @override
  List<Object> get props => [id, categoryId, name, stock];
}

class DeleteItem extends ItemEvent {
  final int id;

  DeleteItem(this.id);

  @override
  List<Object> get props => [id];
}