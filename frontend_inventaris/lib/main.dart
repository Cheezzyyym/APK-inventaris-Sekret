import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Import Service
import 'services/api_service.dart';

// Import BLoC
import 'blocs/auth/auth_bloc.dart';
import 'blocs/category/category_bloc.dart';
import 'blocs/item/item_bloc.dart'; // Import ItemBloc yang baru dibuat

// Import Screens
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provider untuk Autentikasi (Login/Logout)
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(apiService: ApiService()),
        ),
        // Provider untuk Manajemen Kategori
        BlocProvider<CategoryBloc>(
          create: (context) => CategoryBloc(apiService: ApiService()),
        ),
        // Provider untuk Manajemen Barang (Item)
        BlocProvider<ItemBloc>(
          create: (context) => ItemBloc(apiService: ApiService()),
        ),
      ],
      // Bagian child ini wajib ada untuk MultiBlocProvider
      child: MaterialApp(
        title: 'Inventaris App',
        debugShowCheckedModeBanner: false, 
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}