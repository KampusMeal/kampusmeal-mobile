import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          // -------------------------------------------------------
          // 1. KONTEN UTAMA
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
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.chevron_left, color: Color(0xFFFF7449)),
                            ),
                          ),
                          const Text(
                            "Tentang KampusMeal", 
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
                          ),
                        ],
                      ),
                    ),
                    
                    // Dekorasi Apel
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

                // --- B. CONTENT CARDS ---
                Transform.translate(
                  offset: const Offset(0, -50),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        
                        // 1. MAIN CARD (Logo, Desc, Hex Color)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: Column(
                            children: [
                              // Logo Area
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.restaurant_menu, size: 50, color: Color(0xFFFF7449)),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text("Kampus", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF7449), height: 1)),
                                      Text("Meal", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF7449), height: 1)),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.lunch_dining, size: 50, color: Color(0xFFFF7449)),
                                ],
                              ),
                              const SizedBox(height: 24),
                              
                              // Description
                              const Text(
                                "Banyak mahasiswa dan dosen di kampus kesulitan mengatur waktu makan di sela kuliah. Antrean panjang di kantin menyebabkan waktu istirahat habis hanya untuk memesan. KampusMeal hadir sebagai solusi digital pemesanan makanan kantin, memungkinkan pengguna melihat menu, memesan, dan menerima notifikasi saat pesanan siap, langsung dari aplikasi mobile.",
                                textAlign: TextAlign.justify,
                                style: TextStyle(color: Colors.black87, fontSize: 13, height: 1.5),
                              ),
                              const SizedBox(height: 24),

                              // Hex Color Section
                              const Text("Hex Color", style: TextStyle(color: Color(0xFFFF7449), fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildColorSwatch(const Color(0xFFFF7449), "#FF6B35"),
                                  const SizedBox(width: 16),
                                  _buildColorSwatch(const Color(0xFF14B8A6), "#14B8A6"), // Teal
                                  const SizedBox(width: 16),
                                  _buildColorSwatch(const Color(0xFF2D3436), "#2D3436"),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 2. INSTAGRAM STYLE CARD
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              // Insta Header
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 36, height: 36,
                                          decoration: const BoxDecoration(
                                            gradient: LinearGradient(colors: [Colors.purple, Colors.pink]),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Center(child: Text("AIF", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                                        ),
                                        const SizedBox(width: 10),
                                        const Text("AbiIrgiFajri", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                      ],
                                    ),
                                    const Icon(Icons.more_horiz, color: Colors.grey),
                                  ],
                                ),
                              ),
                              
                              // Insta Image (Placeholder Team)
                              AspectRatio(
                                aspectRatio: 1 / 1, // Membuatnya persegi 1:1 ala Instagram
                                child: Container(
                                  width: double.infinity,
                                  color: Colors.grey[200], // Placeholder warna loading
                                  child: Image.asset(
                                    'assets/images/team_photo.png', // <--- PASTIKAN NAMA FILE INI SESUAI DENGAN PNG ANDA
                                    fit: BoxFit.cover, // Agar gambar mengisi penuh kotak tanpa terdistorsi
                                  ),
                                ),
                              ),

                              // Insta Actions & Caption
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: const [
                                            Icon(Icons.favorite_border, size: 28),
                                            SizedBox(width: 16),
                                            Icon(Icons.chat_bubble_outline, size: 28),
                                            SizedBox(width: 16),
                                            Icon(Icons.send, size: 28),
                                          ],
                                        ),
                                        const Icon(Icons.bookmark_border, size: 28),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    RichText(
                                      text: const TextSpan(
                                        style: TextStyle(color: Colors.black, fontSize: 13),
                                        children: [
                                          TextSpan(text: "AbiIrgiFajri ", style: TextStyle(fontWeight: FontWeight.bold)),
                                          TextSpan(text: "Dipilih oleh Bahlil untuk membuat KampusMeal sebagai solusi pemesanan makanan di kantin kampus. "),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // 3. CREATORS CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: Column(
                            children: const [
                              Text("Creators", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFFF7449))),
                              SizedBox(height: 4),
                              Text("pantai bosowa 2.0", style: TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic)),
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

          // -------------------------------------------------------
          // 2. BOTTOM NAV (RAPAT)
          // -------------------------------------------------------
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 15, bottom: 20), 
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)), 
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/home'), icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey)),
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/explore'), icon: const Icon(Icons.grid_view_rounded, size: 30, color: Colors.grey)),
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/profile'), icon: const Icon(Icons.person_rounded, size: 30, color: Color(0xFFFF7449))), 
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildColorSwatch(Color color, String hexCode) {
    return Column(
      children: [
        Container(
          width: 60, height: 60,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5)],
          ),
        ),
        Text(hexCode, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      width: 60, height: 60,
      decoration: BoxDecoration(color: Colors.grey[600], shape: BoxShape.circle),
    );
  }
}