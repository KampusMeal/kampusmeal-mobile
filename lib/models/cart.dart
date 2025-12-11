class CartResponse {
  final bool success;
  final int statusCode;
  final String message;
  final CartData? data;

  CartResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      success: json['success'] == true,
      statusCode: json['statusCode'] is int ? json['statusCode'] : int.tryParse(json['statusCode']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? CartData.fromJson(json['data']) : null,
    );
  }
}

class CartData {
  final String userId;
  final String stallId;
  final String stallName;
  final String qris;
  final List<CartItem> items;
  final num totalPrice;
  final String createdAt;
  final String updatedAt;

  CartData({
    required this.userId,
    required this.stallId,
    required this.stallName,
    required this.qris,
    required this.items,
    required this.totalPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartData.fromJson(Map<String, dynamic> json) {
    // Helper function to parse price (handle both String and num)
    num parsePrice(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value;
      if (value is String) return num.tryParse(value) ?? 0;
      return 0;
    }

    return CartData(
      userId: json['userId']?.toString() ?? '',
      stallId: json['stallId']?.toString() ?? '',
      stallName: json['stallName']?.toString() ?? '',
      qris: json['qris']?.toString() ?? '',
      items: (json['items'] as List?)
              ?.map((item) => CartItem.fromJson(item))
              .toList() ??
          [],
      totalPrice: parsePrice(json['totalPrice']),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  // Helper untuk mendapatkan total items
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  // Helper untuk format harga
  String get formattedTotalPrice {
    if (totalPrice >= 1000) {
      return 'Rp ${(totalPrice / 1000).toStringAsFixed(0)}k';
    }
    return 'Rp ${totalPrice.toStringAsFixed(0)}';
  }
}

class CartItem {
  final String menuItemId;
  final String name;
  final num price;
  final String imageUrl;
  final int quantity;
  final num subtotal;

  CartItem({
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    // Helper function to parse price (handle both String and num)
    num parsePrice(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value;
      if (value is String) return num.tryParse(value) ?? 0;
      return 0;
    }

    // Helper function to parse int (handle both String and int)
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return CartItem(
      menuItemId: json['menuItemId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: parsePrice(json['price']),
      imageUrl: json['imageUrl']?.toString() ?? '',
      quantity: parseInt(json['quantity']),
      subtotal: parsePrice(json['subtotal']),
    );
  }

  // Helper untuk format harga
  String get formattedPrice {
    if (price >= 1000) {
      return 'Rp ${(price / 1000).toStringAsFixed(0)}k';
    }
    return 'Rp ${price.toStringAsFixed(0)}';
  }

  String get formattedSubtotal {
    if (subtotal >= 1000) {
      return 'Rp ${(subtotal / 1000).toStringAsFixed(0)}k';
    }
    return 'Rp ${subtotal.toStringAsFixed(0)}';
  }
}
