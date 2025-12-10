import 'package:flutter/material.dart';
import 'dart:async'; // Diperlukan untuk Timer

class PaymentLoadingScreen extends StatefulWidget {
  const PaymentLoadingScreen({super.key});

  @override
  State<PaymentLoadingScreen> createState() => _PaymentLoadingScreenState();
}

class _PaymentLoadingScreenState extends State<PaymentLoadingScreen> {
  // Status apakah sedang loading atau sudah sukses
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    startLoadingProcess();
  }

  // Fungsi untuk simulasi proses loading
  void startLoadingProcess() {
    // 1. Tahan di status Loading selama 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isLoading = false; // Ubah status menjadi Sukses (muncul centang)
        });
      }

      // 2. Tahan di status Sukses selama 2 detik, lalu pindah ke Home
      Timer(const Duration(seconds: 2), () {
        if (mounted) {
          // Navigasi ke Home dan hapus semua history route sebelumnya
          // agar user tidak bisa menekan tombol back ke halaman loading/pembayaran
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Latar belakang abu muda
      body: Center(
        // AnimatedSwitcher membuat transisi halus antara loading dan centang
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            // Efek animasi scale (membesar saat muncul)
            return ScaleTransition(scale: animation, child: child);
          },
          // Pilih widget berdasarkan status _isLoading
          child: _isLoading
              ? _buildLoadingState()
              : _buildSuccessState(),
        ),
      ),
    );
  }

  // --- WIDGET TAMPILAN LOADING BERPUTAR ---
  Widget _buildLoadingState() {
    return Column(
      key: const ValueKey(1), // Key unik untuk AnimatedSwitcher
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Ganti "Selamat Datang" dengan ini:
        SizedBox(
          width: 80, height: 80,
          child: CircularProgressIndicator(
            color: const Color(0xFFFF7449), // Warna Orange aplikasi
            strokeWidth: 8,
            backgroundColor: Colors.orange[100],
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          "Memproses Pembayaran...",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Text(
          "Mohon jangan tutup aplikasi ini",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  // --- WIDGET TAMPILAN SUKSES CENTANG ---
  Widget _buildSuccessState() {
    return Column(
      key: const ValueKey(2), // Key unik untuk AnimatedSwitcher
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Ikon Centang Besar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.green[50],
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 100),
        ),
        const SizedBox(height: 30),
        const Text(
          "Pembayaran Terkirim!",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Text(
          "Pesananmu akan segera disiapkan",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }
}