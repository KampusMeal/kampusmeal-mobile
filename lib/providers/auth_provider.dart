import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  // State
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  
  // Controllers untuk mengambil input text
  final TextEditingController usernameController = TextEditingController(text: "Fajri Farid");
  final TextEditingController passwordController = TextEditingController();

  // Getters
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;

  // Toggle mata (Show/Hide Password)
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners(); // Memberitahu UI untuk update
  }

  // Fungsi Login (Nanti kita hubungkan ke Firebase/API di sini)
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
  }
}