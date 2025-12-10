import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CategoryAyamScreen extends StatefulWidget {
  const CategoryAyamScreen({super.key});

  @override
  State<CategoryAyamScreen> createState() => _CategoryAyamScreenState();
}

class _CategoryAyamScreenState extends State<CategoryAyamScreen> {
  // State
  int _selectedCategory = 1; // Default ID 1 (Ayam)
  String _selectedFilter = 'sedang-hits';
  final TextEditingController _searchController = TextEditingController();

  // Data Kategori
  final List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Ayam', 'icon': '🍗', 'color': Colors.orange},
    {'id': 2, 'name': 'Mie', 'icon': '🍜', 'color': Colors.yellow[700]},
    {'id': 3, 'name': 'Pizza', 'icon': '🍕', 'color': Colors.red},
    {'id': 4, 'name': 'Sate', 'icon': '🍢', 'color': Colors.brown},
    {'id': 5, 'name': 'Lainnya', 'icon': '⋯', 'color': Colors.grey},
  ];

  // Data Restoran (KHUSUS AYAM - Sesuai Referensi Terbaru)
  final List<Map<String, dynamic>> restaurants = [
    {
      'id': 1,
      'name': 'Yam.limau',
      'subtitle': 'Aneka ayam',
      'rating': 5,
      'tags': ['Ayam', 'Nasi'],
      'image': 'assets/images/ayam1.png',
       // Orange Muda
      'featured': false,
    },
    {
      'id': 2,
      'name': 'Lazzuna Chicken',
      'subtitle': 'Aneka ayam',
      'rating': 5,
      'tags': ['Ayam', 'Nasi', 'Mie'],
      'image': 'assets/images/ayam2.png',
       // Yellow
      'featured': true,
    },
    {
      'id': 3,
      'name': 'Royal Crispy',
      'subtitle': 'Aneka ayam',
      'rating': 5,
      'tags': ['Ayam', 'Nasi'],
      'image': 'assets/images/ayam3.png',
     // Blue
      'featured': false,
    },
    {
      'id': 4,
      'name': 'Skripy Chicken',
      'subtitle': 'Aneka ayam',
      'rating': 5,
      'tags': ['Ayam', 'Nasi'],
      'image': 'assets/images/ayam4.png',
      
      'featured': false,
    },
    // ID 5, 6, 7 (Yam.limau duplikat sesuai referensi)
    {
      'id': 5,
      'name': 'Yam.limau',
      'subtitle': 'Aneka nasi',
      'rating': 5,
      'tags': ['Ayam', 'Nasi'],
      'image': 'assets/images/ayam5.png',
      
      'featured': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final username = context.select<AuthProvider, String>((p) => p.usernameController.text);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          // -------------------------------------------------------
          // 1. KONTEN UTAMA (SCROLLABLE)
          // -------------------------------------------------------
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100), // Padding bawah agar tidak tertutup nav bar
            child: Column(
              children: [
                // --- A. HEADER SECTION (ORANGE + SEARCH) ---
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Background Orange
                    Container(
                      height: 150, // Tinggi pas untuk header + search melayang
                      padding: const EdgeInsets.only(top: 50, left: 24, right: 24),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFF7449), Color(0xFFFF7449), Color(0xFFFF7449)],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(40),
                          bottomRight: Radius.circular(40),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Halo, $username!",
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const Text(
                                "Yuk pilih makananmu!",
                                style: TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                          // Bell Notification
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                            child: const Icon(Icons.notifications_none_rounded, color: Color(0xFFFF7449)),
                          )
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
          ),

                    // Search Bar Floating (Posisi di perbatasan orange & putih)
                    Positioned(
                      bottom: -25, left: 24, right: 24,
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))]),
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: "Cari makanan...",
                            hintStyle: TextStyle(color: Colors.grey),
                            prefixIcon: Icon(Icons.search, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40), // Spasi untuk kompensasi search bar melayang

                // --- B. KATEGORI (Dari Referensi) ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: categories.map((cat) {
                      bool isSelected = _selectedCategory == cat['id'];
                      return GestureDetector(
                        onTap: () {
                           if (cat['id'] == 1) {
                             Navigator.pushReplacementNamed(context, '/category/ayam');
                           } else if (cat['id'] == 2) {
                             Navigator.pushReplacementNamed(context, '/category/mie');
                           } else if (cat['id'] == 3) {
                             Navigator.pushReplacementNamed(context, '/category/pizza');
                           } else if (cat['id'] == 4) {
                             Navigator.pushReplacementNamed(context, '/category/sate');
                           } else if (cat['id'] == 5) {
                             // --- LOGIKA BARU: TOMBOL LAINNYA KE EXPLORE ---
                             Navigator.pushReplacementNamed(context, '/explore');
                           } 
                             else {
                             // Untuk 'Lainnya' atau kategori yang belum ada screen-nya
                             setState(() => _selectedCategory = cat['id']);
                           }
                        },
                        child: Column(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: isSelected ? 55 : 50,
                              height: isSelected ? 55 : 50,
                              decoration: BoxDecoration(
                                color: cat['color'],
                                shape: BoxShape.circle,
                                border: isSelected ? Border.all(color: Colors.orange[100]!, width: 4) : null,
                                boxShadow: [BoxShadow(color: (cat['color'] as Color).withValues(alpha: 0.4), blurRadius: 8)],
                              ),
                              child: Center(child: Text(cat['icon'], style: const TextStyle(fontSize: 24))),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cat['name'],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? const Color(0xFFFF7449) : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 24),

                // --- C. FILTER BUTTONS (Dengan Chip 'Ayam') ---
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _buildFilterChip("Sedang hits!", 'sedang-hits'),
                      const SizedBox(width: 12),
                      _buildFilterChip("Yang manis-manis", 'yang-manis'),
                      const SizedBox(width: 12),
                      
                      // CHIP SPESIFIK: AYAM (AKTIF)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF14B8A6), // Teal active (Sesuai Referensi)
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 5)],
                        ),
                        child: const Text(
                          "Ayam",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // --- D. LIST RESTORAN (DATA BARU) ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: restaurants.map((resto) => _buildRestaurantCard(resto)).toList(),
                  ),
                ),
              ],
            ),
          ),

          // -------------------------------------------------------
          // 2. BOTTOM NAVIGATION BAR (FIXED: RAPAT KE BAWAH)
          // -------------------------------------------------------
          Positioned(
            bottom: 0, 
            left: 0, 
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10), // Padding vertikal simetris agar nempel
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
                  // Tombol Home
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey),
                  ),
                  
                  // Tombol Explore (Aktif - Orange)
                  IconButton(
                    onPressed: () {}, 
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Color(0xFFFF7449)),
                  ),
                  
                  // Tombol Profile
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/profile'),
                    icon: const Icon(Icons.person_rounded, size: 30, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---
  Widget _buildFilterChip(String label, String value) {
    bool isActive = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF14B8A6) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isActive ? Colors.transparent : const Color(0xFF14B8A6)),
          boxShadow: isActive ? [const BoxShadow(color: Colors.black12, blurRadius: 5)] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF14B8A6),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantCard(Map<String, dynamic> data) {
    // 1. Bungkus Container dengan GestureDetector agar bisa diklik
    return GestureDetector(
      onTap: () {
        // Navigasi ke halaman detail menu
        Navigator.pushNamed(context, '/restaurant/detail');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), 
              blurRadius: 10, 
              offset: const Offset(0, 4)
            )
          ],
        ),
        child: Row(
          children: [
            // Info Restoran (Kiri)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(data['subtitle'], style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 8),
                  // Stars
                  Row(
                    children: List.generate(5, (i) => Icon(Icons.star, size: 16, color: i < data['rating'] ? Colors.orange : Colors.grey[300])),
                  ),
                  const SizedBox(height: 8),
                  // Tags
                  Wrap(
                    spacing: 8,
                    children: (data['tags'] as List).map<Widget>((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF14B8A6), borderRadius: BorderRadius.circular(12)),
                        child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            
            // Gambar Restoran (Kanan)
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Gambar PNG dengan ClipRRect
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    data['image'], // Pastikan data di atas sudah path ke assets/images/...
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                
                // Badge Featured (Stiker Kuning)
                if (data['featured'] == true)
                  Positioned(
                    top: -5, right: -5,
                    child: Transform.rotate(
                      angle: 0.2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.yellow[400],
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [const BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                        child: Column(
                          children: const [
                            Text("101", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                            Text("SPY", style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.red)),
                          ],
                        ),
                      ),
                    ),
                  )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
