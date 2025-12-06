import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  // ----------------- STATE -----------------
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  
  // Controllers untuk Login
  // Note: Controller Register disimpan di UI (RegisterScreen)
  final TextEditingController usernameController = TextEditingController(text: "IrgiFajriAbi");
  final TextEditingController passwordController = TextEditingController();

  // ----------------- GETTERS -----------------
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;

  // ----------------- ACTIONS -----------------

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

  // Fungsi Register (Simulasi)
  Future<void> register(BuildContext context, {
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners(); 

    // Simulasi delay request network
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners(); 

    // Validasi sederhana dianggap sukses
    print("Register Sukses: $username ($email)");
    
    if (context.mounted) {
      // Tampilkan notifikasi sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registrasi Berhasil! Silakan Login."),
          backgroundColor: Colors.green,
        ),
      );
      
      // Kembali ke halaman Login agar user bisa masuk menggunakan akun barunya
      Navigator.pop(context); 
    }
  }
}