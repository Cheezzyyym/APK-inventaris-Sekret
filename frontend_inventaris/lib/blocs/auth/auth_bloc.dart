import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../../services/api_service.dart';
import '../../../models/user_model.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;

  AuthBloc({required this.apiService}) : super(AuthInitial()) {
    
    // Menangani Event Login
    on<AuthLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final response = await apiService.client.post('/login', data: {
          'email': event.email,
          'password': event.password,
        });

        // Simpan Token JWT ke SharedPreferences
        final token = response.data['access_token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);

        // Ambil data user yang login
        final userResponse = await apiService.client.get('/me', 
          options: Options(headers: {'Authorization': 'Bearer $token'})
        );
        
        final user = UserModel.fromJson(userResponse.data);
        emit(AuthAuthenticated(user));

      } on DioException catch (e) {
        emit(AuthError(e.response?.data['error'] ?? 'Login Gagal. Periksa koneksi Anda.'));
      }
    });

    // Menangani Event Logout
    on<AuthLogoutRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await apiService.client.post('/logout');
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('jwt_token');
        emit(AuthUnauthenticated());
      } catch (e) {
        emit(AuthUnauthenticated()); // Tetap keluarkan user meskipun API error
      }
    });
  }
}