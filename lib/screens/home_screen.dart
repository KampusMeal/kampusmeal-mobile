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
    },
    {
      'title': 'Yam. limau',
      'subtitle': 'Nasi Ayam Bakar',
      'rating': 4,
    },
    {
      'title': 'Geprek Bensu',
      'subtitle': 'Paket Level 10',
      'rating': 5,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Ambil Nama User
    final username = context.select<AuthProvider, String>((p) => p.usernameController.text);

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
                          color: Color(0xFF14B8A6), // Teal color (Tailwind teal-500)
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
                          color: Color(0xFF14B8A6), // Teal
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
                              setState(() {
                                _selectedCategory = cat['id'];
                              });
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

                // --- SECTION 3: BANNER EXPLORE ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2937), // Dark Gray (Tailwind gray-800)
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
                      // Background Image Overlay (Gradient)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.grey[900]!,
                              Colors.grey[800]!,
                            ],
                          ),
                        ),
                      ),

                      // Dekorasi Pojok Kanan Bawah (Orange Shape)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF7449),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(100),
                              bottomRight: Radius.circular(24),
                            ),
                          ),
                        ),
                      ),

                      // Konten Teks Banner
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text("Temukan berbagai", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                Text("makanan", style: TextStyle(color: Color(0xFF2DD4BF), fontSize: 32, fontWeight: FontWeight.bold, height: 1.0)), // Teal-400
                                Text("enak", style: TextStyle(color: Color(0xFF2DD4BF), fontSize: 32, fontWeight: FontWeight.bold, height: 1.0)),
                                Text("di kampusmu!", style: TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic)),
                              ],
                            ),
                            
                            // Tombol Eksplorasi
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7449),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text("Eksplorasi sekarang", style: TextStyle(fontSize: 12)),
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
                    onPressed: () => setState(() => _selectedIndex = 1),
                    icon: Icon(Icons.grid_view_rounded, 
                      size: 30, 
                      color: _selectedIndex == 1 ? const Color(0xFFFF7449) : Colors.grey[400]),
                  ),
                  // User
                  IconButton(
                    onPressed: () => setState(() => _selectedIndex = 2),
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
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5),
              ],
            ),
            child: const Center(
              child: Text("🍜", style: TextStyle(fontSize: 30)), // Placeholder Emoji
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