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
      success: json['success'] == true,
      statusCode: json['statusCode'] is int ? json['statusCode'] : int.tryParse(json['statusCode']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString() ?? '',
      data: StallDetail.fromJson(json['data'] ?? {}),
      timestamp: json['timestamp']?.toString() ?? '',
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

  // Helper to parse num
  static num _parseNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  // Helper to parse int
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory StallDetail.fromJson(Map<String, dynamic> json) {
    return StallDetail(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      foodTypes: (json['foodTypes'] as List?)?.map((e) => e.toString()).toList() ?? [],
      rating: _parseNum(json['rating']),
      totalReviews: _parseInt(json['totalReviews']),
      menuItems: (json['menuItems'] as List?)
              ?.map((item) => MenuItem.fromJson(item))
              .toList() ??
          [],
      stallImageUrl: json['stallImageUrl']?.toString(),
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
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: json['price']?.toString() ?? '0',
      imageUrl: json['imageUrl']?.toString() ?? '',
      isAvailable: json['isAvailable'] == true || json['isAvailable']?.toString().toLowerCase() == 'true',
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
