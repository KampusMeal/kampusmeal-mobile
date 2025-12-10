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

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      stallId: json['stallId'] ?? '',
      stallName: json['stallName'] ?? '',
      stallImageUrl: json['stallImageUrl'] ?? '',
      items: (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      itemsTotal: json['itemsTotal'] ?? 0,
      appFee: json['appFee'] ?? 0,
      deliveryMethod: json['deliveryMethod'] ?? 'pickup',
      deliveryFee: json['deliveryFee'] ?? 0,
      totalPrice: json['totalPrice'] ?? 0,
      paymentProofUrl: json['paymentProofUrl'],
      status: json['status'] ?? 'pending_payment',
      rejectionReason: json['rejectionReason'],
      isReviewed: json['isReviewed'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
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

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      menuItemId: json['menuItemId'] ?? '',
      name: json['name'] ?? '',
      price: json['price'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      quantity: json['quantity'] ?? 0,
      subtotal: json['subtotal'] ?? 0,
    );
  }
}
