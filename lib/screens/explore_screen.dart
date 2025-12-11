import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/stall_service.dart';
import '../models/stall.dart';
import '../utils/token_manager.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _selectedIndex = 1;
  int _selectedCategory = 5; // Default: Lainnya (show all)
  String _selectedFilter = 'sedang-hits';
  final TextEditingController _searchController = TextEditingController();
  
  // API Service
  final StallService _stallService = StallService();
  
  // Data dari Backend
  List<Stall> _stalls = [];
  Meta? _meta;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;

  // Data Kategori (Sama seperti Home)
  final List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Ayam', 'icon': '🍗', 'color': Colors.orange, 'foodType': 'Ayam'},
    {'id': 2, 'name': 'Mie', 'icon': '🍜', 'color': Colors.yellow[700], 'foodType': 'Mie'},
    {'id': 3, 'name': 'Pizza', 'icon': '🍕', 'color': Colors.red, 'foodType': 'Pizza'},
    {'id': 4, 'name': 'Sate', 'icon': '🍢', 'color': Colors.brown, 'foodType': 'Sate'},
    {'id': 5, 'name': 'Lainnya', 'icon': '⋯', 'color': Colors.grey, 'foodType': null}, // null = get all
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Get category from navigation arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['categoryId'] != null) {
      _selectedCategory = args['categoryId'] as int;
    }
    
    _checkTokenAndLoadStalls();
  }

  /// Check token validity dulu sebelum load stalls
  Future<void> _checkTokenAndLoadStalls() async {
    // Validate token first
    final isAuthenticated = await TokenManager.isAuthenticated();
    
    if (!isAuthenticated) {
      // Token expired atau tidak valid - redirect ke login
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

    // Token valid - load stalls
    _loadStalls();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_searchController.text.isEmpty || _searchController.text.length >= 3) {
      _loadStalls();
    }
  }

  Future<void> _loadStalls() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get foodType dari kategori yang dipilih
      String? selectedFoodType;
      final selectedCat = categories.firstWhere(
        (cat) => cat['id'] == _selectedCategory,
        orElse: () => categories.last,
      );
      selectedFoodType = selectedCat['foodType'] as String?;

      final response = await _stallService.getStalls(
        page: _currentPage,
        limit: 20,
        sortBy: 'rating',
        sortOrder: 'desc',
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
        foodTypes: selectedFoodType, // Filter berdasarkan kategori
      );

      setState(() {
        _stalls = response.data;
        _meta = response.meta;
        _isLoading = false;
      });
    } on TokenExpiredException catch (e) {
      // Token expired - auto logout user
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        // Show dialog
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
                  // Force logout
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

  @override
  Widget build(BuildContext context) {
    // Ambil username dari AuthProvider
    final username = context.select<AuthProvider, String?>((p) => p.username) ?? 'User';

    return Scaffold(
      backgroundColor: Colors.grey[50], // Background Abu Muda
      body: Column(
        children: [
          // -------------------------------------------------------
          // 1. KONTEN UTAMA (SCROLLABLE)
          // -------------------------------------------------------
          Expanded(
            child: SingleChildScrollView(
              // Padding bawah besar agar tidak tertutup BottomNav
              padding: const EdgeInsets.only(bottom: 20), 
              child: Column(
              children: [
                // --- A. HEADER SECTION (ORANGE + SEARCH) ---
                Stack(
                  clipBehavior: Clip.none, // Agar Search Bar bisa "keluar" dari container
                  children: [
                    // Background Orange Melengkung
                    Container(
                      height: 150,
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

                    

                    // Search Bar Floating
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


                const SizedBox(height: 40), // Spasi karena ada Search Bar melayang

                // --- B. CATEGORIES ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: categories.map((cat) {
                      bool isSelected = _selectedCategory == cat['id'];
                      return GestureDetector(
                        onTap: () {
                          // Set kategori yang dipilih dan reload data
                          setState(() => _selectedCategory = cat['id']);
                          _loadStalls(); // Reload dengan filter baru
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

                // --- C. FILTER BUTTONS ---
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _buildFilterChip("Sedang hits!", 'sedang-hits'),
                      const SizedBox(width: 12),
                      _buildFilterChip("Yang manis-manis", 'yang-manis'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // --- D. RESTAURANT LIST ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _isLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(40),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : _errorMessage != null
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(40),
                                child: Column(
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
                                      onPressed: _loadStalls,
                                      child: const Text('Coba Lagi'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : _stalls.isEmpty
                              ? Container(
                                  width: double.infinity,
                                  height: 300,
                                  margin: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.store_outlined,
                                            size: 40,
                                            color: Colors.grey[400],
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Text(
                                          'Belum ada warung',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _searchController.text.isNotEmpty
                                              ? 'Coba kata kunci lain'
                                              : 'Belum ada warung di kategori ini',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[500],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: _stalls.map((stall) => _buildRestaurantCard(stall)).toList(),
                                ),
                ),
              ],
            ),
            ),
          ),

          // -------------------------------------------------------
          // 2. BOTTOM NAVIGATION BAR (FIXED)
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
                  // Home (Inactive)
                  IconButton(
                    onPressed: () {
                      // Navigasi Balik ke Home
                      Navigator.pushReplacementNamed(context, '/home');
                    },
                    icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey),
                  ),
                  // Explore (Active - Orange)
                  IconButton(
                    onPressed: () {setState(() => _selectedIndex = 1);
                      // Pindah ke Explore
                      Navigator.pushReplacementNamed(context, '/explore');}, // Sudah di sini
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Color(0xFFFF7449)),
                  ),
                  // Profile (Inactive)
                  IconButton(
                    onPressed: () {setState(() => _selectedIndex = 2);
                      Navigator.pushNamed(context, '/profile');},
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

  // Widget Helper: Filter Chip
  Widget _buildFilterChip(String label, String value) {
    bool isActive = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF14B8A6) : Colors.white, // Teal active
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



  // Widget Helper: Restaurant Card
  Widget _buildRestaurantCard(Stall stall) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context, 
          '/restaurant/detail',
          arguments: stall.id, // Pass stall ID
        );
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
                  Text(
                    stall.name, 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    stall.description, 
                    style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Stars & Rating
                  Row(
                    children: [
                      ...List.generate(5, (i) => Icon(
                        Icons.star, 
                        size: 16, 
                        color: i < stall.rating.floor() ? Colors.orange : Colors.grey[300],
                      )),
                      const SizedBox(width: 8),
                      Text(
                        '${stall.rating.toStringAsFixed(1)} (${stall.totalReviews})',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Tags (Food Types)
                  Wrap(
                    spacing: 8,
                    children: stall.foodTypes.take(3).map<Widget>((foodType) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF14B8A6), 
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          foodType, 
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    stall.stallImageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 100,
                        height: 100,
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.store, size: 40, color: Colors.grey),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
