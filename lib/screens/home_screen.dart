import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _selectedCategory = 0; // State untuk kategori yang dipilih

  // Data Dummy Kategori (Sesuai Referensi React & Request Emoji Ayam)
  final List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Ayam', 'icon': '🍗', 'color': Colors.orange},
    {'id': 2, 'name': 'Mie', 'icon': '🍜', 'color': Colors.yellow[700]},
    {'id': 3, 'name': 'Pizza', 'icon': '🍕', 'color': Colors.red},
    {'id': 4, 'name': 'Sate', 'icon': '🍢', 'color': Colors.brown},
    {'id': 5, 'name': 'Lainnya', 'icon': '⋯', 'color': Colors.grey},
  ];

  // Data Dummy Makanan Langganan
  final List<Map<String, dynamic>> subscriptions = [
    {
      'title': 'Yam. limau',
      'subtitle': 'Nasi Daun Jeruk',
      'rating': 5,
      'image': 'assets/images/mie_bowl.png', // <--- TAMBAHKAN BARIS INI
    },
    {
      'title': 'Yam. limau',
      'subtitle': 'Nasi Ayam Bakar',
      'rating': 4,
      'image': 'assets/images/mie_bowl.png', // <--- TAMBAHKAN BARIS INI
    },
    {
      'title': 'Geprek Bensu',
      'subtitle': 'Paket Level 10',
      'rating': 5,
      'image': 'assets/images/mie_bowl.png', // <--- TAMBAHKAN BARIS INI
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Ambil username dari AuthProvider (dari userData yang disimpan di local storage)
    final username = context.select<AuthProvider, String?>((p) => p.username) ?? 'User';

    return Scaffold(
      // Background Body akan ditangani oleh Container Gradient di bawah
      body: Stack(
        children: [
          // ---------------------------------------------------------
          // 1. FULL BACKGROUND GRADIENT (Orange 400 -> 600)
          // ---------------------------------------------------------
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF7449), // Orange 400
                  Color(0xFFFF7449), // Orange 500
                  Color(0xFFFF7449), // Orange 600
                ],
              ),
            ),
          ),

          // ---------------------------------------------------------
          // 2. DEKORASI APEL (TOP RIGHT)
          // ---------------------------------------------------------
          Positioned(
            top: -1,
            right: -10,
            child: Transform.rotate(
              angle: -0.1,
              child: Image.asset(
                'assets/images/apple_bg1.png',
                width: 350,
                color: Colors.white.withValues(alpha: 0.99),
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),

          // ---------------------------------------------------------
          // 3. KONTEN SCROLLABLE
          // ---------------------------------------------------------
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 60, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER GREETING ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Halo, $username!",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        "Mau makan apa hari ini?",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- SECTION 1: LANGGANAN KAMU (White Card) ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Judul Section
                      const Text(
                        "Langganan kamu nih!",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 40, 221, 106), // Teal color (Tailwind teal-500)
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Horizontal Scroll List
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: subscriptions.map((sub) {
                            return _buildSubscriptionCard(sub);
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // --- SECTION 2: PILIHAN KATEGORI (White Card) ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Pilihan kategori",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 40, 221, 106), // Teal
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row Kategori (Space Between)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: categories.map((cat) {
                          bool isSelected = _selectedCategory == cat['id'];
                          return GestureDetector(
                            onTap: () {
                          // --- LOGIKA NAVIGASI SEMUA KATEGORI ---
                          if (cat['id'] == 1) {
                            Navigator.pushNamed(context, '/category/ayam');
                          } else if (cat['id'] == 2) {
                            Navigator.pushNamed(context, '/category/mie');
                          } else if (cat['id'] == 3) {
                            Navigator.pushNamed(context, '/category/pizza');
                          } else if (cat['id'] == 4) {
                            Navigator.pushNamed(context, '/category/sate');
                          } else if (cat['id'] == 5) {
                            // Tombol "Lainnya" mengarah ke Explore
                            Navigator.pushReplacementNamed(context, '/explore'); 
                          }
                        },
                            child: AnimatedScale(
                              scale: isSelected ? 1.1 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Column(
                                children: [
                                  Container(
                                    width: 55,
                                    height: 55,
                                    decoration: BoxDecoration(
                                      color: cat['color'], // Warna dari List
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: (cat['color'] as Color).withValues(alpha: 0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        )
                                      ],
                                    ),
                                    // UPDATE: MENGGUNAKAN TEXT EMOJI
                                    child: Center(
                                      child: Text(
                                        cat['icon'], 
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cat['name'],
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                
               // --- SECTION 3: BANNER EXPLORE (FINAL FIGMA VERSION) ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 220, // Tinggi tetap 220 agar aman
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // 1. BACKGROUND IMAGE
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          image: const DecorationImage(
                            // Pastikan file ini ada di assets
                            image: AssetImage('assets/images/banner_bg.png'), 
                            fit: BoxFit.cover, 
                          ),
                        ),
                      ),

                      // 2. GRADIENT OVERLAY (PENTING: Agar teks terbaca tapi gambar tetap kelihatan)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft, // Gelap dari Kiri
                            end: Alignment.centerRight,  // Terang ke Kanan
                            colors: [
                              Colors.black.withValues(alpha: 0.9), // Hitam pekat di belakang teks
                              Colors.black.withValues(alpha: 0.6), // Agak transparan di tengah
                              Colors.transparent, // Bening di kanan (biar gambar & apel kelihatan)
                            ],
                            stops: const [0.0, 0.5, 1.0], // Mengatur titik gradasi
                          ),
                        ),
                      ),

                      // 3. LOGO APEL ORENS (POJOK KANAN BAWAH)
                      Positioned(
                        bottom: -50, // Sedikit tenggelam ke bawah
                        right: -18,  // Sedikit geser ke kanan
                        child: Transform.rotate(
                          angle: 0, // Miringkan sedikit
                          child: Image.asset(
                            'assets/images/apel_oranye.png', // Aset apel yang sama
                            width: 150, // Ukuran Besar
                            
                            // MEWARNAI JADI ORANYE
                            // Jika PNG aslinya sudah oranye, hapus baris 'color' & 'colorBlendMode' ini
                          ),
                        ),
                      ),

                      // 4. KONTEN TEKS & TOMBOL
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                // Teks: Temukan berbagai (Putih & Italic)
                                Text(
                                  "Temukan berbagai", 
                                  style: TextStyle(
                                    color: Colors.white, 
                                    fontSize: 18, 
                                    fontStyle: FontStyle.italic, // Sesuai gambar
                                    fontWeight: FontWeight.w300
                                  )
                                ),
                                
                                // Teks: makanan (Hijau Terang & Tebal)
                                Text(
                                  "makanan", 
                                  style: TextStyle(
                                    color: Color(0xFF2EFF7A), // Hijau Neon terang sesuai gambar
                                    fontSize: 36, // Ukuran diperbesar
                                    fontWeight: FontWeight.w900, // Sangat tebal
                                    height: 1.0
                                  )
                                ),
                                
                                // Teks: enak (Hijau Terang & Tebal)
                                Text(
                                  "enak", 
                                  style: TextStyle(
                                    color: Color(0xFF2EFF7A), // Hijau Neon
                                    fontSize: 36, 
                                    fontWeight: FontWeight.w900, 
                                    height: 1.0
                                  )
                                ),
                                
                                // Teks: di kampusmu! (Putih & Italic)
                                Text(
                                  "di kampusmu!", 
                                  style: TextStyle(
                                    color: Colors.white, 
                                    fontSize: 14, 
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w300
                                  )
                                ),
                              ],
                            ),
                            
                            // Tombol Eksplorasi
                            ElevatedButton(
                              onPressed: () {Navigator.pushNamed(context, '/explore');},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7449), // Oranye
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text(
                                "Eksplorasi sekarang", 
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------------------------------------------------------
          // 4. BOTTOM NAVIGATION BAR (FLOATING)
          // ---------------------------------------------------------
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Home
                  IconButton(
                    onPressed: () => setState(() => _selectedIndex = 0),
                    icon: Icon(Icons.home_rounded, 
                      size: 30, 
                      color: _selectedIndex == 0 ? const Color(0xFFFF7449) : Colors.grey[400]),
                  ),
                  // Menu / Grid
                  IconButton(
                    onPressed: () {
                    setState(() => _selectedIndex = 1);
                   // Pindah ke Explore
                  Navigator.pushReplacementNamed(context, '/explore'); 
                 },
                    icon: Icon(Icons.grid_view_rounded, 
                      size: 30, 
                      color: _selectedIndex == 1 ? const Color(0xFFFF7449) : Colors.grey[400]),
                  ),
                  // User
                  IconButton( 
                    onPressed: (){
    setState(() => _selectedIndex = 2);
    Navigator.pushNamed(context, '/profile'); // <--- Arahkan ke sini
  },
                    icon: Icon(Icons.person_rounded, 
                      size: 30, 
                      color: _selectedIndex == 2 ? const Color(0xFFFF7449) : Colors.grey[400]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER: ITEM LANGGANAN ---
  Widget _buildSubscriptionCard(Map<String, dynamic> data) {
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDD5), // bg-orange-100
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Gambar Makanan
         Container(
          width: 70,
          height: 70,
          // Tambahkan padding agar gambar tidak terlalu mepet pinggir (opsional)
          padding: const EdgeInsets.all(10), 
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5),
            ],
          ),
          // Ganti Text emoji dengan Image.asset
          child: Image.asset(
            data['image'], // Mengambil path dari data subscriptions di atas
            fit: BoxFit.contain,
          ),
        ),
          
          const SizedBox(width: 12),
          
          // Info Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFFF7449)),
                ),
                Text(
                  data['subtitle'],
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                // Stars
                Row(
                  children: List.generate(5, (index) => 
                    Icon(
                      Icons.star, 
                      size: 14, 
                      color: index < data['rating'] ? const Color(0xFF14B8A6) : Colors.grey[300], // Teal star
                    )
                  ),
                ),
              ],
            ),
          ),
          
          // Arrow Icon
          const Icon(Icons.chevron_right, color: Color(0xFFFF7449)),
        ],
      ),
    );
  }
}