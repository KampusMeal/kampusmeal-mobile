import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  // ----------------- STATE -----------------
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Service
  final AuthService _authService = AuthService();
  
  // Controllers untuk Login
  // Note: Controller Register disimpan di UI (RegisterScreen)
  final TextEditingController usernameController = TextEditingController(text: "IrgiFajriAbi");
  final TextEditingController passwordController = TextEditingController();

  // ----------------- GETTERS -----------------
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ----------------- ACTIONS -----------------

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Toggle mata (Show/Hide Password)
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners(); // Memberitahu UI untuk update
  }

  // Fungsi Login (Simulasi)
  Future<void> login(BuildContext context) async {
    // 1. Validasi Input
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username dan Password tidak boleh kosong")),
      );
      return;
    }

    // 2. Set Loading True
    _isLoading = true;
    notifyListeners();

    // 3. Simulasi delay request network (2 detik)
    await Future.delayed(const Duration(seconds: 2));

    // 4. Set Loading False
    _isLoading = false;
    notifyListeners();

    // 5. Login Sukses & Navigasi
    print("Login Sukses: ${usernameController.text}");
    
    if (context.mounted) {
      // --- UPDATE PENTING DISINI ---
      // Arahkan ke Welcome Screen, dan 'pushReplacement' agar user tidak bisa back ke Login
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  // Fungsi Register (Real API Call)
  Future<void> register(BuildContext context, {
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    // 1. Clear previous error
    _errorMessage = null;
    
    // 2. Set loading true
    _isLoading = true;
    notifyListeners();

    // 3. Call API
    final result = await _authService.register(
      username: username,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );

    // 4. Set loading false
    _isLoading = false;

    // 5. Handle result
    if (result['success'] == true) {
      // Success
      notifyListeners();
      
      if (context.mounted) {
        // Tampilkan notifikasi sukses
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Registrasi Berhasil! Silakan Login.'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        
        // Kembali ke halaman Login
        Navigator.pop(context);
      }
    } else {
      // Error
      _errorMessage = result['message'];
      notifyListeners();
      
      // Tampilkan error di UI (akan ditampilkan di RegisterScreen)
    }
  }
}