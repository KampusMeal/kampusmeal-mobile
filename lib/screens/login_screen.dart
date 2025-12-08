import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Error states
  String? _identifierError;
  String? _passwordError;

  final primaryOrange = const Color(0xFFFF7449);

  // Validation methods
  String? _validateIdentifier(String value) {
    if (value.isEmpty) return "Email/Username wajib diisi";
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return "Password wajib diisi";
    // TIDAK ADA VALIDASI LAIN untuk security reasons
    return null;
  }

  void _handleLogin(BuildContext context, AuthProvider authProvider) {
    // Clear previous errors
    setState(() {
      _identifierError = null;
      _passwordError = null;
    });

    // Clear backend error
    authProvider.clearError();

    // Validate fields
    final identifierError = _validateIdentifier(authProvider.usernameController.text);
    final passwordError = _validatePassword(authProvider.passwordController.text);

    if (identifierError != null || passwordError != null) {
      setState(() {
        _identifierError = identifierError;
        _passwordError = passwordError;
      });
      return;
    }

    // All valid, call login
    authProvider.login(context);
  }

  @override
  Widget build(BuildContext context) {
    // Mengakses provider
    final authProvider = Provider.of<AuthProvider>(context);
    final backendError = authProvider.errorMessage;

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
              height: 100,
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
              height: 100,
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
                   Container(
                      margin: const EdgeInsets.only(bottom: 20), // Jarak ke bawah
                      child: Image.asset(
                        'assets/images/logo_oranye.png', // Pakai file yang sudah ada
                        height: 150, // Sesuaikan ukuran tinggi logo
                        
                        color: primaryOrange, 
                      ),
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
                          // Backend Error Display
                          if (backendError != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      backendError,
                                      style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => authProvider.clearError(),
                                    child: Icon(Icons.close, color: Colors.red.shade700, size: 18),
                                  ),
                                ],
                              ),
                            ),

                          // Input Username/Email
                          _buildLabel("Email/Nama pengguna", primaryOrange),
                          _buildTextField(
                            controller: authProvider.usernameController,
                            hint: "Masukkan email atau username",
                            errorText: _identifierError,
                            onChanged: (_) {
                              if (_identifierError != null) {
                                setState(() => _identifierError = null);
                              }
                            },
                          ),
                          
                          const SizedBox(height: 20),

                          // Input Password
                          _buildLabel("Kata sandi", primaryOrange),
                          _buildTextField(
                            controller: authProvider.passwordController,
                            hint: "Masukkan kata sandi",
                            isPassword: true,
                            isVisible: authProvider.isPasswordVisible,
                            onVisibilityToggle: authProvider.togglePasswordVisibility,
                            errorText: _passwordError,
                            onChanged: (_) {
                              if (_passwordError != null) {
                                setState(() => _passwordError = null);
                              }
                            },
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
                              onPressed: authProvider.isLoading ? null : () => _handleLogin(context, authProvider),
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

  // Helper untuk TextField dengan error handling
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool isPassword = false,
    bool isVisible = false,
    VoidCallback? onVisibilityToggle,
    String? errorText,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && !isVisible,
            style: const TextStyle(fontSize: 16),
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400]),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: errorText != null ? Colors.red : primaryOrange,
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: errorText != null
                    ? const BorderSide(color: Colors.red, width: 1)
                    : BorderSide.none,
              ),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        isVisible ? Icons.visibility : Icons.visibility_off,
                        color: primaryOrange,
                      ),
                      onPressed: onVisibilityToggle,
                    )
                  : null,
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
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