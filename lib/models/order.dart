class CheckoutResponse {
  final bool success;
  final int statusCode;
  final String message;
  final OrderModel? data;

  CheckoutResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory CheckoutResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutResponse(
      success: json['success'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? OrderModel.fromJson(json['data']) : null,
    );
  }
}

// Model untuk Order History (response dari GET /orders)
class OrderHistoryItem {
  final String orderId;
  final String orderDate;
  final String stallName;
  final String stallImageUrl;
  final List<String> menuItems;
  final num totalPrice;
  final String? deliveryMethod;
  final String status;
  final String? rejectionReason;
  final bool hasReviewed;

  OrderHistoryItem({
    required this.orderId,
    required this.orderDate,
    required this.stallName,
    required this.stallImageUrl,
    required this.menuItems,
    required this.totalPrice,
    this.deliveryMethod,
    required this.status,
    this.rejectionReason,
    required this.hasReviewed,
  });

  static num _parseNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    return OrderHistoryItem(
      orderId: json['orderId']?.toString() ?? '',
      orderDate: json['orderDate']?.toString() ?? '',
      stallName: json['stallName']?.toString() ?? '',
      stallImageUrl: json['stallImageUrl']?.toString() ?? '',
      menuItems: (json['menuItems'] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          [],
      totalPrice: _parseNum(json['totalPrice']),
      deliveryMethod: json['deliveryMethod']?.toString(),
      status: json['status']?.toString() ?? '',
      rejectionReason: json['rejectionReason']?.toString(),
      hasReviewed: json['hasReviewed'] == true,
    );
  }
}

class OrderModel {
  final String id;
  final String username;
  final String stallId;
  final String stallName;
  final String stallImageUrl;
  final List<OrderItem> items;
  final num itemsTotal;
  final num appFee;
  final String deliveryMethod;
  final num deliveryFee;
  final num totalPrice;
  final String? paymentProofUrl;
  final String status;
  final String? rejectionReason;
  final bool isReviewed;
  final String createdAt;
  final String updatedAt;

  OrderModel({
    required this.id,
    required this.username,
    required this.stallId,
    required this.stallName,
    required this.stallImageUrl,
    required this.items,
    required this.itemsTotal,
    required this.appFee,
    required this.deliveryMethod,
    required this.deliveryFee,
    required this.totalPrice,
    this.paymentProofUrl,
    required this.status,
    this.rejectionReason,
    this.isReviewed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper function to parse price (handle both String and num)
  static num _parseNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  // Helper function to parse int (handle both String and int)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      stallId: json['stallId']?.toString() ?? '',
      stallName: json['stallName']?.toString() ?? '',
      stallImageUrl: json['stallImageUrl']?.toString() ?? '',
      items: (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      itemsTotal: _parseNum(json['itemsTotal']),
      appFee: _parseNum(json['appFee']),
      deliveryMethod: json['deliveryMethod']?.toString() ?? 'pickup',
      deliveryFee: _parseNum(json['deliveryFee']),
      totalPrice: _parseNum(json['totalPrice']),
      paymentProofUrl: json['paymentProofUrl']?.toString(),
      status: json['status']?.toString() ?? 'pending_payment',
      rejectionReason: json['rejectionReason']?.toString(),
      isReviewed: json['isReviewed'] == true,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  String get formattedTotalPrice {
    if (totalPrice >= 1000) {
      return 'Rp ${(totalPrice / 1000).toStringAsFixed(0)}k';
    }
    return 'Rp ${totalPrice.toStringAsFixed(0)}';
  }
}


class OrderItem {
  final String menuItemId;
  final String name;
  final num price;
  final String imageUrl;
  final int quantity;
  final num subtotal;

  OrderItem({
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.subtotal,
  });

  // Helper function to parse price (handle both String and num)
  static num _parseNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  // Helper function to parse int (handle both String and int)
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      menuItemId: json['menuItemId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: _parseNum(json['price']),
      imageUrl: json['imageUrl']?.toString() ?? '',
      quantity: _parseInt(json['quantity']),
      subtotal: _parseNum(json['subtotal']),
    );
  }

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
