import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controller Text (Local State karena bersifat form input sementara)
  final _usernameController = TextEditingController(text: "Muh Fajri Farid");
  final _emailController = TextEditingController(text: "iniemailnyafajri@unhas.ac.id");
  final _passwordController = TextEditingController(text: "IniPasswordWIR2025");
  final _confirmPasswordController = TextEditingController();

  // Visibility Toggles
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _agreedToTerms = false;

  final primaryOrange = const Color(0xFFFF7449);
  final tealColor = const Color(0xFF2DD4BF); // Warna teal dari desain (tailwind teal-400)

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    // 1. Validasi Input Dasar
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Konfirmasi password tidak cocok!")),
      );
      return;
    }
    
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Anda harus menyetujui Syarat & Ketentuan.")),
      );
      return;
    }

    // 2. Panggil Provider
    context.read<AuthProvider>().register(
      context,
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil state loading dari provider
    final isLoading = context.select<AuthProvider, bool>((p) => p.isLoading);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            // --- 1. Top Orange Wave (Sedikit lebih pendek dari Login) ---
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180, // h-48 equivalent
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
              height: 200, // h-64 equivalent
              child: ClipPath(
                clipper: BottomWaveClipper(),
                child: Container(color: primaryOrange),
              ),
            ),

            // --- 3. Main Content ---
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Logo Section (Compact Version)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.restaurant, size: 40, color: primaryOrange),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Kampus", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryOrange, height: 1)),
                            Text("Meal", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryOrange, height: 1)),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.flatware, size: 40, color: primaryOrange),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Register Card
                    Container(
                      padding: const EdgeInsets.all(24),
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
                          // Username
                          _buildLabel("Nama pengguna"),
                          _buildTextField(
                            controller: _usernameController,
                            hint: "Masukkan nama pengguna",
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 16),

                          // Email
                          _buildLabel("Alamat email"),
                          _buildTextField(
                            controller: _emailController,
                            hint: "Masukkan alamat email",
                            icon: Icons.email_outlined,
                            inputType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),

                          // Password
                          _buildLabel("Kata sandi"),
                          _buildTextField(
                            controller: _passwordController,
                            hint: "Masukkan kata sandi",
                            isPassword: true,
                            isVisible: _isPasswordVisible,
                            onVisibilityToggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                          const SizedBox(height: 16),

                          // Confirm Password
                          _buildLabel("Konfirmasi kata sandi"),
                          _buildTextField(
                            controller: _confirmPasswordController,
                            hint: "Konfirmasi kata sandi",
                            isPassword: true,
                            isVisible: _isConfirmPasswordVisible,
                            onVisibilityToggle: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                          ),
                          const SizedBox(height: 20),

                          // Terms Checkbox
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 24,
                                width: 24,
                                child: Checkbox(
                                  value: _agreedToTerms,
                                  activeColor: tealColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  onChanged: (val) => setState(() => _agreedToTerms = val ?? false),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: const TextStyle(color: Colors.black87, fontSize: 14),
                                    children: [
                                      const TextSpan(text: "Dengan mendaftar, saya setuju dengan "),
                                      TextSpan(text: "Syarat, Ketentuan", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const TextSpan(text: " dan "),
                                      TextSpan(text: "Kebijakan Privasi", style: const TextStyle(fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Register Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _handleRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryOrange,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 5,
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text("Daftar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Login Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Sudah punya akun? ", style: TextStyle(color: primaryOrange, fontSize: 14)),
                              GestureDetector(
                                onTap: () => Navigator.pop(context), // Kembali ke Login
                                child: Text(
                                  "Masuk di sini",
                                  style: TextStyle(color: primaryOrange, fontWeight: FontWeight.bold, decoration: TextDecoration.underline, fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets untuk Clean Code ---
  
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: TextStyle(color: primaryOrange, fontWeight: FontWeight.bold, fontSize: 15),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    bool isPassword = false,
    bool isVisible = false,
    VoidCallback? onVisibilityToggle,
    TextInputType inputType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword && !isVisible,
        keyboardType: inputType,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: primaryOrange, width: 2),
          ),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: primaryOrange),
                  onPressed: onVisibilityToggle,
                )
              : (icon != null ? Icon(icon, color: Colors.grey[400]) : null),
        ),
      ),
    );
  }
}

// --- CLIPPERS (Bisa dipindah ke file utils/clippers.dart untuk reusability) ---

class TopWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.25, size.height, size.width * 0.5, size.height * 0.7);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.4, size.width, size.height * 0.8);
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
    path.lineTo(0, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.25, 0, size.width * 0.5, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.6, size.width, size.height * 0.4);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}