import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/order_service.dart';
import '../services/notification_service.dart';
import '../models/order.dart';
import 'review/review_order_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final OrderService _orderService = OrderService();
  final NotificationService _notificationService = NotificationService();
  
  List<OrderHistoryItem> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'semua';
  
  // Untuk tracking status sebelumnya (notifikasi)
  final Map<String, String> _previousStatuses = {};
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    
    // Polling setiap 30 detik untuk cek perubahan status
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _loadOrdersSilently();
    });
  }
  
  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final orders = await _orderService.getOrderHistory();
      if (mounted) {
        // Cek perubahan status dan kirim notifikasi jika ada
        _checkAndNotifyStatusChanges(orders);
        
        setState(() {
          _orders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }
  
  /// Load orders tanpa loading indicator (untuk background polling)
  Future<void> _loadOrdersSilently() async {
    try {
      final orders = await _orderService.getOrderHistory();
      if (mounted) {
        // Cek perubahan status dan kirim notifikasi jika ada
        _checkAndNotifyStatusChanges(orders);
        
        setState(() {
          _orders = orders;
        });
      }
    } catch (e) {
      // Silent fail untuk background polling
      debugPrint('Silent refresh failed: $e');
    }
  }
  
  /// Bandingkan status lama dengan baru dan trigger notifikasi jika berubah
  void _checkAndNotifyStatusChanges(List<OrderHistoryItem> newOrders) {
    for (final order in newOrders) {
      final previousStatus = _previousStatuses[order.orderId];
      final currentStatus = order.status.toLowerCase();
      
      // Skip jika status sama atau belum ada data sebelumnya (first load)
      if (previousStatus == null) {
        _previousStatuses[order.orderId] = currentStatus;
        continue;
      }
      
      if (previousStatus == currentStatus) {
        continue;
      }
      
      // Trigger notifikasi berdasarkan status baru
      final orderId = order.orderId.hashCode.abs(); // Convert ke positive int
      
      switch (currentStatus) {
        case 'waiting_confirmation':
          _notificationService.notifyWaitingConfirmation(order.stallName, orderId);
          break;
        case 'processing':
          _notificationService.notifyProcessing(order.stallName, orderId);
          break;
        case 'ready':
          if (order.deliveryMethod?.toLowerCase() == 'delivery') {
            _notificationService.notifyReadyDelivery(order.stallName, orderId);
          } else {
            _notificationService.notifyReadyPickup(order.stallName, orderId);
          }
          break;
        case 'completed':
          _notificationService.notifyCompleted(order.stallName, orderId);
          break;
        case 'rejected':
          _notificationService.notifyRejected(order.stallName, order.rejectionReason, orderId);
          break;
      }
      
      // Update status yang tersimpan
      _previousStatuses[order.orderId] = currentStatus;
    }
  }

  List<OrderHistoryItem> get filteredOrders {
    if (_selectedFilter == 'semua') {
      return _orders;
    }
    return _orders.where((order) {
      final status = order.status.toLowerCase();
      switch (_selectedFilter) {
        case 'diproses':
          // Status: pending_payment, waiting_confirmation, processing
          // Dan ready dengan pickup (bukan delivery)
          return status == 'pending_payment' ||
              status == 'waiting_confirmation' ||
              status == 'processing' ||
              (status == 'ready' && order.deliveryMethod?.toLowerCase() != 'delivery');
        case 'dikirim':
          // Status ready dengan deliveryMethod = delivery
          return status == 'ready' && order.deliveryMethod?.toLowerCase() == 'delivery';
        case 'selesai':
          // Status: completed atau rejected
          return status == 'completed' || status == 'rejected';
        default:
          return true;
      }
    }).toList();
  }

  String formatDate(String dateStr) {
    try {
      // Parse UTC date (format: 2025-12-10T22:45:53.439Z)
      final utcDate = DateTime.parse(dateStr);
      
      // Get device timezone offset
      final localDate = utcDate.toLocal();
      final offsetHours = localDate.timeZoneOffset.inHours;
      
      // Determine Indonesian timezone label based on offset
      String tzLabel;
      if (offsetHours == 7) {
        tzLabel = 'WIB'; // GMT+7 (Jakarta, Bandung, Surabaya)
      } else if (offsetHours == 8) {
        tzLabel = 'WITA'; // GMT+8 (Makassar, Bali, Balikpapan)
      } else if (offsetHours == 9) {
        tzLabel = 'WIT'; // GMT+9 (Jayapura, Papua)
      } else {
        tzLabel = 'GMT${offsetHours >= 0 ? '+' : ''}$offsetHours';
      }
      
      // Manual Indonesian day and month names
      const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      
      final dayName = days[localDate.weekday - 1];
      final monthName = months[localDate.month - 1];
      
      // Format time (HH:mm)
      final hour = localDate.hour.toString().padLeft(2, '0');
      final minute = localDate.minute.toString().padLeft(2, '0');
      
      return '$dayName, ${localDate.day} $monthName ${localDate.year} • $hour:$minute $tzLabel';
    } catch (e) {
      return dateStr;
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
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 120),
            child: Column(
              children: [
                // HEADER
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 220,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Pesanan kamu",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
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
                          color: Colors.white.withValues(alpha: 0.15),
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),

                // CONTENT CARD
                Transform.translate(
                  offset: const Offset(0, -50),
                  child: Padding(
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
                        children: [
                          // Filter Tabs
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

                          // Order List
                          _buildOrderList(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // BOTTOM NAV
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 15, bottom: 10),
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
                    icon: const Icon(Icons.grid_view_rounded, size: 30, color: Colors.grey),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/profile'),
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

  Widget _buildOrderList() {
    if (_isLoading) {
      return const SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: CircularProgressIndicator(color: Color(0xFFFF7449)),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(fontSize: 14, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadOrders,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7449),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (filteredOrders.isEmpty) {
      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.inbox, size: 60, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                "Tidak ada pesanan",
                style: TextStyle(fontSize: 16, color: Colors.grey[500]),
              ),
              Text(
                'dengan status "$_selectedFilter"',
                style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: filteredOrders.map((order) => _buildOrderCard(order)).toList(),
    );
  }

  Widget _buildFilterTab(String label, String value) {
    bool isActive = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF14B8A6) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? Colors.transparent : const Color(0xFF14B8A6),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF14B8A6),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderHistoryItem order) {
    final isCompleted = order.status.toLowerCase() == 'completed';
    final isRejected = order.status.toLowerCase() == 'rejected';
    final hasRejectionReason = isRejected && order.rejectionReason != null && order.rejectionReason!.isNotEmpty;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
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
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        children: [
          // Main content (2 columns: info + image)
          Row(
            children: [
          // Info Order (Left Side)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDate(order.orderDate),
                  style: TextStyle(fontSize: 10, color: Colors.orange[400]),
                ),
                const SizedBox(height: 4),
                Text(
                  order.stallName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  order.menuItems.join('\n'),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      formatPrice(order.totalPrice),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (order.deliveryMethod != null) ...[
                      const SizedBox(width: 8),
                      _buildDeliveryBadge(order.deliveryMethod!),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                _buildStatusBadge(order.status, order.deliveryMethod),
              ],
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Gambar Stall (Right Side)
          Container(
            width: 140,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.orange[200]!, Colors.orange[300]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: order.stallImageUrl.isNotEmpty
                  ? Image.network(
                      order.stallImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.restaurant,
                            size: 50,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.restaurant,
                        size: 50,
                        color: Colors.grey[400],
                      ),
                    ),
            ),
          ),
        ],
      ),
      
      // Rejection Reason Section (full width below)
      if (hasRejectionReason) ...[
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alasan Penolakan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                order.rejectionReason!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red.shade900,
                ),
              ),
            ],
          ),
        ),
      ],
      
      // Button Berikan Ulasan (full width below for completed orders)
      if (isCompleted && !order.hasReviewed) ...[
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReviewOrderScreen(order: order),
                ),
              ).then((_) {
                 // Refresh page when back (to potentially update status if reviewed)
                 _loadOrders();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7449),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Berikan Ulasan',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
        ],
      ),
    );
  }

  Widget _buildDeliveryBadge(String deliveryMethod) {
    final isDelivery = deliveryMethod.toLowerCase() == 'delivery';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDelivery ? Colors.blue.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDelivery ? Colors.blue.shade200 : Colors.green.shade200,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDelivery ? Icons.delivery_dining : Icons.store,
            size: 14,
            color: isDelivery ? Colors.blue.shade700 : Colors.green.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            isDelivery ? 'Diantar' : 'Ambil Sendiri',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDelivery ? Colors.blue.shade700 : Colors.green.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, String? deliveryMethod) {
    Color bgColor;
    Color textColor;
    IconData icon;
    String text;

    switch (status.toLowerCase()) {
      // pending_payment - Belum bayar/upload bukti
      case 'pending_payment':
        bgColor = Colors.purple;
        textColor = Colors.purple;
        icon = Icons.payment;
        text = "Menunggu Pembayaran";
        break;
      
      // waiting_confirmation - Menunggu konfirmasi penjual
      case 'waiting_confirmation':
        bgColor = Colors.orange;
        textColor = Colors.orange;
        icon = Icons.access_time_filled;
        text = "Menunggu Konfirmasi";
        break;
      
      // processing - Sedang diproses/dimasak
      case 'processing':
        bgColor = Colors.blue;
        textColor = Colors.blue;
        icon = Icons.autorenew;
        text = "Sedang Diproses";
        break;
      
      // ready - Siap diambil/dikirim (tergantung deliveryMethod)
      case 'ready':
        if (deliveryMethod?.toLowerCase() == 'delivery') {
          // Untuk delivery: sedang dikirim
          bgColor = Colors.yellow[700]!;
          textColor = Colors.yellow[800]!;
          icon = Icons.delivery_dining;
          text = "Sedang Dikirim";
        } else {
          // Untuk pickup: siap diambil
          bgColor = const Color(0xFF14B8A6);
          textColor = const Color(0xFF14B8A6);
          icon = Icons.shopping_bag;
          text = "Siap Diambil";
        }
        break;
      
      // completed - Selesai
      case 'completed':
        bgColor = const Color(0xFF14B8A6);
        textColor = const Color(0xFF14B8A6);
        icon = Icons.check_circle;
        text = "Selesai";
        break;
      
      // rejected - Ditolak
      case 'rejected':
        bgColor = Colors.red;
        textColor = Colors.red;
        icon = Icons.cancel;
        text = "Ditolak";
        break;
      
      // Default - status tidak dikenal
      default:
        bgColor = Colors.grey;
        textColor = Colors.grey;
        icon = Icons.info_outline;
        text = status;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, size: 12, color: Colors.white),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
