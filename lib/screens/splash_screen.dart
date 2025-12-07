import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for splash animation (2 detik)
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Check auth status dari local storage
    final authProvider = context.read<AuthProvider>();
    await authProvider.checkAuthStatus();
    
    if (!mounted) return;
    
    // Navigate based on auth status
    if (authProvider.isAuthenticated) {
      // User sudah login, langsung ke home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // User belum login, ke login screen
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Warna Oranye Utama sesuai desain
    const Color primaryOrange = Color(0xFFFF7449); 

    return Scaffold(
      backgroundColor: primaryOrange,
      body: Stack(
        alignment: Alignment.center,
        children: [
          // ---------------------------------------------
          // 1. DEKORASI GELOMBANG PUTIH ATAS
          // ---------------------------------------------
          Positioned(
            right: -50,  
            bottom: -100, 
            child: Transform.rotate(
              angle: -0.1, 
              child: Image.asset(
                'assets/images/apple_bg.png', 
                width: 620, 
                color: Colors.white.withValues(alpha: 0.8), 
                colorBlendMode: BlendMode.srcIn, 
              ),
            ),
          ),

          // ---------------------------------------------
          // 2. DEKORASI GELOMBANG PUTIH BAWAH
          // ---------------------------------------------
          Positioned(
            top: 0, left: 0, right: 0, height: 200,
            child: ClipPath(
              clipper: TopWhiteClipper(),
              child: Container(color: Colors.white),
            ),
          ),

          Positioned(
            bottom: 0, left: 0, right: 0, height: 200,
            child: ClipPath(
              clipper: BottomWhiteClipper(),
              child: Container(color: Colors.white),
            ),
          ),

          // ---------------------------------------------
          // 3. LOGO APPLE BACKGROUND (WATERMARK) - [BARU DITAMBAHKAN DISINI]
          // ---------------------------------------------
          

          // ---------------------------------------------
          // 4. LOGO UTAMA DI TENGAH
          // ---------------------------------------------
          Center(
            child: Image.asset(
              'assets/images/logo_putih.png', 
              width: 250, 
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM CLIPPERS (TETAP SAMA) ---

// Pemotong untuk bagian ATAS
class TopWhiteClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.4, size.height * 0.8, size.width, 0);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// Pemotong untuk bagian BAWAH
class BottomWhiteClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, size.height * 0.2);
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.1, 0, size.height);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}