import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // State Data
  int _quantity = 1;
  String _deliveryMethod = 'pickup'; // 'pickup' or 'delivery'
  
  // Data Harga
  final int _itemPrice = 60000;
  final int _operationalFee = 5000;
  final int _deliveryFee = 10000; // Biaya ongkir tambahan

  // Format Currency (Rp)
  String formatPrice(int price) {
    return NumberFormat.currency(
      locale: 'id_ID', 
      symbol: 'Rp. ', 
      decimalDigits: 0
    ).format(price);
  }

  @override
  Widget build(BuildContext context) {
    // Hitung Total Dinamis
    int totalPrice = (_itemPrice * _quantity) + _operationalFee;
    
    // Tambah ongkir jika delivery
    if (_deliveryMethod == 'delivery') {
      totalPrice += _deliveryFee;
    }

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("Cek pesananmu!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text("pastikan sampe perut", style: TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic)),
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

                // --- B. WHITE CARD CONTENT ---
                Transform.translate(
                  offset: const Offset(0, -60), // Naikkan ke atas header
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
                          // Tombol Back
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 48, height: 48,
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: const BoxDecoration(color: Color(0xFFFF7449), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)]),
                              child: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                            ),
                          ),

                          // --- ORDER ITEM ---
                          Row(
                            children: [
                              // Gambar Makanan
                              Container(
                                width: 80,
                                height: 80,
                                // Hapus BoxDecoration warna orange di sini karena sudah tidak dibutuhkan
                                // dan ClipRRect yang akan menangani radiusnya.
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20), // Radius dipindahkan ke sini
                                  child: Stack(
                                    fit: StackFit.expand, // Memastikan anak-anak stack mengisi area penuh
                                    children: [
                                      // Gambar dibuat full
                                      Image.asset(
                                        'assets/images/ayam1.png',
                                        fit: BoxFit.cover, // KUNCI: agar gambar memenuhi area tanpa sisa
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                      
                                      // Badge Promo (jika ada, taruh di sini menggunakan Positioned)
                                      // Contoh:
                                      // Positioned(
                                      //   top: 0, left: 0,
                                      //   child: Container(color: Colors.red, child: Text("Promo")),
                                      // ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              
                              // Info Makanan
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Ayam Woku", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                    const Text("60k", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFFF7449))),
                                  ],
                                ),
                              ),

                              // Quantity Control
                              Column(
                                children: [
                                  // Badge Jumlah
                                  Container(
                                    width: 36, height: 36,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: const BoxDecoration(color: Color(0xFFFF7449), shape: BoxShape.circle),
                                    child: Center(child: Text("$_quantity", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                  ),
                                  // Tombol +/-
                                  Container(
                                    decoration: BoxDecoration(color: const Color(0xFF14B8A6), borderRadius: BorderRadius.circular(20)),
                                    child: Column(
                                      children: [
                                        InkWell(
                                          onTap: () => setState(() => _quantity++),
                                          child: const Padding(padding: EdgeInsets.all(6.0), child: Icon(Icons.add, color: Colors.white, size: 16)),
                                        ),
                                        Container(height: 1, width: 20, color: Colors.white30),
                                        InkWell(
                                          onTap: () { if (_quantity > 1) setState(() => _quantity--); },
                                          child: const Padding(padding: EdgeInsets.all(6.0), child: Icon(Icons.remove, color: Colors.white, size: 16)),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              )
                            ],
                          ),

                          const SizedBox(height: 30),

                          // --- PRICE BREAKDOWN ---
                          const Text("Harga", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          
                          _buildPriceRow("Ayam woku", _itemPrice * _quantity),
                          const SizedBox(height: 8),
                          _buildPriceRow("Biaya operasional", _operationalFee),
                          
                          // Tampilkan Ongkir HANYA jika Delivery
                          if (_deliveryMethod == 'delivery') ...[
                            const SizedBox(height: 8),
                            _buildPriceRow("Ongkos Pengantaran", _deliveryFee),
                          ],

                          const Divider(height: 24, thickness: 1.5, color: Colors.grey),
                          
                          // TOTAL
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("TOTAL", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF7449))),
                              Text(formatPrice(totalPrice), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFF7449))),
                            ],
                          ),

                          const SizedBox(height: 30),

                          // --- DELIVERY TOGGLE ---
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                // Tombol Pickup
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _deliveryMethod = 'pickup'),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: _deliveryMethod == 'pickup' ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: _deliveryMethod == 'pickup' 
                                          ? Border.all(color: const Color(0xFF14B8A6), width: 2) 
                                          : null,
                                        boxShadow: _deliveryMethod == 'pickup' 
                                          ? [const BoxShadow(color: Colors.black12, blurRadius: 4)] 
                                          : [],
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Pick-up",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _deliveryMethod == 'pickup' ? const Color(0xFF14B8A6) : Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(width: 8),

                                // Tombol Delivery
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _deliveryMethod = 'delivery'),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: _deliveryMethod == 'delivery' ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                        border: _deliveryMethod == 'delivery' 
                                          ? Border.all(color: const Color(0xFF14B8A6), width: 2) 
                                          : null,
                                        boxShadow: _deliveryMethod == 'delivery' 
                                          ? [const BoxShadow(color: Colors.black12, blurRadius: 4)] 
                                          : [],
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Pengantaran",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: _deliveryMethod == 'delivery' ? const Color(0xFF14B8A6) : Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // --- CHECKOUT BUTTON ---
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                // Aksi Bayar 
                                Navigator.pushNamed(context, '/payment');
                                print("Bayar Total: $totalPrice");
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF7449),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 5,
                              ),
                              child: const Text("Menuju pembayaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

  // Helper Widget: Baris Harga
  Widget _buildPriceRow(String label, int price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(formatPrice(price), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}