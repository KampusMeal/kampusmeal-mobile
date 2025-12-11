import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();
  
  CartData? _cartData;
  bool _isLoading = false;
  String? _errorMessage;

  CartData? get cartData => _cartData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalItems => _cartData?.totalItems ?? 0;
  num get totalPrice => _cartData?.totalPrice ?? 0;

  /// Load cart from API
  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cartData = await _cartService.getCart();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Add item to cart
  Future<void> addItem({
    required String menuItemId,
    int quantity = 1,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cartData = await _cartService.addItemToCart(
        menuItemId: menuItemId,
        quantity: quantity,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Update item quantity
  /// Tidak set isLoading = true supaya tidak trigger full page rebuild
  /// UI sudah handle optimistic update di level widget
  Future<void> updateQuantity({
    required String menuItemId,
    required int quantity,
  }) async {
    _errorMessage = null;
    // Tidak panggil notifyListeners() di sini - biarkan optimistic update handle UI

    try {
      _cartData = await _cartService.updateItemQuantity(
        menuItemId: menuItemId,
        quantity: quantity,
      );
      // Notify setelah data berhasil diupdate untuk sync total price, dll
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  /// Remove item from cart
  Future<void> removeItem(String menuItemId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _cartService.removeItemFromCart(menuItemId);
      // Reload cart after removing
      await loadCart();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Clear cart data (for logout)
  void clearCart() {
    _cartData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
