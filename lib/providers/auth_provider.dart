import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  // ----------------- STATE -----------------
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  
  // Controllers untuk Login (disimpan di Provider agar state aman)
  // Note: Untuk Register, controller disimpan di UI (RegisterScreen) lalu datanya dikirim ke fungsi register di bawah
  final TextEditingController usernameController = TextEditingController(text: "Fajri Farid");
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
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username dan Password tidak boleh kosong")),
      );
      return;
    }

    _isLoading = true;
    notifyListeners();

    // Simulasi delay request network
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();

    // Navigasi jika sukses (Contoh)
    // Navigator.pushReplacementNamed(context, '/home');
    print("Login Sukses: ${usernameController.text}");
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Login Berhasil! (Mode Simulasi)")),
    );
  }

  // --- TAMBAHAN: FUNGSI REGISTER ---
  Future<void> register(BuildContext context, {
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners(); // Update UI jadi loading

    // Simulasi delay request network (seolah-olah kirim ke Firebase)
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners(); // Matikan loading

    // Validasi sederhana dianggap sukses
    print("Register Sukses: $username ($email)");
    
    // Tampilkan notifikasi sukses
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registrasi Berhasil! Silakan Login."),
          backgroundColor: Colors.green,
        ),
      );
      
      // Kembali ke halaman Login
      Navigator.pop(context); 
    }
  }
}