import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  // View State: 'empty', 'form', 'list'
  String _view = 'empty'; 
  
  // Data Alamat
  List<Map<String, dynamic>> _addresses = [];

  // Controller Form
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  // --- LOGIKA UTAMA ---

  void _handleAddAddress() {
    setState(() {
      _view = 'form';
      _nameController.clear();
      _detailController.clear();
    });
  }

  void _handleSaveAddress() {
    if (_nameController.text.isNotEmpty && _detailController.text.isNotEmpty) {
      setState(() {
        // Hapus alamat lama jika ada (memastikan cuma 1)
        _addresses.clear(); 
        
        // Tambah alamat baru
        _addresses.add({
          'id': DateTime.now().millisecondsSinceEpoch,
          'name': _nameController.text,
          'detail': _detailController.text,
        });
        
        _view = 'list';
      });
    }
  }

  // LOGIKA HAPUS ALAMAT
  void _handleDeleteAddress() {
    // Tampilkan dialog konfirmasi dulu biar aman
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Alamat?"),
        content: const Text("Anda harus menambahkan alamat baru nanti untuk memesan."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog
              setState(() {
                _addresses.clear(); // Hapus data
                _view = 'empty';    // Kembali ke tampilan kosong
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Alamat berhasil dihapus")),
              );
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _handleCancel() {
    setState(() {
      if (_addresses.isNotEmpty) {
        _view = 'list';
      } else {
        _view = 'empty';
      }
    });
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
                // --- HEADER SECTION ---
                Stack(
                  clipBehavior: Clip.none,
                  children: [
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
                          if (_view == 'form') 
                            GestureDetector(
                              onTap: _handleCancel,
                              child: Container(
                                margin: const EdgeInsets.only(right: 16),
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                child: const Icon(Icons.chevron_left, color: Color(0xFFFF7449)),
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Padding(
                                padding: EdgeInsets.only(right: 16),
                                child: Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
                              ),
                            ),
                          
                          const Text("Alamat anda", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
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

                // --- CONTENT CARD ---
                Transform.translate(
                  offset: const Offset(0, -50),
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
                        children: [
                          // --- STATE 1: EMPTY (BELUM ADA ALAMAT) ---
                          if (_view == 'empty')
                            GestureDetector(
                              onTap: _handleAddAddress,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 40),
                                decoration: BoxDecoration(
                                  color: Colors.grey[500],
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4))],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                      child: Icon(Icons.add, color: Colors.grey[500], size: 30),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text("Tambahkan alamat anda", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),

                          // --- STATE 2: FORM (INPUT ALAMAT) ---
                          if (_view == 'form') ...[
                            _buildInputLabel("Nama alamat"),
                            _buildTextField(_nameController, "Contoh: Rumah, Kantor, Kos"),
                            const SizedBox(height: 20),
                            _buildInputLabel("Detail alamat"),
                            _buildTextField(_detailController, "Jl. Nama Jalan, Kecamatan...", maxLines: 4),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _handleSaveAddress,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF14B8A6),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text("Simpan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],

                          // --- STATE 3: LIST (SUDAH ADA 1 ALAMAT) ---
                          if (_view == 'list') ...[
                            // Tampilkan Alamat (Hanya 1)
                            _buildAddressCard(_addresses.first),
                            
                            // KITA HAPUS TOMBOL "TAMBAH LAGI" DI SINI
                            // Agar user harus menghapus dulu kalau mau ganti
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. BOTTOM NAV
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

  // --- WIDGET HELPER ---
  
  Widget _buildInputLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(label, style: const TextStyle(color: Color(0xFFFF7449), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildAddressCard(Map<String, dynamic> addr) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: Color(0xFFFF7449), shape: BoxShape.circle),
            child: const Icon(Icons.location_on, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(addr['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(addr['detail'], style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ],
            ),
          ),
          // TOMBOL HAPUS (SAMPAH)
          IconButton(
            onPressed: _handleDeleteAddress,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: "Hapus Alamat",
          ),
        ],
      ),
    );
  }
}