import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'item_event.dart';
import 'item_state.dart';
import '../../services/api_service.dart';
import '../../models/item_model.dart';

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final ApiService apiService;

  ItemBloc({required this.apiService}) : super(ItemInitial()) {
    
    // Read
    on<FetchItems>((event, emit) async {
      emit(ItemLoading());
      try {
        final response = await apiService.client.get('/items');
        final List<dynamic> data = response.data;
        final items = data.map((json) => ItemModel.fromJson(json)).toList();
        emit(ItemLoaded(items));
      } on DioException catch (e) {
        emit(ItemError(e.response?.data['message'] ?? 'Gagal memuat barang'));
      }
    });

    // Create
    on<AddItem>((event, emit) async {
      try {
        await apiService.client.post('/items', data: {
          'category_id': event.categoryId,
          'name': event.name,
          'stock': event.stock,
        });
        add(FetchItems());
      } catch (e) {
        emit(ItemError('Gagal menambahkan barang'));
      }
    });

    // Update
    on<UpdateItem>((event, emit) async {
      try {
        await apiService.client.put('/items/${event.id}', data: {
          'category_id': event.categoryId,
          'name': event.name,
          'stock': event.stock,
        });
        add(FetchItems());
      } catch (e) {
        emit(ItemError('Gagal mengupdate barang'));
      }
    });

    // Delete
    on<DeleteItem>((event, emit) async {
      try {
        await apiService.client.delete('/items/${event.id}');
        add(FetchItems());
      } catch (e) {
        emit(ItemError('Gagal menghapus barang'));
      }
    });
  }
}