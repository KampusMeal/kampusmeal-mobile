class UpdateProfileResponse {
  final bool success;
  final int statusCode;
  final String message;
  final UserModel? data;

  UpdateProfileResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponse(
      success: json['success'] == true,
      statusCode: json['statusCode'] is int 
          ? json['statusCode'] 
          : int.tryParse(json['statusCode']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? UserModel.fromJson(json['data']) : null,
    );
  }
}

class UserModel {
  final String uid;
  final String email;
  final String username;
  final String? photoURL; // From update profile API
  final String? profileImageUrl; // From get profile API
  final String? firstName;
  final String? lastName;
  final String role;
  final bool emailVerified;
  final String? namaAlamat;
  final String? detilAlamat;
  final String? createdAt;
  final String? updatedAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    this.photoURL,
    this.profileImageUrl,
    this.firstName,
    this.lastName,
    required this.role,
    this.emailVerified = false,
    this.namaAlamat,
    this.detilAlamat,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      photoURL: json['photoURL']?.toString(),
      profileImageUrl: json['profileImageUrl']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      role: json['role']?.toString() ?? 'user',
      emailVerified: json['emailVerified'] == true,
      namaAlamat: json['namaAlamat']?.toString(),
      detilAlamat: json['detilAlamat']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  // Convert to Map for storage
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'username': username,
      'photoURL': photoURL,
      'profileImageUrl': profileImageUrl,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'emailVerified': emailVerified,
      'namaAlamat': namaAlamat,
      'detilAlamat': detilAlamat,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Helper to get profile image URL (prioritize profileImageUrl over photoURL)
  String? get imageUrl => profileImageUrl ?? photoURL;
}


class ProfileResponse {
  final bool success;
  final int statusCode;
  final String message;
  final UserModel? data;
  final String? timestamp;

  ProfileResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      success: json['success'] == true,
      statusCode: json['statusCode'] is int
          ? json['statusCode']
          : int.tryParse(json['statusCode']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? UserModel.fromJson(json['data']) : null,
      timestamp: json['timestamp']?.toString(),
    );
  }
}
