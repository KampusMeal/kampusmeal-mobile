import 'dart:convert';

class StallResponse {
  final bool success;
  final int statusCode;
  final String message;
  final List<Stall> data;
  final String timestamp;
  final Meta meta;

  StallResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
    required this.meta,
  });

  factory StallResponse.fromJson(Map<String, dynamic> json) {
    return StallResponse(
      success: json['success'] ?? false,
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List?)?.map((e) => Stall.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      timestamp: json['timestamp'] ?? '',
      meta: Meta.fromJson(json['meta'] ?? {}),
    );
  }
}

class Stall {
  final String id;
  final String name;
  final String description;
  final String stallImageUrl;
  final String category;
  final List<String> foodTypes;
  final double rating;
  final int totalReviews;

  Stall({
    required this.id,
    required this.name,
    required this.description,
    required this.stallImageUrl,
    required this.category,
    required this.foodTypes,
    required this.rating,
    required this.totalReviews,
  });

  factory Stall.fromJson(Map<String, dynamic> json) {
    return Stall(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      stallImageUrl: json['stallImageUrl'] ?? '',
      category: json['category'] ?? '',
      foodTypes: _parseFoodTypes(json['foodTypes']),
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['totalReviews'] ?? 0,
    );
  }

  static List<String> _parseFoodTypes(dynamic foodTypes) {
    if (foodTypes == null) return [];
    
    if (foodTypes is String) {
      if (foodTypes.isEmpty) return [];
      
      if (foodTypes.startsWith('[')) {
        try {
          final List<dynamic> parsed = jsonDecode(foodTypes);
          return parsed.map((e) => e.toString()).toList();
        } catch (e) {
          return [foodTypes];
        }
      } else {
        return [foodTypes];
      }
    } else if (foodTypes is List) {
      return foodTypes.map((e) => e.toString()).toList();
    }
    
    return [];
  }
}

class Meta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Meta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}
