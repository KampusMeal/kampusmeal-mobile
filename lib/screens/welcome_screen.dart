import 'dart:async';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late AnimationController _textController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animasi Text (Fade In & Scale)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(parent: _textController, curve: Curves.easeOut);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutBack),
    );

    // Mulai animasi text
    _textController.forward();

    // 2. Timer Navigasi (2.5 Detik ke Dashboard)
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        // Ganti '/home' dengan nama route dashboard/home Anda nantinya
        Navigator.pushReplacementNamed(context, '/home'); 
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // -----------------------------------------------------------
          // 1. BACKGROUND GRADIENT
          // -----------------------------------------------------------
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF7449), // Orange 400
                  Color(0xFFFF7449), // Orange 500
                  Color(0xFFFF7449), // Orange 600
                ],
              ),
            ),
          ),

          // -----------------------------------------------------------
          // 2. BACKGROUND DECORATION (APPLE ASSETS)
          // -----------------------------------------------------------
          
          // Apple Kanan Atas (Kecil)
          Positioned(
            top: -20,
            right: -40,
            child: Transform.rotate(
              angle: 0.5,
              child: Image.asset(
                'assets/images/apple_bg1.png',
                width: 300,
                color: Colors.white.withValues(alpha: 0.8), // Opacity samar
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),

          // Apple Kiri Bawah (Sangat Besar)
          Positioned(
            bottom: -50,
            left: -80,
            child: Transform.rotate(
              angle: -0.5,
              child: Image.asset(
                'assets/images/apple_bg2.png',
                width: 400,
                color: Colors.white.withValues(alpha: 0.8), // Opacity samar
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),

          // -----------------------------------------------------------
          // 3. BOTTOM WAVE DECORATION (PUTIH)
          // -----------------------------------------------------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 150,
            child: ClipPath(
              clipper: SimpleWaveClipper(),
              child: Container(color: Colors.grey[50]), // Warna background dashboard (biasanya putih/abu muda)
            ),
          ),

          // -----------------------------------------------------------
          // 4. MAIN CONTENT (TEXT & LOADING)
          // -----------------------------------------------------------
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animasi Text "Selamat datang!"
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: const Text(
                      "Selamat datang!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Loading Dots Animation
                const _BouncingDots(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGET LOADING DOTS (Bounce Animation) ---
class _BouncingDots extends StatefulWidget {
  const _BouncingDots();

  @override
  State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots> with SingleTickerProviderStateMixin {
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Logika bounce wave sederhana
            double value = (_controller.value + (index * 0.2)) % 1.0;
            double translate = -10 * (0.5 - (value - 0.5).abs()) * 2; // Naik turun

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, translate),
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

// --- CLIPPER GELOMBANG BAWAH SEDERHANA ---
class SimpleWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(0, size.height); // Kiri bawah
    path.lineTo(0, size.height * 0.4); // Naik ke kiri
    
    // Kurva Gelombang
    path.quadraticBezierTo(
      size.width * 0.25, size.height * 0.8, // Control Point 1
      size.width * 0.5, size.height * 0.6,  // End Point 1 / Start 2
    );
    path.quadraticBezierTo(
      size.width * 0.75, size.height * 0.4, // Control Point 2
      size.width, size.height * 0.7,        // End Point 2
    );

    path.lineTo(size.width, size.height); // Kanan bawah
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}