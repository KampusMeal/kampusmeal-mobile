class Review {
  final String id;
  final String orderId;
  final String userId;
  final String stallId;
  final String stallName;
  final String userName;
  final int rating;
  final String comment;
  final List<String> tags;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  Review({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.stallId,
    required this.stallName,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.tags,
    required this.imageUrls,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      userId: json['userId'] as String,
      stallId: json['stallId'] as String,
      stallName: json['stallName'] as String,
      userName: json['userName'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      imageUrls: (json['imageUrls'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'userId': userId,
      'stallId': stallId,
      'stallName': stallName,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'tags': tags,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
