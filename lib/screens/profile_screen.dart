import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/user_service.dart';
import '../utils/token_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();

  late TextEditingController _nameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _nameController = TextEditingController(text: authProvider.username ?? "User");
    _emailController = TextEditingController(text: authProvider.email ?? "user@kampusmeal.com");
    
    // Load fresh profile from API
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _userService.getProfile();
      
      // Update local storage with fresh data
      await TokenStorage.saveUserData(profile.toJson());
      
      // Update AuthProvider
      if (mounted) {
        final authProvider = context.read<AuthProvider>();
        await authProvider.checkAuthStatus();
        
        // Update controllers with fresh data
        setState(() {
          _nameController.text = profile.username;
          _emailController.text = profile.email;
        });
      }
    } catch (e) {
      // Silently fail - use cached data from local storage
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Menggunakan data cache: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _navigateToEditProfile() async {
    final result = await Navigator.pushNamed(context, '/profile/edit');
    // If edit was successful, reload profile
    if (result == true && mounted) {
      _loadProfile();
    }
  }

  Future<void> _logout() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout(context);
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
                // HEADER
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 170,
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 50),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [Color(0xFFFF7449), Color(0xFFFF7449), Color(0xFFFF7449)],
                        ),
                        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                      ),
                      child: const Center(
                        child: Text(
                          "Profil anda",
                          style: TextStyle(
                            fontSize: 32, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.white
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -20, right: -40,
                      child: Transform.rotate(
                        angle: -0.2,
                        child: Image.asset('assets/images/apple_bg1.png', width: 250, color: Colors.white.withValues(alpha: 0.15), colorBlendMode: BlendMode.srcIn),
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

                // KONTEN CARD
                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildViewMode(),
                  ),
                ),
              ],
            ),
          ),

          // 2. BOTTOM NAV (V3: MANUAL RAPAT)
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
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                    icon: const Icon(Icons.home_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/explore'),
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () {}, 
                    icon: const Icon(Icons.person_rounded, size: 30, color: Color(0xFFFF7449)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER: WIDGET FOTO PROFIL ---
  Widget _buildProfileImage({double size = 70}) {
    final authProvider = context.watch<AuthProvider>();
    // Try both photoURL and profileImageUrl
    final photoURL = authProvider.userData?['photoURL'] as String?;
    final profileImageUrl = authProvider.userData?['profileImageUrl'] as String?;
    final imageUrl = profileImageUrl ?? photoURL;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[200],
      ),
      child: ClipOval(
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      strokeWidth: 2,
                      color: const Color(0xFFFF7449),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset('assets/images/foto_profil.png', fit: BoxFit.cover);
                },
              )
            : Image.asset('assets/images/foto_profil.png', fit: BoxFit.cover),
      ),
    );
  }

  // --- VIEW MODE ---
  Widget _buildViewMode() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildProfileImage(),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameController.text,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _emailController.text,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _navigateToEditProfile,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, size: 20, color: Colors.black54),
                    ),
                  ),
                ],
              ),
              // Display address if available
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  final namaAlamat = authProvider.userData?['namaAlamat'] as String?;
                  final detilAlamat = authProvider.userData?['detilAlamat'] as String?;

                  if (namaAlamat != null && detilAlamat != null) {
                    return Column(
                      children: [
                        const Divider(height: 24, thickness: 1),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: Color(0xFFFF7449),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    namaAlamat,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    detilAlamat,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(padding: EdgeInsets.only(left: 24, top: 20, bottom: 10), child: Text("Informasi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF14B8A6)))),
              _buildMenuItem(
                Icons.history,
                "Riwayat pesanan",
                onTap: () => Navigator.pushNamed(context, '/profile/riwayat'),
              ),
              const Divider(height: 2, color: Colors.grey, indent: 20, endIndent: 20),
              _buildMenuItem(
                Icons.map_outlined,
                "Alamat",
                onTap: () async {
                  final result = await Navigator.pushNamed(context, '/profile/edit-address');
                  if (result == true && mounted) {
                    _loadProfile();
                  }
                },
              ),
const Divider(height: 1, color: Colors.grey, indent: 20, endIndent: 20),
              _buildMenuItem(
                Icons.info_outline, 
                "Tentang KampusMeal",
                // Tambahkan navigasi ini agar bisa dipencet
                onTap: () => Navigator.pushNamed(context, '/about'), 
              ),
              
              // Versi Aplikasi (Tetap Ada)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16), 
                child: Center(
                  child: Text(
                    "Aplikasi versi 1.0.0", 
                    style: TextStyle(fontSize: 12, color: Colors.grey)
                  )
                )
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4D4D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 5,
            ),
            child: const Text("Keluar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
        child: Icon(icon, color: Colors.black54, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}