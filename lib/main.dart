import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Import file-file yang sudah kita buat
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart'; // IMPORT BARU: Jangan lupa file home_screen.dart harus sudah dibuat

void main() {
  runApp(const KampusMealApp());
}

class KampusMealApp extends StatelessWidget {
  const KampusMealApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. MultiProvider: Syarat Wajib State Management [Requirements: Poin 19, 20]
    // Kita bungkus seluruh aplikasi agar AuthProvider bisa diakses dari mana saja.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'Kampus Meal',
        debugShowCheckedModeBanner: false, // Menghilangkan banner debug di pojok kanan
        
        // 2. Global Theme: Mengatur warna utama aplikasi sesuai desain (Orange)
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF7449), // Warna utama dari desain Login Anda
            primary: const Color(0xFFFF7449),
            secondary: const Color(0xFFFB923C),
          ),
          scaffoldBackgroundColor: Colors.grey[50],
          // Mengatur font default
          fontFamily: 'Roboto', 
        ),

        // 3. Routing: Mengatur alur navigasi halaman
        // Kita mulai dari SplashScreen
        home: const SplashScreen(),
        
        // Mendaftarkan nama rute agar navigasi lebih rapi
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/home': (context) => const HomeScreen(), // UPDATE: Sekarang mengarah ke HomeScreen asli
        },
      ),
    );
  }
}