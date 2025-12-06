import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mengakses provider
    final authProvider = Provider.of<AuthProvider>(context);
    final primaryOrange = const Color(0xFFFF7449); // Warna #ff7449 dari desain

    return Scaffold(
      backgroundColor: Colors.grey[50], // bg-gray-50
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            // --- 1. Top Orange Wave ---
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 200,
              child: ClipPath(
                clipper: TopWaveClipper(),
                child: Container(color: primaryOrange),
              ),
            ),

            // --- 2. Bottom Orange Wave ---
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 250,
              child: ClipPath(
                clipper: BottomWaveClipper(),
                child: Container(color: primaryOrange),
              ),
            ),

            // --- 3. Main Content ---
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    
                    // Logo Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.restaurant, size: 48, color: primaryOrange),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Kampus", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primaryOrange, height: 1)),
                            Text("Meal", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primaryOrange, height: 1)),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.flatware, size: 48, color: primaryOrange),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Login Card
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Input Username
                          _buildLabel("Nama pengguna", primaryOrange),
                          TextField(
                            controller: authProvider.usernameController,
                            decoration: _inputDecoration("Masukkan nama pengguna", primaryOrange),
                          ),
                          
                          const SizedBox(height: 20),

                          // Input Password
                          _buildLabel("Kata sandi", primaryOrange),
                          TextField(
                            controller: authProvider.passwordController,
                            obscureText: !authProvider.isPasswordVisible,
                            decoration: _inputDecoration("Masukkan kata sandi", primaryOrange).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  authProvider.isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                  color: primaryOrange,
                                ),
                                onPressed: authProvider.togglePasswordVisibility,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Forgot Password
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(padding: EdgeInsets.zero),
                              child: Text(
                                "Lupa kata sandi?",
                                style: TextStyle(color: primaryOrange, decoration: TextDecoration.underline),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: authProvider.isLoading ? null : () => authProvider.login(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryOrange,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 5,
                              ),
                              child: authProvider.isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text("Masuk", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Sign Up Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Belum punya akun? ", style: TextStyle(color: primaryOrange)),
                              GestureDetector(
                                onTap: () {Navigator.pushNamed(context, '/register');},
                                child: Text(
                                  "Daftar di sini",
                                  style: TextStyle(color: primaryOrange, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper untuk Label
  Widget _buildLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }

  // Helper untuk Style Input
  InputDecoration _inputDecoration(String hint, Color color) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: 2),
      ),
    );
  }
}

// --- CUSTOM CLIPPERS UNTUK MEMBUAT EFEK GELOMBANG (WAVE) ---

class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.7);
    // Membuat kurva bezier sederhana untuk meniru gelombang atas
    path.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.6, size.width, size.height * 0.9);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.4);
    // Membuat kurva bezier untuk gelombang bawah
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.8, size.width, size.height * 0.5);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}