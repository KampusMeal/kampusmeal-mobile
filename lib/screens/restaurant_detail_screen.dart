import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/stall_service.dart';
import '../models/stall_detail.dart';
import '../utils/token_manager.dart';

class RestaurantDetailScreen extends StatefulWidget {
  const RestaurantDetailScreen({super.key});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  // API Service
  final StallService _stallService = StallService();
  
  // Data dari Backend
  StallDetail? _stallDetail;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get stallId from route arguments
    final stallId = ModalRoute.of(context)?.settings.arguments as String?;
    if (stallId != null && _stallDetail == null && !_isLoading) {
      _loadStallDetail(stallId);
      // Load cart data
      context.read<CartProvider>().loadCart();
    }
  }

  Future<void> _loadStallDetail(String stallId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Validate token first
      final isAuthenticated = await TokenManager.isAuthenticated();
      
      if (!isAuthenticated) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Sesi Berakhir'),
              content: const Text('Sesi Anda telah berakhir. Silakan login kembali.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    final authProvider = context.read<AuthProvider>();
                    authProvider.logout(context);
                  },
                  child: const Text('Login Kembali'),
                ),
              ],
            ),
          );
        }
        return;
      }

      final stallDetail = await _stallService.getStallById(stallId);
      
      setState(() {
        _stallDetail = stallDetail;
        _isLoading = false;
      });
    } on TokenExpiredException catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Sesi Berakhir'),
            content: Text(e.toString()),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  final authProvider = context.read<AuthProvider>();
                  authProvider.logout(context);
                },
                child: const Text('Login Kembali'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _addToCart(String menuItemId) async {
    try {
      await context.read<CartProvider>().addItem(menuItemId: menuItemId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item berhasil ditambahkan ke cart'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Kembali'),
                        ),
                      ],
                    ),
                  ),
                )
              : _stallDetail == null
                  ? const Center(child: Text('Data tidak ditemukan'))
                  : Column(
        children: [
          // -------------------------------------------------------
          // 1. KONTEN UTAMA (SCROLLABLE)
          // -------------------------------------------------------
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 20),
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
                            _stallDetail!.name,
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _stallDetail!.description,
                            style: const TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          // Rating Stars
                          Row(
                            children: [
                              ...List.generate(5, (index) => Icon(
                                Icons.star, 
                                size: 18, 
                                color: index < _stallDetail!.rating.floor() 
                                    ? const Color(0xFFFACC15) 
                                    : Colors.grey[300],
                              )),
                              const SizedBox(width: 8),
                              Text(
                                '${_stallDetail!.rating.toStringAsFixed(1)} (${_stallDetail!.totalReviews})',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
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

                const SizedBox(height: 20), // Spacing setelah header

                // --- B. CONTENT CONTAINER (GRID MENU) ---
                Padding(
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
                    child: _stallDetail!.menuItems.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(40),
                              child: Center(
                                child: Text(
                                  'Belum ada menu tersedia',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.75,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: _stallDetail!.menuItems.length,
                              itemBuilder: (context, index) {
                                final item = _stallDetail!.menuItems[index];
                                return _buildMenuItemCard(item);
                              },
                            ),
                    ),
                  ),

                  const SizedBox(height: 20), // Spacing di akhir
                ],
              ),
            ),

            // --- C. FLOATING CART BUTTON (Fixed Position) ---
            Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                final totalItems = cartProvider.totalItems;
                if (totalItems == 0) return const SizedBox.shrink();
                
                return Positioned(
                  right: 24,
                  bottom: 20,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/checkout');
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7449),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF7449).withValues(alpha: 0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.shopping_cart, color: Colors.white, size: 28),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  "$totalItems",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),

          // -------------------------------------------------------
          // 2. BOTTOM NAVIGATION BAR (FIXED)
          // -------------------------------------------------------
          Container(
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
                  onPressed: () => Navigator.pushReplacementNamed(context, '/explore'),
                  icon: const Icon(Icons.grid_view_rounded, size: 30, color: Color(0xFFFF7449)),
                ),
                IconButton(
                  onPressed: () => Navigator.pushNamed(context, '/profile'),
                  icon: const Icon(Icons.person_rounded, size: 30, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPER: MENU ITEM CARD ---
  Widget _buildMenuItemCard(MenuItem item) {
    return Opacity(
      opacity: item.isAvailable ? 1.0 : 0.5,
      child: Container(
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
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(
                      item.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.fastfood, size: 40, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                  if (!item.isAvailable)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: const Center(
                          child: Text(
                            'Tidak Tersedia',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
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
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          item.formattedPrice,
                          style: const TextStyle(color: Color(0xFFFF7449), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    // Tombol Plus (+)
                    if (item.isAvailable)
                      Positioned(
                        bottom: 0, right: 0,
                        child: GestureDetector(
                          onTap: () => _addToCart(item.id),
                          child: Container(
                            width: 36, height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF14B8A6),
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
      ),
    );
  }
}