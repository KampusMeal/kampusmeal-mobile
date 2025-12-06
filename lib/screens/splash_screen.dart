import 'dart:async';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  
  @override
  void initState() {
    super.initState();
    // Simulasi pengecekan status login (sesuai requirement Auth)
    // Nanti di sini kita masukkan logika cek apakah user sudah login atau belum
    Timer(const Duration(seconds: 3), () {
      // Navigasi ke halaman Login atau Home
      // Navigator.pushReplacementNamed(context, '/login');
      print("Navigasi ke Login Page"); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Gradient (Tailwind: from-orange-400 via-orange-500 to-orange-600)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFB923C), // orange-400
                  Color(0xFFF97316), // orange-500
                  Color(0xFFEA580C), // orange-600
                ],
              ),
            ),
          ),

          // 2. Decorative Background Shapes (Absolute Positioning)
          // Top Left Circle
          Positioned(
            top: -30,
            left: -30,
            child: _DecorativeCircle(size: 200, opacity: 0.2),
          ),
          // Top Right Circle
          Positioned(
            top: 50,
            right: -50,
            child: _DecorativeCircle(size: 300, opacity: 0.2),
          ),
          // Bottom Left Circle
          Positioned(
            bottom: 100,
            left: -50,
            child: _DecorativeCircle(size: 250, opacity: 0.2),
          ),
          
          // Bottom Right decoration
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(100)),
              ),
            ),
          ),

          // 3. Main Content (Center)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Icon (Menggunakan Icon bawaan Flutter untuk efisiensi, 
                // bisa diganti SVG asset jika ingin persis sama)
                const Icon(
                  Icons.restaurant_menu_rounded, 
                  size: 80, 
                  color: Colors.white
                ),
                
                const SizedBox(height: 24),

                // Brand Name
                const Text(
                  "Kampus",
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.5,
                    height: 1.0,
                  ),
                ),
                const Text(
                  "Meal",
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.5,
                    height: 1.0,
                  ),
                ),

                const SizedBox(height: 16),

                // Tagline
                const Text(
                  "Pesan makanan kampus dengan mudah",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w300,
                  ),
                ),

                const SizedBox(height: 48),

                // Loading Indicator (Bouncing Dots)
                const LoadingDots(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGETS KECIL (Clean Code Practice) ---

// Widget untuk lingkaran dekorasi background
class _DecorativeCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _DecorativeCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

// Widget Animasi Loading Dots
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              // Membuat efek wave/bounce sederhana dengan math sin
              double offset = 
                  (indexedOffset(_controller.value, index) * 2 * 3.14159);
              double translateY = -4 * (1 + offset.abs()); // Bounce effect
              
              // Note: Logic animasi ini disederhanakan agar tidak terlalu kompleks
              // Anda bisa menggantinya dengan CircularProgressIndicator jika ingin simpel
              return Container(
                 width: 10,
                 height: 10,
                 decoration: BoxDecoration(
                   color: Colors.white.withOpacity(0.5 + (index * 0.2)),
                   shape: BoxShape.circle,
                 ),
              );
            },
          );
        }),
      ),
    );
  }
  
  double indexedOffset(double value, int index) {
    return (value + (index * 0.2)) % 1.0;
  }
}