class StallDetailResponse {
  final bool success;
  final int statusCode;
  final String message;
  final StallDetail data;
  final String timestamp;

  StallDetailResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory StallDetailResponse.fromJson(Map<String, dynamic> json) {
    return StallDetailResponse(
      success: json['success'],
      statusCode: json['statusCode'],
      message: json['message'],
      data: StallDetail.fromJson(json['data']),
      timestamp: json['timestamp'],
    );
  }
}

class StallDetail {
  final String id;
  final String name;
  final String description;
  final String category;
  final List<String> foodTypes;
  final num rating;
  final int totalReviews;
  final List<MenuItem> menuItems;
  final String? stallImageUrl;

  StallDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.foodTypes,
    required this.rating,
    required this.totalReviews,
    required this.menuItems,
    this.stallImageUrl,
  });

  factory StallDetail.fromJson(Map<String, dynamic> json) {
    return StallDetail(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      foodTypes: List<String>.from(json['foodTypes'] ?? []),
      rating: json['rating'] ?? 0,
      totalReviews: json['totalReviews'] ?? 0,
      menuItems: (json['menuItems'] as List?)
              ?.map((item) => MenuItem.fromJson(item))
              .toList() ??
          [],
      stallImageUrl: json['stallImageUrl'],
    );
  }
}

class MenuItem {
  final String id;
  final String name;
  final String description;
  final String price;
  final String imageUrl;
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price']?.toString() ?? '0',
      imageUrl: json['imageUrl'] ?? '',
      isAvailable: json['isAvailable'].toString().toLowerCase() == 'true',
    );
  }
  
  // Helper untuk mendapatkan harga numerik
  double get priceAsDouble => double.tryParse(price) ?? 0.0;
  
  // Helper untuk format harga ke Rupiah
  String get formattedPrice {
    final priceNum = priceAsDouble;
    if (priceNum >= 1000) {
      return 'Rp ${(priceNum / 1000).toStringAsFixed(0)}k';
    }
    return 'Rp ${priceNum.toStringAsFixed(0)}';
  }
}
