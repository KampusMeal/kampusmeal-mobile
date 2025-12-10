import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart'; // 1. Import Image Picker
import 'dart:io'; // 2. Import File IO

import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditMode = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  // Variabel untuk menyimpan Foto Baru
  File? _selectedImage; 
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController(text: "12345678");
  final TextEditingController _confirmPasswordController = TextEditingController(text: "12345678");

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController = TextEditingController(text: authProvider.usernameController.text.isNotEmpty ? authProvider.usernameController.text : "Fajri Farid");
    _emailController = TextEditingController(text: "iniemailnyafajri@unhas.ac.id");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- FUNGSI AMBIL GAMBAR ---
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path); // Simpan file gambar
        });
        if (mounted) Navigator.pop(context); // Tutup bottom sheet
      }
    } catch (e) {
      print("Error ambil gambar: $e");
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Ganti Foto Profil", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFFFF7449)),
                title: const Text("Galeri"),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFFFF7449)),
                title: const Text("Kamera"),
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // ---------------------------

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }

  void _saveProfile() {
    setState(() {
      _isEditMode = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil berhasil diperbarui!"), backgroundColor: Colors.green),
    );
  }

  void _logout() {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          // 1. KONTEN UTAMA
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                // HEADER
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 170,
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 50),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [Color(0xFFFF7449), Color(0xFFFF7449), Color(0xFFFF7449)],
                        ),
                        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                      ),
                      child: const Center(
                        child: Text(
                          "Profil anda",
                          style: TextStyle(
                            fontSize: 32, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.white
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -20, right: -40,
                      child: Transform.rotate(
                        angle: -0.2,
                        child: Image.asset('assets/images/apple_bg1.png', width: 250, color: Colors.white.withValues(alpha: 0.15), colorBlendMode: BlendMode.srcIn),
                      ),
                    ),
                    Positioned(
                    top: 16,
                    right: -10,
                    child: Transform.rotate(
                      angle: 0.1,
                      child: Image.asset(
                        'assets/images/apple_bg1.png',
                        width: 320,
                        color: Colors.white.withValues(alpha: 0.99),
                        colorBlendMode: BlendMode.srcIn,
                      ),
                    ),
                  )
                  ],
                ),

                // KONTEN CARD
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _isEditMode ? _buildEditMode() : _buildViewMode(),
                  ),
                ),
              ],
            ),
          ),

          // 2. BOTTOM NAV (V3: MANUAL RAPAT)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 15, bottom: 10), 
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)), 
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/explore'),
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () {}, 
                    icon: const Icon(Icons.person_rounded, size: 30, color: Color(0xFFFF7449)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER: WIDGET FOTO PROFIL ---
  Widget _buildProfileImage({double size = 70}) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey[200]),
      child: ClipOval(
        child: _selectedImage != null
            ? Image.file(_selectedImage!, fit: BoxFit.cover) // Tampilkan foto dari galeri/kamera
            : Image.asset('assets/images/foto_profil.png', fit: BoxFit.cover), // Default Asset
      ),
    );
  }

  // --- VIEW MODE ---
  Widget _buildViewMode() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildProfileImage(), // Panggil Helper Foto
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_nameController.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(_emailController.text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: _toggleEditMode,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                  child: const Icon(Icons.edit, size: 20, color: Colors.black54),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(padding: EdgeInsets.only(left: 24, top: 20, bottom: 10), child: Text("Informasi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF14B8A6)))),
              _buildMenuItem(
  Icons.history, 
  "Riwayat pesanan", 
  onTap: () => Navigator.pushNamed(context, '/order-history'), // <--- Tambah ini
),
              const Divider(height: 2, color: Colors.grey, indent: 20, endIndent: 20),
              _buildMenuItem(
  Icons.map_outlined, 
  "Alamat", 
  onTap: () => Navigator.pushNamed(context, '/address'), // <--- Tambahkan navigasi ini
),
const Divider(height: 1, color: Colors.grey, indent: 20, endIndent: 20),
              _buildMenuItem(
                Icons.info_outline, 
                "Tentang KampusMeal",
                // Tambahkan navigasi ini agar bisa dipencet
                onTap: () => Navigator.pushNamed(context, '/about'), 
              ),
              
              // Versi Aplikasi (Tetap Ada)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16), 
                child: Center(
                  child: Text(
                    "Aplikasi versi 1.0.0", 
                    style: TextStyle(fontSize: 12, color: Colors.grey)
                  )
                )
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D4D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 5,
            ),
            child: const Text("Keluar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  // --- EDIT MODE ---
  Widget _buildEditMode() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))]),
      child: Column(
        children: [
          // Header Edit (Foto dengan tombol ganti)
          Row(
            children: [
              Stack(
                children: [
                  _buildProfileImage(),
                  // Ikon Kamera Kecil
                  Positioned(
                    bottom: 0, right: 0,
                    child: GestureDetector(
                      onTap: _showImagePickerOptions, // Trigger ganti foto
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Color(0xFFFF7449), shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_nameController.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(_emailController.text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const Divider(height: 40, thickness: 1),

          _buildInputLabel("Nama pengguna"),
          _buildTextField(_nameController),
          const SizedBox(height: 16),
          _buildInputLabel("Kata sandi"),
          _buildTextField(_passwordController, isPassword: true, showPass: _showPassword, togglePass: () => setState(() => _showPassword = !_showPassword)),
          const SizedBox(height: 16),
          _buildInputLabel("Konfirmasi kata sandi"),
          _buildTextField(_confirmPasswordController, isPassword: true, showPass: _showConfirmPassword, togglePass: () => setState(() => _showConfirmPassword = !_showConfirmPassword)),
          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text("Simpan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
        child: Icon(icon, color: Colors.black54, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      
      // Gunakan parameter onTap yang dikirim dari atas
      onTap: onTap, 
    );
  }

  Widget _buildInputLabel(String label) {
    return Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(label, style: const TextStyle(color: Color(0xFFFF7449), fontWeight: FontWeight.bold, fontSize: 14))));
  }

  Widget _buildTextField(TextEditingController controller, {bool isPassword = false, bool showPass = false, VoidCallback? togglePass}) {
    return Container(
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[300]!)),
      child: TextField(
        controller: controller,
        obscureText: isPassword && !showPass,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: isPassword ? IconButton(icon: Icon(showPass ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFFF7449)), onPressed: togglePass) : null,
        ),
      ),
    );
  }
}