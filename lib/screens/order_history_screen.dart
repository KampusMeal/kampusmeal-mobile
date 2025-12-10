import 'package:flutter/material.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  // State Filter
  String _selectedFilter = 'semua'; // 'semua', 'diproses', 'dikirim', 'selesai'

  // Data Pesanan Dummy (Ganti image dengan asset PNG Anda)
  final List<Map<String, dynamic>> orders = [
    {
      'id': 1,
      'date': 'Senin, 1 Desember 2025',
      'restaurant': 'Skripy Chicken',
      'item': 'Ayam crispy bbq xl\nIce teh manis xl',
      'price': 'Rp30.000',
      'status': 'selesai',
      'image': 'assets/images/ayam1.png', // Ganti path
      'colors': [Colors.yellow[200]!, Colors.yellow[300]!],
    },
    {
      'id': 2,
      'date': 'Kamis, 11 Desember 2025',
      'restaurant': 'Yam.limau',
      'item': 'Ayam woku xl',
      'price': 'Rp70.000',
      'status': 'diproses',
      'image': 'assets/images/ayam2.png',
      'colors': [Colors.orange[200]!, Colors.orange[300]!],
    },
    {
      'id': 3,
      'date': 'Kamis, 11 Desember 2025',
      'restaurant': 'Mie Gacoan',
      'item': 'Mie Iblis Level 8',
      'price': 'Rp70.000',
      'status': 'dikirim',
      'image': 'assets/images/mie_bowl.png',
      'colors': [const Color(0xFF2DD4BF), const Color(0xFF14B8A6)],
    },
    // ... tambahkan data lain
  ];

  @override
  Widget build(BuildContext context) {
    // Filter Data Logic
    final filteredOrders = _selectedFilter == 'semua'
        ? orders
        : orders.where((order) => order['status'] == _selectedFilter).toList();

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --- TOMBOL KEMBALI ---
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
                          ),
                          const SizedBox(height: 16),
                          // ----------------------
                          const Text("Pesanan kamu", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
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
                  ),
                  ],
                ),

                // --- B. CONTENT CARD (FILTER + LIST) ---
                Transform.translate(
                  offset: const Offset(0, -50),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
                      ),
                      child: Column(
                        children: [
                          // 1. Filter Tabs (Horizontal Scroll)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _buildFilterTab('Semua', 'semua'),
                                const SizedBox(width: 8),
                                _buildFilterTab('Diproses', 'diproses'),
                                const SizedBox(width: 8),
                                _buildFilterTab('Dikirim', 'dikirim'),
                                const SizedBox(width: 8),
                                _buildFilterTab('Selesai', 'selesai'),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),

                          // 2. Order List
                          filteredOrders.isNotEmpty
                              ? Column(
                                  children: filteredOrders.map((order) => _buildOrderCard(order)).toList(),
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 40),
                                  child: Column(
                                    children: [
                                      Icon(Icons.inbox, size: 60, color: Colors.grey[300]),
                                      const SizedBox(height: 16),
                                      Text("Tidak ada pesanan", style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                                      Text('dengan status "$_selectedFilter"', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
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
          // 2. BOTTOM NAV (RAPAT)
          // -------------------------------------------------------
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
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/home'), icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey)),
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/explore'), icon: const Icon(Icons.grid_view_rounded, size: 30, color: Colors.grey)),
                  // Tombol Profile Aktif (Karena riwayat biasanya diakses dari profil)
                  IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/profile'), icon: const Icon(Icons.person_rounded, size: 30, color: Color(0xFFFF7449))), 
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER ---
  
  Widget _buildFilterTab(String label, String value) {
    bool isActive = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF14B8A6) : Colors.white, // Teal
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isActive ? Colors.transparent : const Color(0xFF14B8A6)),
        ),
        child: Text(
          label,
          style: TextStyle(color: isActive ? Colors.white : const Color(0xFF14B8A6), fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          // Info Order
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order['date'], style: TextStyle(fontSize: 10, color: Colors.orange[400])),
                const SizedBox(height: 4),
                Text(order['restaurant'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(order['item'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Text(order['price'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildStatusBadge(order['status']),
              ],
            ),
          ),
          
          // Gambar Makanan
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: order['colors'], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            // Gunakan ClipRRect untuk gambar PNG Full
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                order['image'], 
                fit: BoxFit.cover, // Gambar Full
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    IconData icon;
    String text;

    switch (status) {
      case 'selesai':
        bgColor = const Color(0xFF14B8A6); // Teal
        textColor = const Color(0xFF14B8A6);
        icon = Icons.check_circle;
        text = "Pesanan Selesai";
        break;
      case 'diproses':
        bgColor = Colors.orange;
        textColor = Colors.orange;
        icon = Icons.access_time_filled;
        text = "Diproses";
        break;
      case 'dikirim':
        bgColor = Colors.yellow[700]!;
        textColor = Colors.yellow[800]!;
        icon = Icons.local_shipping;
        text = "Dikirim";
        break;
      default:
        bgColor = Colors.grey;
        textColor = Colors.grey;
        icon = Icons.help;
        text = status;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, size: 12, color: Colors.white),
        ),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}