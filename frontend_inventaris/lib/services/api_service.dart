import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio();

  // URL Dasar API Anda
  // Gunakan 10.0.2.2 jika menggunakan Emulator Android
  // Gunakan IP Address WiFi komputer Anda (misal: 192.168.1.x) jika menggunakan HP fisik
  final String baseUrl = 'http://127.0.0.1:8000/api';

  ApiService() {
    _dio.options.baseUrl = baseUrl;
    
    // Menambahkan Interceptor untuk menyisipkan Token JWT otomatis
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Ambil token dari penyimpanan lokal
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');

        // Jika token ada, masukkan ke header Authorization
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        // Atur header default agar server menerima format JSON
        options.headers['Accept'] = 'application/json';
        
        return handler.next(options);
      },
    ));
  }

  // Getter untuk memanggil Dio dari luar kelas ini
  Dio get client => _dio;
}