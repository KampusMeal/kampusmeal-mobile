import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/order_service.dart';
import '../providers/cart_provider.dart';

class PaymentLoadingScreen extends StatefulWidget {
  const PaymentLoadingScreen({super.key});

  @override
  State<PaymentLoadingScreen> createState() => _PaymentLoadingScreenState();
}

class _PaymentLoadingScreenState extends State<PaymentLoadingScreen> {
  final OrderService _orderService = OrderService();
  
  bool _isLoading = true;
  bool _isSuccess = false;
  String? _errorMessage;

  Uint8List? _imageBytes;
  String? _fileName;
  String? _deliveryMethod;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get arguments only once
    if (!_initialized) {
      _initialized = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _imageBytes = args['imageBytes'] as Uint8List?;
        _fileName = args['fileName'] as String? ?? 'bukti_transfer.jpg';
        _deliveryMethod = args['deliveryMethod'] as String?;
      }
      _deliveryMethod ??= 'pickup';
      
      // Start checkout process
      if (_imageBytes != null) {
        _processCheckout();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Bukti pembayaran tidak ditemukan';
        });
      }
    }
  }

  Future<void> _processCheckout() async {
    try {
      await _orderService.checkout(
        deliveryMethod: _deliveryMethod!,
        imageBytes: _imageBytes!,
        fileName: _fileName!,
      );

      // Success - clear cart and show success
      if (mounted) {
        context.read<CartProvider>().clearCart();
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });

        // Navigate to home after 2 seconds
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isSuccess = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: _isLoading
              ? _buildLoadingState()
              : _isSuccess
                  ? _buildSuccessState()
                  : _buildErrorState(),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      key: const ValueKey(1),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            color: const Color(0xFFFF7449),
            strokeWidth: 8,
            backgroundColor: Colors.orange[100],
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          "Memproses Pembayaran...",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Text(
          "Mohon jangan tutup aplikasi ini",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Column(
      key: const ValueKey(2),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.green[50],
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 100),
        ),
        const SizedBox(height: 30),
        const Text(
          "Pembayaran Terkirim!",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Text(
          "Pesananmu akan segera disiapkan",
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }


  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        key: const ValueKey(3),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red[50],
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_rounded, color: Colors.red, size: 100),
          ),
          const SizedBox(height: 30),
          const Text(
            "Pembayaran Gagal",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Terjadi kesalahan',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _processCheckout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7449),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Coba Lagi'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF7449),
                  side: const BorderSide(color: Color(0xFFFF7449)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
