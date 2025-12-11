import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/token_storage.dart';

class AuthProvider with ChangeNotifier {
  // ----------------- STATE -----------------
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Auth state
  bool _isAuthenticated = false;
  String? _token;
  Map<String, dynamic>? _userData;
  
  // Service
  final AuthService _authService = AuthService();
  
  // Controllers untuk Login
  // Note: Controller Register disimpan di UI (RegisterScreen)
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ----------------- GETTERS -----------------
  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  Map<String, dynamic>? get userData => _userData;
  
  // Quick access getters
  String? get username => _userData?['username'];
  String? get email => _userData?['email'];
  String? get userId => _userData?['uid'];
  String? get profileImageUrl => _userData?['profileImageUrl'] ?? _userData?['photoURL'];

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

  // Fungsi Login (Real API Call)
  Future<void> login(BuildContext context) async {
    // 1. Validasi Input
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      _errorMessage = "Email/Username dan Password tidak boleh kosong";
      notifyListeners();
      return;
    }

    // 2. Clear previous error
    _errorMessage = null;

    // 3. Set Loading True
    _isLoading = true;
    notifyListeners();

    // 4. Call API
    final result = await _authService.login(
      identifier: usernameController.text.trim(),
      password: passwordController.text,
    );

    // 5. Set Loading False
    _isLoading = false;

    // 6. Handle result
    if (result['success'] == true) {
      // Success: Save token & user data
      _token = result['token'];
      _userData = result['user'];
      _isAuthenticated = true;

      // Save to local storage
      if (_token != null) {
        await TokenStorage.saveToken(_token!);
      }
      if (_userData != null) {
        await TokenStorage.saveUserData(_userData!);
      }

      notifyListeners();

      if (context.mounted) {
        // Navigate to welcome screen
        Navigator.pushReplacementNamed(context, '/welcome');
      }
    } else {
      // Error
      _errorMessage = result['message'];
      notifyListeners();
    }
  }

  // Fungsi Logout (dengan API call ke backend)
  Future<void> logout(BuildContext context) async {
    // 1. Set loading state
    _isLoading = true;
    notifyListeners();

    // 2. Call API logout (best effort - invalidate token di Firebase)
    // Token akan otomatis ter-attach via ApiClient interceptor
    try {
      await _authService.logout();
      // Ignore result - logout tetap lanjut meskipun API gagal
    } catch (e) {
      // Ignore error - logout tetap lanjut
    }

    // 3. Clear state
    _token = null;
    _userData = null;
    _isAuthenticated = false;
    _errorMessage = null;

    // 4. Clear controllers
    usernameController.clear();
    passwordController.clear();

    // 5. Delete from local storage
    await TokenStorage.clearAll();

    // 6. Set loading false
    _isLoading = false;
    notifyListeners();

    // 7. Navigate to login
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  // Check auth status dari local storage
  Future<void> checkAuthStatus() async {
    // Check if token exists in local storage
    final token = await TokenStorage.getToken();
    final userData = await TokenStorage.getUserData();

    if (token != null && userData != null) {
      _token = token;
      _userData = userData;
      _isAuthenticated = true;
      notifyListeners();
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