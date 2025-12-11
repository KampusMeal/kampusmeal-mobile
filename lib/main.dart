import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

// Import file-file yang sudah kita buat (sesuaikan nama project Anda jika perlu)
// Jika error, pastikan path import-nya benar
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/category_ayam_screen.dart';
import 'screens/category_mie_screen.dart';
import 'screens/category_pizza_screen.dart';
import 'screens/category_sate_screen.dart';
import 'screens/restaurant_detail_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/payment_loading_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/edit_address_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/address_screen.dart';
import 'screens/about_screen.dart';
Future<void> main() async {
  // Load environment variables
  await dotenv.load(fileName: ".env");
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
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Kampus Meal',
        debugShowCheckedModeBanner:
            false, // Menghilangkan banner debug di pojok kanan
        // 2. Global Theme: Mengatur warna utama aplikasi sesuai desain (Orange)
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(
              0xFFFF7449,
            ), // Warna utama dari desain Login Anda
            primary: const Color(0xFFFF7449),
            secondary: const Color(0xFFFB923C),
          ),
          scaffoldBackgroundColor: Colors.grey[50],
          // Mengatur font default (Opsional, jika ingin pakai Google Fonts nanti)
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
          '/home': (context) => const HomeScreen(),
          '/explore': (context) => const ExploreScreen(),
          '/category/ayam': (context) => const CategoryAyamScreen(),
          '/category/mie': (context) => const CategoryMieScreen(),
          '/category/pizza': (context) => const CategoryPizzaScreen(),
          '/category/sate': (context) => const CategorySateScreen(),
          '/restaurant/detail': (context) => const RestaurantDetailScreen(),
          '/checkout': (context) => const CheckoutScreen(),
          '/payment': (context) => const PaymentScreen(),
          '/payment/loading': (context) => const PaymentLoadingScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/profile/edit': (context) => const EditProfileScreen(),
          '/profile/edit-address': (context) => const EditAddressScreen(),
          '/profile/riwayat': (context) => const OrderHistoryScreen(),
          '/order-history': (context) => const OrderHistoryScreen(),
          '/address': (context) => const AddressScreen(),
          '/about': (context) => const AboutScreen(),

        },
      ),
    );
  }
}
