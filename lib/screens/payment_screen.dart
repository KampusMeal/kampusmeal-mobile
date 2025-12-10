import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // 1. Import Paket Ini

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  // State untuk nama file
  String? _uploadedFileName;
  
  // 2. Inisialisasi Picker
  final ImagePicker _picker = ImagePicker();

  // 3. Fungsi Ambil Gambar (Kamera/Galeri)
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      
      if (image != null) {
        // Jika user berhasil memilih gambar
        setState(() {
          _uploadedFileName = image.name; // Simpan nama file
        });
        
        // Tutup menu pilihan (Bottom Sheet)
        if (mounted) Navigator.pop(context); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Bukti pembayaran berhasil diupload!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  // 4. Fungsi Menampilkan Menu Pilihan
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Pilih Sumber Gambar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Color(0xFFFF7449)),
                  title: const Text("Ambil dari Galeri"),
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Color(0xFFFF7449)),
                  title: const Text("Ambil Foto Kamera"),
                  onTap: () => _pickImage(ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          // -------------------------------------------------------
          // 1. KONTEN UTAMA (SCROLLABLE)
          // -------------------------------------------------------
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                // --- A. HEADER SECTION ---
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Background Orange
                    Container(
                      height: 220,
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 50, left: 24, right: 24),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [Color(0xFFFF7449), Color(0xFFFF7449), Color(0xFFFF7449)],
                        ),
                        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -20, right: -40,
                            child: Transform.rotate(
                              angle: -0.2,
                              child: Image.asset('assets/images/apple_bg.png', width: 250, color: Colors.white.withValues(alpha: 0.15), colorBlendMode: BlendMode.srcIn),
                            ),
                          ),
                        ],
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
                

                // --- B. CONTENT CARD ---
                Transform.translate(
                  offset: const Offset(0, -100),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Tombol Back & Title
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  width: 48, height: 48,
                                  decoration: const BoxDecoration(color: Color(0xFFFF7449), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)]),
                                  child: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Text("Pembayaran", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF7449))),
                            ],
                          ),
                          

                          const SizedBox(height: 24),

                          // Payment Info Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.orange[50]!, Colors.orange[100]!]),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Yam.Limau - Dana", style: TextStyle(fontSize: 14, color: Colors.black87)),
                                    const SizedBox(height: 2),
                                    
                                  ],
                                ),
                                const Text("Rp70.000", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // --- QRIS CARD ---
                          Container(
                            width: double.infinity, // Lebar penuh mengikuti kartu putih
                            margin: const EdgeInsets.symmetric(vertical: 16), // Jarak atas bawah dikit
                            child: Image.asset(
                              'assets/images/qris.png', // Pastikan file png Anda adalah gambar QRIS lengkap
                              fit: BoxFit.contain, // Menyesuaikan ukuran agar gambar tidak terpotong
                            ),
                          ),

                          const SizedBox(height: 24),

                          // --- UPLOAD BUTTON (PANGGIL FUNGSI SHOW OPTIONS) ---
                          GestureDetector(
                            onTap: _showImageSourceOptions, // <--- PANGGIL FUNGSI INI
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7449),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(color: const Color(0xFFFF7449).withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.upload_file, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text("Upload bukti pembayaran", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),

                          // Status Upload
                          if (_uploadedFileName != null)
                            Container(
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                border: Border.all(color: Colors.green),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text("File berhasil diupload: $_uploadedFileName", style: const TextStyle(color: Colors.green, fontSize: 12))),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // -------------------------------------------------------
          // 2. BOTTOM NAVIGATION BAR
          // -------------------------------------------------------
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/home'), icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey)),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.grid_view_rounded, size: 30, color: Color(0xFFFF7449))),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.person_rounded, size: 30, color: Colors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}