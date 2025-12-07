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
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Visibility Toggles
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _agreedToTerms = false;

  // Error states untuk setiap field
  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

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

  // Validation Methods
  String? _validateUsername(String value) {
    if (value.isEmpty) return "Username wajib diisi";
    if (value.length < 3) return "Username minimal 3 karakter";
    if (value.length > 20) return "Username maksimal 20 karakter";
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return "Username hanya boleh huruf, angka, dan underscore";
    }
    return null;
  }

  String? _validateEmail(String value) {
    if (value.isEmpty) return "Email wajib diisi";
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(value)) {
      return "Format email tidak valid";
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return "Password wajib diisi";
    if (value.length < 6) return "Password minimal 6 karakter";
    return null;
  }

  String? _validateConfirmPassword(String value, String password) {
    if (value.isEmpty) return "Konfirmasi password wajib diisi";
    if (value != password) return "Password dan konfirmasi password tidak sama";
    return null;
  }

  void _handleRegister() {
    // Clear previous errors
    setState(() {
      _usernameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
    });

    // Clear backend error
    context.read<AuthProvider>().clearError();

    // 1. Validate all fields
    final usernameError = _validateUsername(_usernameController.text);
    final emailError = _validateEmail(_emailController.text);
    final passwordError = _validatePassword(_passwordController.text);
    final confirmPasswordError = _validateConfirmPassword(
      _confirmPasswordController.text,
      _passwordController.text,
    );

    // 2. Check if any validation error
    if (usernameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmPasswordError != null) {
      setState(() {
        _usernameError = usernameError;
        _emailError = emailError;
        _passwordError = passwordError;
        _confirmPasswordError = confirmPasswordError;
      });
      return;
    }

    // 3. Check terms agreement
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Anda harus menyetujui Syarat & Ketentuan"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 4. All valid, call provider
    context.read<AuthProvider>().register(
          context,
          username: _usernameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          confirmPassword: _confirmPasswordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil state loading dan error dari provider
    final isLoading = context.select<AuthProvider, bool>((p) => p.isLoading);
    final backendError = context.select<AuthProvider, String?>((p) => p.errorMessage);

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
              height: 150, // h-48 equivalent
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
              height: 130, // h-64 equivalent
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
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      child: Image.asset(
                        'assets/images/logo_oranye.png', // File logo yang sama
                        height: 150, // Ukuran sedikit lebih kecil dari Login agar muat (karena form register panjang)
                        
                        
                      ),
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
                                    onTap: () => context.read<AuthProvider>().clearError(),
                                    child: Icon(Icons.close, color: Colors.red.shade700, size: 18),
                                  ),
                                ],
                              ),
                            ),

                          // Username
                          _buildLabel("Nama pengguna"),
                          _buildTextField(
                            controller: _usernameController,
                            hint: "Masukkan nama pengguna",
                            icon: Icons.person_outline,
                            errorText: _usernameError,
                            onChanged: (_) {
                              if (_usernameError != null) {
                                setState(() => _usernameError = null);
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // Email
                          _buildLabel("Alamat email"),
                          _buildTextField(
                            controller: _emailController,
                            hint: "Masukkan alamat email",
                            icon: Icons.email_outlined,
                            inputType: TextInputType.emailAddress,
                            errorText: _emailError,
                            onChanged: (_) {
                              if (_emailError != null) {
                                setState(() => _emailError = null);
                              }
                            },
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
                            errorText: _passwordError,
                            onChanged: (_) {
                              if (_passwordError != null) {
                                setState(() => _passwordError = null);
                              }
                            },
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
                            errorText: _confirmPasswordError,
                            onChanged: (_) {
                              if (_confirmPasswordError != null) {
                                setState(() => _confirmPasswordError = null);
                              }
                            },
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
            keyboardType: inputType,
            style: const TextStyle(fontSize: 16),
            onChanged: onChanged,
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
                borderSide: BorderSide(color: errorText != null ? Colors.red : primaryOrange, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: errorText != null ? const BorderSide(color: Colors.red, width: 1) : BorderSide.none,
              ),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: primaryOrange),
                      onPressed: onVisibilityToggle,
                    )
                  : (icon != null ? Icon(icon, color: Colors.grey[400]) : null),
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