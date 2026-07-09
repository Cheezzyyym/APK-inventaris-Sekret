import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'category_event.dart';
import 'category_state.dart';
import '../../services/api_service.dart';
import '../../models/category_model.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final ApiService apiService;

  CategoryBloc({required this.apiService}) : super(CategoryInitial()) {
    
    // Menangani aksi FetchCategories
    on<FetchCategories>((event, emit) async {
      emit(CategoryLoading());
      try {
        // Memanggil API GET /categories
        final response = await apiService.client.get('/categories');
        
        // Mengubah data JSON menjadi List<CategoryModel>
        final List<dynamic> data = response.data;
        final categories = data.map((json) => CategoryModel.fromJson(json)).toList();
        
        // Memancarkan state Loaded berisi data kategori
        emit(CategoryLoaded(categories));
      } on DioException catch (e) {
        emit(CategoryError(e.response?.data['message'] ?? 'Gagal memuat kategori'));
      }
    });
    
    // Menangani aksi AddCategory
    on<AddCategory>((event, emit) async {
      try {
        await apiService.client.post('/categories', data: {
          'name': event.name
        });
        add(FetchCategories()); // Refresh data setelah berhasil
      } catch (e) {
        emit(CategoryError('Gagal menambahkan kategori'));
      }
    });

    // Menangani aksi UpdateCategory
    on<UpdateCategory>((event, emit) async {
      try {
        await apiService.client.put('/categories/${event.id}', data: {
          'name': event.name
        });
        add(FetchCategories()); // Refresh data setelah berhasil
      } catch (e) {
        emit(CategoryError('Gagal mengupdate kategori'));
      }
    });

    // Menangani aksi DeleteCategory
    on<DeleteCategory>((event, emit) async {
      try {
        await apiService.client.delete('/categories/${event.id}');
        add(FetchCategories()); // Refresh data setelah berhasil
      } catch (e) {
        emit(CategoryError('Gagal menghapus kategori'));
      }
    });
  }
}