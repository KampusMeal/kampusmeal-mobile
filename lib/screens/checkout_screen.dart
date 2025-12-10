import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/cart_provider.dart';
import '../models/cart.dart';

// Helper class untuk Selector - hanya track struktur items, bukan quantity
class _CartScreenData {
  final CartData? cartData;
  final List<String> itemIds;

  _CartScreenData({required this.cartData, required this.itemIds});
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _deliveryMethod = 'pickup';
  final int _operationalFee = 5000;
  final int _deliveryFee = 10000;

  @override
  void initState() {
    super.initState();
    // Load cart when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadCart();
    });
  }

  String formatPrice(num price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Selector<CartProvider, bool>(
        selector: (_, provider) => provider.isLoading,
        builder: (context, isLoading, child) {
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return child!;
        },
        child: Selector<CartProvider, String?>(
          selector: (_, provider) => provider.errorMessage,
          builder: (context, errorMessage, child) {
            if (errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        errorMessage,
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
              );
            }
            return child!;
          },
          child: Selector<CartProvider, _CartScreenData>(
            selector: (_, provider) => _CartScreenData(
              cartData: provider.cartData,
              itemIds: provider.cartData?.items.map((e) => e.menuItemId).toList() ?? [],
            ),
            // Hanya rebuild jika struktur items berubah (add/remove), bukan quantity
            shouldRebuild: (previous, next) {
              // Rebuild jika cartData null status berubah
              if ((previous.cartData == null) != (next.cartData == null)) return true;
              // Rebuild jika jumlah items berubah
              if (previous.itemIds.length != next.itemIds.length) return true;
              // Rebuild jika item IDs berubah (item ditambah/dihapus)
              for (int i = 0; i < previous.itemIds.length; i++) {
                if (previous.itemIds[i] != next.itemIds[i]) return true;
              }
              // Jangan rebuild untuk perubahan quantity saja
              return false;
            },
            builder: (context, data, child) {
              final cartData = data.cartData;
              if (cartData == null || cartData.items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'Keranjang Kosong',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Yuk mulai belanja!',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF7449),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Mulai Belanja'),
                        ),
                      ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      // --- HEADER ---
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 180,
                            width: double.infinity,
                            padding: const EdgeInsets.only(top: 50, left: 24, right: 24),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFF7449), Color(0xFFFF7449)],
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
                                    GestureDetector(
                                      onTap: () => Navigator.pop(context),
                                      child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Cek pesananmu!",
                                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                    Text(
                                      cartData.stallName,
                                      style: const TextStyle(fontSize: 14, color: Colors.white70, fontStyle: FontStyle.italic),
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
                        ],
                      ),

                      const SizedBox(height: 20),

                      // --- CART ITEMS ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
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
                                "Pesanan Anda",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              
                              // List items
                              ...cartData.items.map((item) => _buildCartItem(item)),

                              const Divider(height: 32, thickness: 1.5),

                              // Price breakdown - menggunakan Selector terpisah supaya hanya bagian ini yang rebuild
                              _PriceSummaryWidget(
                                deliveryMethod: _deliveryMethod,
                                operationalFee: _operationalFee,
                                deliveryFee: _deliveryFee,
                              ),

                              const SizedBox(height: 24),

                              // Delivery toggle
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Row(
                                  children: [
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
                                                color: _deliveryMethod == 'pickup'
                                                    ? const Color(0xFF14B8A6)
                                                    : Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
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
                                                color: _deliveryMethod == 'delivery'
                                                    ? const Color(0xFF14B8A6)
                                                    : Colors.grey,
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

                              // Checkout button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/payment',
                                      arguments: {'deliveryMethod': _deliveryMethod},
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF7449),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 5,
                                  ),
                                  child: const Text(
                                    "Menuju pembayaran",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              ),

              // Bottom nav
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5)),
                  ],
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
          );
        },
      ),
      ),
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return RepaintBoundary(
      child: _CartItemWidget(
        key: ValueKey(item.menuItemId),
        item: item,
        onRemove: () => _showRemoveDialog(item),
      ),
    );
  }

  void _showRemoveDialog(CartItem item) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text('Hapus ${item.name} dari keranjang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                final cartProvider = context.read<CartProvider>();
                await cartProvider.removeItem(item.menuItemId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Item berhasil dihapus'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, num price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          formatPrice(price),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

// Separate StatefulWidget for each cart item - hanya rebuild item ini saja
class _CartItemWidget extends StatefulWidget {
  final CartItem item;
  final VoidCallback onRemove;

  const _CartItemWidget({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  State<_CartItemWidget> createState() => _CartItemWidgetState();
}

class _CartItemWidgetState extends State<_CartItemWidget> with AutomaticKeepAliveClientMixin {
  late int _localQuantity;
  bool _isUpdating = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _localQuantity = widget.item.quantity;
  }

  @override
  void didUpdateWidget(_CartItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Hanya update local quantity jika:
    // 1. TIDAK sedang updating (optimistic update in progress)
    // 2. Quantity dari server berbeda dari local (misal dari reload manual atau item lain berubah)
    // 3. Dan bukan karena kita sendiri yang update (cek dengan membandingkan menuItemId)
    if (!_isUpdating && 
        widget.item.menuItemId == oldWidget.item.menuItemId &&
        widget.item.quantity != _localQuantity) {
      // Ini berarti ada external update (misal dari reload), sync local state
      setState(() {
        _localQuantity = widget.item.quantity;
      });
    }
  }

  Future<void> _updateQuantity(int newQuantity) async {
    if (_isUpdating) return;

    final oldQuantity = _localQuantity;
    
    // Optimistic update - langsung update UI tanpa rebuild parent
    setState(() {
      _localQuantity = newQuantity;
      _isUpdating = true;
    });

    try {
      final cartProvider = context.read<CartProvider>();
      await cartProvider.updateQuantity(
        menuItemId: widget.item.menuItemId,
        quantity: newQuantity,
      );
    } catch (e) {
      // Rollback jika gagal
      if (mounted) {
        setState(() {
          _localQuantity = oldQuantity;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  String formatPrice(num price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              widget.item.imageUrl,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey[200],
                  child: const Icon(Icons.fastfood, color: Colors.grey),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  widget.item.formattedPrice,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7449),
                  ),
                ),
              ],
            ),
          ),

          // Quantity controls - Layout Horizontal: [−] [4] [+]
          Row(
            children: [
              // Tombol Minus
              Material(
                color: const Color(0xFF14B8A6),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: _isUpdating
                      ? null
                      : () {
                          if (_localQuantity > 1) {
                            _updateQuantity(_localQuantity - 1);
                          } else {
                            widget.onRemove();
                          }
                        },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    child: _isUpdating
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(
                            Icons.remove,
                            color: Colors.white,
                            size: 18,
                          ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Badge Quantity (Orange Circle) - Animated
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: child,
                  );
                },
                child: Container(
                  key: ValueKey(_localQuantity),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7449),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF7449).withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      "$_localQuantity",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Tombol Plus
              Material(
                color: const Color(0xFF14B8A6),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: _isUpdating ? null : () => _updateQuantity(_localQuantity + 1),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    child: _isUpdating
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 18,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Widget terpisah untuk price summary - hanya rebuild ketika totalPrice berubah
class _PriceSummaryWidget extends StatelessWidget {
  final String deliveryMethod;
  final int operationalFee;
  final int deliveryFee;

  const _PriceSummaryWidget({
    required this.deliveryMethod,
    required this.operationalFee,
    required this.deliveryFee,
  });

  String formatPrice(num price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Selector<CartProvider, num>(
      selector: (_, provider) => provider.cartData?.totalPrice ?? 0,
      builder: (context, subtotal, child) {
        num total = subtotal + operationalFee;
        if (deliveryMethod == 'delivery') {
          total += deliveryFee;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Rincian Harga",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            _buildPriceRow("Subtotal", subtotal),
            const SizedBox(height: 8),
            _buildPriceRow("Biaya operasional", operationalFee),
            
            if (deliveryMethod == 'delivery') ...[
              const SizedBox(height: 8),
              _buildPriceRow("Ongkos Pengantaran", deliveryFee),
            ],

            const Divider(height: 24, thickness: 1.5),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "TOTAL",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7449),
                  ),
                ),
                Text(
                  formatPrice(total),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7449),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildPriceRow(String label, num price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          formatPrice(price),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
