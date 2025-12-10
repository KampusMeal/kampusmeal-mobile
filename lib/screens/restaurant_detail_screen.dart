import 'package:flutter/material.dart';

class RestaurantDetailScreen extends StatefulWidget {
  // Menerima argumen nama restoran (opsional, bisa dikembangkan)
  final String restaurantName;
  final String subtitle;

  const RestaurantDetailScreen({
    super.key, 
    this.restaurantName = "Yam.limau", 
    this.subtitle = "Aneka ayam"
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  int _cartItems = 0;

  // Data Menu Dummy
  final List<Map<String, dynamic>> menuItems = [
    {
      'id': 0,
      'name': 'Ayam Woku',
      'price': '60k',
      'image': 'assets/images/ayam1.png', // Pastikan nama file sesuai aset
    },
    {
      'id': 1,
      'name': 'Ayam Bakar Madu',
      'price': '55k',
      'image': 'assets/images/ayam2.png', // Ganti dengan gambar lain
    },
    {
      'id': 2,
      'name': 'Ayam Geprek',
      'price': '45k',
      'image': 'assets/images/ayam3.png',
    },
    {
      'id': 3,
      'name': 'Ayam majene',
      'price': '50k',
      'image': 'assets/images/ayam4.png',
    },
    {
      'id': 4,
      'name': 'Ayam Krispy',
      'price': '35k',
      'image': 'assets/images/ayam5.png',
    },
    {
      'id': 5,
      'name': 'Ayam Kece',
      'price': '30k',
      'image': 'assets/images/ayam1.png',
    },
  ];

  void _addToCart() {
    setState(() {
      _cartItems++;
    });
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
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                // --- A. HEADER SECTION ---
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Background Orange
                    Container(
                      height: 205,
                      width: double.infinity,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tombol Back (Opsional, agar bisa kembali)
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.restaurantName,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            widget.subtitle,
                            style: const TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic),
                          ),
                          const SizedBox(height: 8),
                          // Rating Stars
                          Row(
                            children: List.generate(5, (index) => const Icon(Icons.star, size: 18, color: Color(0xFFFACC15))), // Yellow-400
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
                  ),
                    
                    // Dekorasi Apel (Kanan Atas)
                    Positioned(
                      top: -20,
                      right: -20,
                      child: Transform.rotate(
                        angle: -0.2,
                        child: Image.asset(
                          'assets/images/apple_bg.png', // Pastikan aset ada
                          width: 150,
                          color: Colors.white.withValues(alpha: 0.2),
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),

                // --- B. CONTENT CONTAINER (GRID MENU) ---
                Transform.translate(
                  offset: const Offset(0, -30), // Naikkan sedikit ke atas header
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5)),
                        ],
                      ),
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true, // Agar bisa di dalam SingleChildScrollView
                        physics: const NeverScrollableScrollPhysics(), // Scroll ikut parent
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, // 2 Kolom
                          childAspectRatio: 0.75, // Rasio Lebar:Tinggi Kartu
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: menuItems.length,
                        itemBuilder: (context, index) {
                          final item = menuItems[index];
                          return _buildMenuItemCard(item);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // -------------------------------------------------------
          // 2. FLOATING CART BUTTON (Pojok Kanan Bawah)
          // -------------------------------------------------------
          if (_cartItems > 0)
            Positioned(
              bottom: 100, // Di atas Nav Bar
              right: 24,
              child: GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, '/checkout');
                  print("Buka Keranjang");
                },
                child: Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7449), // Orange
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFFF7449).withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.shopping_cart, color: Colors.white, size: 28),
                      // Badge Counter
                      Positioned(
                        top: 0, right: 0,
                        child: Container(
                          width: 20, height: 20,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              "$_cartItems", 
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // -------------------------------------------------------
          // 3. BOTTOM NAVIGATION BAR (FIXED RAPAT)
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
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () {}, 
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Color(0xFFFF7449)),
                  ),
                  IconButton(
                    onPressed: () {},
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

  // --- WIDGET HELPER: MENU ITEM CARD ---
  Widget _buildMenuItemCard(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Menu
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                // Background Image Container
               ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.asset(
                      item['image'],
                      // Hapus width/height 500/530 agar gambar mengikuti ukuran parent containernya
                      width: double.infinity, 
                      // Gunakan double.infinity jika parentnya sudah memiliki tinggi pasti, 
                      // atau sesuaikan dengan kebutuhan layout grid Anda. 
                      // Jika di dalam Expanded di kode sebelumnya, ini akan bekerja.
                      height: double.infinity, 
                      
                      // KUNCI UTAMA: Ubah ke BoxFit.cover agar gambar memenuhi area
                      fit: BoxFit.cover, 
                    ),
                  ),
                
                
              ],
            ),
          ),
          
          // Info & Tombol Add
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text(item['price'], style: const TextStyle(color: Color(0xFFFF7449), fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  // Tombol Plus (+)
                  Positioned(
                    bottom: 0, right: 0,
                    child: GestureDetector(
                      onTap: _addToCart,
                      child: Container(
                        width: 36, height: 36,
                        decoration: const BoxDecoration(
                          color: Color(0xFF14B8A6), // Teal
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}